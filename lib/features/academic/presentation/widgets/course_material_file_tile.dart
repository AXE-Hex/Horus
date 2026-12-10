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
import 'package:horus/features/academic/presentation/course_file_size_format.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_name_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_destination_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_pdf_preview.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_text_preview.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_upload_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_actions.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_file_details.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_version_history_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_image_preview.dart';
import 'package:horus/features/academic/presentation/widgets/course_pdf_document.dart';
import 'package:horus/features/academic/presentation/widgets/course_video_preview.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

class CourseMaterialFileTile extends ConsumerStatefulWidget {
  const CourseMaterialFileTile({
    super.key,
    required this.file,
    required this.courseId,
    required this.folderId,
    required this.scope,
    required this.editableFolder,
    required this.audienceRoot,
    required this.onChanged,
  });

  final CourseMaterialFile file;
  final String courseId;
  final String folderId;
  final AuthenticatedUiScope scope;
  final String? editableFolder;
  final CourseMaterialFolder? audienceRoot;
  final VoidCallback onChanged;

  @override
  ConsumerState<CourseMaterialFileTile> createState() =>
      _CourseMaterialFileTileState();
}

class _CourseMaterialFileTileState
    extends ConsumerState<CourseMaterialFileTile> {
  bool _saving = false;
  AcademicDraftFileCopy? _pendingCopy;

  CourseMaterialFile get file => widget.file;
  String get courseId => widget.courseId;
  AuthenticatedUiScope get scope => widget.scope;

  bool get _ownsScope =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == scope &&
      ref
          .read(authControllerProvider)
          .hasPermission(RolePermission.uploadMaterials);

  void _showVersionHistory(String folderId) {
    if (!_ownsScope || _saving) return;
    showHorusDialog<void>(
      context: context,
      builder: (_) => CourseMaterialVersionHistoryDialog(
        courseId: courseId,
        folderId: folderId,
        fileId: file.id,
        scope: scope,
      ),
    );
  }

  Future<void> _rename(String folderId) async {
    if (!_ownsScope || _saving) return;
    final before = file;
    final title = await promptAcademicDraftName(
      context,
      scope: scope,
      fieldLabel: t.academic.file_title,
      initial: before.title,
    );
    if (title == null || title == before.title) return;
    await _persist(
      (repository) => repository.renameFile(
        courseId: courseId,
        folderId: folderId,
        file: (id: before.id, title: before.title, mime: before.mime),
        newTitle: title,
      ),
    );
  }

  Future<void> _archive(String folderId) => _persist(
    (repository) => repository.setFilesArchived(
      courseId: courseId,
      folderId: folderId,
      ids: [file.id],
      archived: true,
    ),
  );

  Future<void> _place(
    String folderId,
    AcademicDraftPlacementAction action,
  ) async {
    final root = widget.audienceRoot;
    if (!_ownsScope || _saving || root == null) return;
    final path = await pickAcademicDraftDestination(context, (
      courseId: courseId,
      scope: scope,
      excludedFolderId: folderId,
      excludedSubtreeId: null,
      action: action,
    ), restrictedRoot: root);
    final destination = path?.lastOrNull?.id;
    if (!_ownsScope || destination == null) return;
    if (action == AcademicDraftPlacementAction.move) {
      await _persist(
        (repository) => repository.moveFile(
          courseId: courseId,
          fileId: file.id,
          expectedFolderId: folderId,
          destinationId: destination,
        ),
      );
      return;
    }
    final previous = _pendingCopy;
    final command = previous != null && previous.destinationId == destination
        ? previous
        : (
            courseId: courseId,
            fileId: file.id,
            sourceFolderId: folderId,
            destinationId: destination,
            copyId: const Uuid().v4(),
          );
    _pendingCopy = command;
    final complete = await _persist(
      (repository) => repository.copyFile(command),
    );
    if (complete && mounted) _pendingCopy = null;
  }

  Future<void> _replace(String folderId, CourseDraftUploadKind kind) async {
    if (!_ownsScope || _saving) return;
    final uploaded = await showHorusDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CourseDraftUploadDialog(
        courseId: courseId,
        folderId: folderId,
        scope: scope,
        kind: kind,
        audienceScoped: true,
        replacement: (id: file.id, title: file.title, mime: file.mime),
      ),
    );
    if (uploaded == true && _ownsScope) widget.onChanged();
  }

  Future<void> _delete(String folderId) async {
    if (!_ownsScope || _saving) return;
    final before = file;
    final confirmed = await showHorusDialog<bool>(
      context: context,
      builder: (dialog) => HorusDialog(
        title: Text(t.shared.delete),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(before.title, style: Theme.of(dialog).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(t.course_workspace.material_delete_notice),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(t.shared.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(t.shared.delete),
          ),
        ],
      ),
    );
    if (!_ownsScope || confirmed != true) return;
    await _persist(
      (repository) => repository.deleteMaterialFile(
        courseId: courseId,
        folderId: folderId,
        fileId: before.id,
      ),
    );
  }

  Future<bool> _persist(
    Future<void> Function(AcademicDraftFolderRepository) save,
  ) async {
    if (!_ownsScope || _saving) return false;
    setState(() => _saving = true);
    try {
      await save(ref.read(academicDraftFolderRepositoryProvider));
      if (_ownsScope) widget.onChanged();
      return true;
    } on AppException catch (error) {
      if (mounted && _ownsScope) {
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
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final folderId = _saving ? null : widget.editableFolder;
    final size = formatCourseFileSize(file.byteCount);
    final readyAt = file.readyAt;
    final availableDate = readyAt == null
        ? null
        : DateFormat.yMMMd(
            Localizations.localeOf(context).toLanguageTag(),
          ).format(readyAt.toLocal());
    final image = AcademicDraftFolderRepository.imageExtensions.containsKey(
      file.mime,
    );
    final video = file.mime == 'video/mp4';
    final pdfPreview =
        file.mime == 'application/pdf' && canOpenCoursePdfDocument;
    final text = AcademicDraftTextFormat.fromMime(file.mime);
    final extension =
        AcademicDraftFolderRepository.imageExtensions[file.mime] ??
        text?.extension ??
        switch (file.mime) {
          'video/mp4' => 'mp4',
          'application/pdf' => 'pdf',
          _ => null,
        };
    final replacementKind = switch (file.mime) {
      _ when image => CourseDraftUploadKind.image,
      'application/pdf' => CourseDraftUploadKind.pdf,
      'video/mp4' => CourseDraftUploadKind.video,
      _ when text != null => CourseDraftUploadKind.text,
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
      subtitle: size == null && availableDate == null
          ? null
          : Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (size != null) Text(size),
                if (availableDate != null) Text(availableDate),
              ],
            ),
      onTap: pdfPreview
          ? () => showHorusDialog<void>(
              context: context,
              builder: (_) => CourseDraftPdfPreview(
                file: (id: file.id, title: file.title, mime: file.mime),
                scope: scope,
                isAudienceScoped: true,
                onDownload: downloadPreview,
              ),
            )
          : text != null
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
        onDetails: () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => CourseMaterialFileDetailsScreen(
              courseId: courseId,
              folderId: widget.folderId,
              fileId: file.id,
              scope: scope,
            ),
          ),
        ),
        onRename: folderId == null ? null : () => _rename(folderId),
        onArchive: folderId == null ? null : () => _archive(folderId),
        onMove: folderId == null || widget.audienceRoot == null
            ? null
            : () => _place(folderId, AcademicDraftPlacementAction.move),
        onCopy: folderId == null || widget.audienceRoot == null
            ? null
            : () => _place(folderId, AcademicDraftPlacementAction.copy),
        onReplace: folderId == null || replacementKind == null
            ? null
            : () => _replace(folderId, replacementKind),
        onVersionHistory: folderId == null
            ? null
            : () => _showVersionHistory(folderId),
        onDelete: folderId == null ? null : () => _delete(folderId),
      ),
    );
  }
}
