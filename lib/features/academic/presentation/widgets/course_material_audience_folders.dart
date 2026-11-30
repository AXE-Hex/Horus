import 'dart:async';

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
import 'package:horus/features/academic/presentation/widgets/course_draft_upload_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_actions.dart';
import 'package:horus/features/academic/presentation/widgets/course_image_preview.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_folder_form.dart';
import 'package:horus/features/academic/presentation/widgets/course_video_preview.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:url_launcher/url_launcher.dart';

typedef _MaterialPageKey = ({
  String courseId,
  String? folderId,
  int offset,
  AuthenticatedUiScope scope,
});
typedef _MaterialPage = ({
  List<CourseMaterialFolder> folders,
  List<CourseMaterialFile> files,
});

final _materialPages = FutureProvider.autoDispose
    .family<_MaterialPage, _MaterialPageKey>((ref, page) async {
      final actor = ref.watch(authControllerProvider.select((a) => a.isReady));
      if (!actor || ref.watch(authenticatedUiScopeProvider) != page.scope) {
        return (
          folders: const <CourseMaterialFolder>[],
          files: const <CourseMaterialFile>[],
        );
      }
      final repository = ref.watch(courseMaterialAudienceRepositoryProvider);
      final (folders, files) = await (
        repository.listFolders(
          courseId: page.courseId,
          parentId: page.folderId,
          offset: page.offset,
        ),
        page.folderId == null
            ? Future.value(const <CourseMaterialFile>[])
            : repository.listFiles(
                courseId: page.courseId,
                folderId: page.folderId!,
                offset: page.offset,
              ),
      ).wait;
      if (!ref.mounted ||
          ref.read(authenticatedUiScopeProvider) != page.scope) {
        return (
          folders: const <CourseMaterialFolder>[],
          files: const <CourseMaterialFile>[],
        );
      }
      return (folders: folders, files: files);
    }, retry: (_, _) => null);

typedef _MaterialParent = ({
  String courseId,
  String? folderId,
  AuthenticatedUiScope scope,
});

final _canCreateFolder = FutureProvider.autoDispose
    .family<bool, _MaterialParent>((ref, parent) async {
      if (ref.watch(authenticatedUiScopeProvider) != parent.scope ||
          !ref
              .watch(authControllerProvider)
              .hasPermission(RolePermission.uploadMaterials)) {
        return false;
      }
      final eligible = await ref
          .watch(courseMaterialAudienceRepositoryProvider)
          .canCreate(courseId: parent.courseId, parentId: parent.folderId);
      return eligible &&
          ref.mounted &&
          ref.read(authenticatedUiScopeProvider) == parent.scope;
    }, retry: (_, _) => null);

/// Read course folders in the same materials feed as existing unfiled items.
class CourseMaterialAudienceFolders extends ConsumerWidget {
  const CourseMaterialAudienceFolders({
    super.key,
    required this.courseId,
    required this.unfiled,
  });

  final String courseId;
  final List<Widget> unfiled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(authenticatedUiScopeProvider);
    return _FolderListing(
      key: ValueKey((courseId, scope)),
      courseId: courseId,
      scope: scope,
      unfiled: unfiled,
    );
  }
}

class _FolderListing extends ConsumerStatefulWidget {
  const _FolderListing({
    super.key,
    required this.courseId,
    required this.scope,
    this.firstFolder,
    this.unfiled = const [],
  });

  final String courseId;
  final AuthenticatedUiScope scope;
  final CourseMaterialFolder? firstFolder;
  final List<Widget> unfiled;

  @override
  ConsumerState<_FolderListing> createState() => _FolderListingState();
}

class _FolderListingState extends ConsumerState<_FolderListing> {
  final _children = <CourseMaterialFolder>[];
  int _offset = 0;

  CourseMaterialFolder? get _current =>
      _children.lastOrNull ?? widget.firstFolder;

  void _open(CourseMaterialFolder folder) {
    if (widget.firstFolder == null) {
      showHorusDialog<void>(
        context: context,
        builder: (_) => _FolderListing(
          courseId: widget.courseId,
          scope: widget.scope,
          firstFolder: folder,
        ),
      );
      return;
    }
    setState(() {
      _children.add(folder);
      _offset = 0;
    });
  }

  Future<void> _createFolder(_MaterialPageKey page) async {
    final created = await showHorusDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CourseMaterialFolderForm(
        courseId: page.courseId,
        parentId: page.folderId,
        scope: page.scope,
      ),
    );
    if (mounted &&
        created == true &&
        ref.read(authenticatedUiScopeProvider) == page.scope &&
        _current?.id == page.folderId) {
      ref.invalidate(_materialPages(page));
    }
  }

  Future<void> _uploadFile(
    _MaterialPageKey page,
    CourseDraftUploadKind kind,
  ) async {
    final folderId = page.folderId;
    if (folderId == null ||
        ref.read(authenticatedUiScopeProvider) != page.scope) {
      return;
    }
    final uploaded = await showHorusDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CourseDraftUploadDialog(
        courseId: page.courseId,
        folderId: folderId,
        scope: page.scope,
        kind: kind,
        audienceScoped: true,
      ),
    );
    if (mounted &&
        uploaded == true &&
        ref.read(authenticatedUiScopeProvider) == page.scope &&
        _current?.id == folderId) {
      setState(() => _offset = 0);
      ref.invalidate(
        _materialPages((
          courseId: page.courseId,
          folderId: page.folderId,
          offset: 0,
          scope: page.scope,
        )),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentScope = ref.watch(authenticatedUiScopeProvider);
    final authorized =
        currentScope == widget.scope &&
        ref.watch(authControllerProvider.select((actor) => actor.isReady));
    final folder = _current;
    final page = (
      courseId: widget.courseId,
      folderId: folder?.id,
      offset: _offset,
      scope: widget.scope,
    );
    final request = _materialPages(page);
    final canCreate =
        authorized &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials) &&
        ref
                .watch(
                  _canCreateFolder((
                    courseId: widget.courseId,
                    folderId: folder?.id,
                    scope: widget.scope,
                  )),
                )
                .value ==
            true;
    final create = canCreate ? () => _createFolder(page) : null;
    final content = authorized
        ? ref
              .watch(request)
              .when(
                skipLoadingOnRefresh: false,
                data: (results) => _results(
                  results,
                  create,
                  canCreate && folder != null
                      ? (kind) => _uploadFile(page, kind)
                      : null,
                  canCreate ? folder?.id : null,
                  () => ref.invalidate(request),
                ),
                loading: () => ListView(
                  children: [
                    const HorusLoadingState(inline: true),
                    if (folder == null) ...widget.unfiled,
                  ],
                ),
                error: (_, _) => ListView(
                  children: [
                    HorusErrorState(
                      message: t.course_workspace.file_action_failed,
                      onRetry: () => ref.invalidate(request),
                    ),
                    if (folder == null) ...widget.unfiled,
                  ],
                ),
              )
        : Center(child: Text(t.resource_errors.forbidden));

    if (folder == null) return content;
    return HorusDialog(
      title: Text(authorized ? folder.name : t.course_workspace.materials),
      scrollable: false,
      content: SizedBox(
        width: 560,
        height: MediaQuery.sizeOf(context).height * .50,
        child: content,
      ),
      actions: [
        if (authorized && _children.isNotEmpty)
          TextButton(
            onPressed: () => setState(() {
              _children.removeLast();
              _offset = 0;
            }),
            child: Text(t.shared.back),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.shared.close),
        ),
      ],
    );
  }

  Widget _results(
    _MaterialPage page,
    VoidCallback? create,
    ValueChanged<CourseDraftUploadKind>? upload,
    String? editableFolder,
    VoidCallback onChanged,
  ) {
    final unfiled = widget.unfiled;
    if (create == null &&
        page.folders.isEmpty &&
        page.files.isEmpty &&
        unfiled.isEmpty &&
        _offset == 0) {
      return HorusEmptyState(
        icon: Icons.folder_open_outlined,
        title: _current == null
            ? t.course_workspace.no_materials
            : t.course_workspace.no_draft_files,
      );
    }
    final canAdvance =
        page.folders.length == CourseMaterialAudienceRepository.pageSize ||
        page.files.length == CourseMaterialAudienceRepository.pageSize;
    return ListView(
      key: ValueKey((_current?.id, _offset)),
      children: [
        if (create != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: create,
                  icon: const Icon(Icons.create_new_folder_outlined),
                  label: Text(t.course_workspace.new_folder),
                ),
                if (upload != null)
                  PopupMenuButton<CourseDraftUploadKind>(
                    tooltip: t.course_workspace.upload_material,
                    icon: const Icon(Icons.upload_file_outlined),
                    onSelected: upload,
                    itemBuilder: (_) => [
                      for (final kind in CourseDraftUploadKind.values)
                        PopupMenuItem(
                          value: kind,
                          child: Text(switch (kind) {
                            CourseDraftUploadKind.image =>
                              t.course_workspace.choose_draft_image,
                            CourseDraftUploadKind.video =>
                              t.course_workspace.choose_draft_video,
                            CourseDraftUploadKind.pdf =>
                              t.course_workspace.choose_draft_pdf,
                            CourseDraftUploadKind.text =>
                              t.course_workspace.choose_draft_text,
                          }),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        for (final folder in page.folders)
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(folder.name),
            onTap: () => _open(folder),
          ),
        for (final file in page.files)
          _MaterialFileTile(
            key: ValueKey(file.id),
            file: file,
            courseId: widget.courseId,
            scope: widget.scope,
            editableFolder: editableFolder,
            onChanged: onChanged,
          ),
        if (_offset > 0 || canAdvance)
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              if (_offset > 0)
                TextButton(
                  onPressed: () => setState(
                    () => _offset -= CourseMaterialAudienceRepository.pageSize,
                  ),
                  child: Text(t.extracted.previous),
                ),
              if (canAdvance)
                TextButton(
                  onPressed: () => setState(
                    () => _offset += CourseMaterialAudienceRepository.pageSize,
                  ),
                  child: Text(t.extracted.next),
                ),
            ],
          ),
        ...unfiled,
      ],
    );
  }
}

class _MaterialFileTile extends ConsumerWidget {
  const _MaterialFileTile({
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

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    String folderId,
  ) async {
    bool current() =>
        context.mounted &&
        ref.read(authenticatedUiScopeProvider) == scope &&
        ref
            .read(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    if (!current()) return;
    final title = await promptAcademicDraftName(
      context,
      scope: scope,
      fieldLabel: t.academic.file_title,
      initial: file.title,
    );
    if (title == null || title == file.title || !current()) return;
    try {
      await ref
          .read(academicDraftFolderRepositoryProvider)
          .renameFile(
            courseId: courseId,
            folderId: folderId,
            file: (id: file.id, title: file.title, mime: file.mime),
            newTitle: title,
          );
      if (current()) onChanged();
    } on AppException catch (error) {
      if (context.mounted && current()) {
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
      ),
    );
  }
}
