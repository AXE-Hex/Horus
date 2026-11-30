import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/data/repositories/course_material_audience_repository.dart';
import 'package:horus/features/academic/domain/academic_draft_text_format.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_name_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_text_preview.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_actions.dart';
import 'package:horus/features/academic/presentation/widgets/course_image_preview.dart';
import 'package:horus/features/academic/presentation/widgets/course_video_preview.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

class CourseMaterialFileTile extends ConsumerWidget {
  const CourseMaterialFileTile({
    super.key,
    required this.file,
    required this.courseId,
    required this.scope,
    required this.editableFolder,
    required this.onChanged,
  });

  final CourseMaterialFile file;
  final String courseId;
  final AuthenticatedUiScope scope;
  final String? editableFolder;
  final VoidCallback onChanged;

  bool _ownsScope(BuildContext context, WidgetRef ref) =>
      context.mounted &&
      ref.read(authenticatedUiScopeProvider) == scope &&
      ref
          .read(authControllerProvider)
          .hasPermission(RolePermission.uploadMaterials);

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    String folderId,
  ) async {
    if (!_ownsScope(context, ref)) return;
    final title = await promptAcademicDraftName(
      context,
      scope: scope,
      fieldLabel: t.academic.file_title,
      initial: file.title,
    );
    if (title == null || title == file.title || !context.mounted) return;
    await _persist(
      context,
      ref,
      (repository) => repository.renameFile(
        courseId: courseId,
        folderId: folderId,
        file: (id: file.id, title: file.title, mime: file.mime),
        newTitle: title,
      ),
    );
  }

  Future<void> _archive(BuildContext context, WidgetRef ref, String folderId) =>
      _persist(
        context,
        ref,
        (repository) => repository.setFilesArchived(
          courseId: courseId,
          folderId: folderId,
          ids: [file.id],
          archived: true,
        ),
      );

  Future<void> _persist(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(AcademicDraftFolderRepository) save,
  ) async {
    if (!_ownsScope(context, ref)) return;
    try {
      await save(ref.read(academicDraftFolderRepositoryProvider));
      if (context.mounted && _ownsScope(context, ref)) onChanged();
    } on AppException catch (error) {
      if (context.mounted && _ownsScope(context, ref)) {
        await showHorusDialog<void>(
          context: context,
          builder: (dialog) => HorusDialog(
            content: Text(error.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialog).pop(),
                child: Text(t.shared.close),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folderId = editableFolder;
    final image = AcademicDraftFolderRepository.imageExtensions.containsKey(
      file.mime,
    );
    final video = file.mime == 'video/mp4';
    final text = AcademicDraftTextFormat.fromMime(file.mime);
    final extension =
        AcademicDraftFolderRepository.imageExtensions[file.mime] ??
        text?.extension ??
        switch (file.mime) {
          'video/mp4' => 'mp4',
          'application/pdf' => 'pdf',
          _ => null,
        };
    final downloadName = extension == null ? file.id : '${file.id}.$extension';
    Future<Uri> resolveAccess(bool download) => ref
        .read(academicDraftFolderRepositoryProvider)
        .materialAccessUrl(
          file.id,
          downloadName: download ? downloadName : null,
        );
    Future<bool> downloadPreview() async {
      if (!context.mounted || ref.read(authenticatedUiScopeProvider) != scope) {
        return false;
      }
      try {
        final url = await resolveAccess(true);
        return context.mounted &&
            ref.read(authenticatedUiScopeProvider) == scope &&
            ref.read(authControllerProvider).isReady &&
            await launchUrl(url, mode: LaunchMode.externalApplication);
      } catch (_) {
        return false;
      }
    }

    return ListTile(
      leading: Icon(
        image
            ? Icons.image_outlined
            : video
            ? Icons.video_file_outlined
            : Icons.description_outlined,
      ),
      contentPadding: EdgeInsets.zero,
      horizontalTitleGap: AppSpacing.sm,
      title: Text(file.title),
      onTap: text != null
          ? () => showHorusDialog<void>(
              context: context,
              builder: (_) => CourseDraftTextPreview(
                file: (id: file.id, title: file.title, mime: file.mime),
                format: text,
                scope: scope,
                isAudienceScoped: true,
                onDownload: downloadPreview,
              ),
            )
          : image || video
          ? () => showHorusDialog<void>(
              context: context,
              builder: (_) => video
                  ? CourseVideoPreview(
                      courseId: courseId,
                      fileId: file.id,
                      scope: scope,
                      title: file.title,
                      isAudienceScoped: true,
                    )
                  : CourseImagePreview(
                      courseId: courseId,
                      fileId: file.id,
                      scope: scope,
                      title: file.title,
                      isAudienceScoped: true,
                    ),
            )
          : null,
      trailing: CourseFileActions(
        courseId: courseId,
        fileId: file.id,
        resolveAccess: resolveAccess,
        onRename: folderId == null
            ? null
            : () => _rename(context, ref, folderId),
        onArchive: folderId == null
            ? null
            : () => _archive(context, ref, folderId),
      ),
    );
  }
}
