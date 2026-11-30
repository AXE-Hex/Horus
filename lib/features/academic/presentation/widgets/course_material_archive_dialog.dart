import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

typedef _ArchivePage = ({
  String courseId,
  String? folderId,
  int offset,
  AuthenticatedUiScope scope,
});

typedef _ArchivedItems = ({
  List<AcademicDraftFolder> folders,
  List<AcademicDraftFile> files,
});

final _archivedMaterials = FutureProvider.autoDispose
    .family<_ArchivedItems, _ArchivePage>((ref, page) async {
      const empty = (
        folders: <AcademicDraftFolder>[],
        files: <AcademicDraftFile>[],
      );
      if (ref.watch(authenticatedUiScopeProvider) != page.scope ||
          !ref
              .watch(authControllerProvider)
              .hasPermission(RolePermission.uploadMaterials)) {
        return empty;
      }
      final repository = ref.watch(academicDraftFolderRepositoryProvider);
      final folderId = page.folderId;
      final (folders, files) = await (
        repository.list(
          courseId: page.courseId,
          parentId: folderId,
          offset: page.offset,
          archived: true,
        ),
        folderId == null
            ? Future.value(const <AcademicDraftFile>[])
            : repository.listFiles(
                courseId: page.courseId,
                folderId: folderId,
                offset: page.offset,
                archived: true,
              ),
      ).wait;
      return ref.mounted && ref.read(authenticatedUiScopeProvider) == page.scope
          ? (folders: folders, files: files)
          : empty;
    }, retry: (_, _) => null);

class CourseMaterialArchiveDialog extends ConsumerStatefulWidget {
  const CourseMaterialArchiveDialog({
    super.key,
    required this.courseId,
    required this.folderId,
    required this.scope,
    required this.onRestored,
  });

  final String courseId;
  final String? folderId;
  final AuthenticatedUiScope scope;
  final VoidCallback onRestored;

  @override
  ConsumerState<CourseMaterialArchiveDialog> createState() =>
      _CourseMaterialArchiveDialogState();
}

class _CourseMaterialArchiveDialogState
    extends ConsumerState<CourseMaterialArchiveDialog> {
  int _offset = 0;
  bool _saving = false;
  String? _error;

  bool get _ownsScope =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      ref
          .read(authControllerProvider)
          .hasPermission(RolePermission.uploadMaterials);

  _ArchivePage get _page => (
    courseId: widget.courseId,
    folderId: widget.folderId,
    offset: _offset,
    scope: widget.scope,
  );

  Future<void> _restore(String id, {required bool folder}) async {
    if (!_ownsScope || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repository = ref.read(academicDraftFolderRepositoryProvider);
      if (folder) {
        await repository.setFoldersArchived(
          courseId: widget.courseId,
          parentId: widget.folderId,
          ids: [id],
          archived: false,
        );
      } else if (widget.folderId case final folderId?) {
        await repository.setFilesArchived(
          courseId: widget.courseId,
          folderId: folderId,
          ids: [id],
          archived: false,
        );
      }
      if (_ownsScope) {
        setState(() => _offset = 0);
        ref.invalidate(_archivedMaterials(_page));
        widget.onRestored();
      }
    } on AppException catch (error) {
      if (_ownsScope) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _changePage(int delta) => setState(() {
    _offset += delta * AcademicDraftFolderRepository.pageSize;
    _error = null;
  });

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    final provider = _archivedMaterials(_page);
    return PopScope(
      canPop: !_saving || !allowed,
      child: HorusDialog(
        title: Text(t.course_workspace.draft_show_archive),
        scrollable: false,
        content: SizedBox(
          width: 500,
          height: MediaQuery.sizeOf(context).height * .46,
          child: allowed
              ? ref
                    .watch(provider)
                    .when(
                      skipLoadingOnRefresh: false,
                      loading: () => const HorusLoadingState(inline: true),
                      error: (_, _) => HorusErrorState(
                        message: t.course_workspace.file_action_failed,
                        onRetry: () => ref.invalidate(provider),
                      ),
                      data: _items,
                    )
              : Text(t.resource_errors.forbidden),
        ),
        actions: [
          TextButton(
            onPressed: _saving && allowed
                ? null
                : () => Navigator.of(context).pop(),
            child: Text(t.shared.close),
          ),
        ],
      ),
    );
  }

  Widget _items(_ArchivedItems items) {
    final (folders: folders, files: files) = items;
    if (folders.isEmpty && files.isEmpty && _offset == 0) {
      return HorusEmptyState(
        icon: Icons.archive_outlined,
        title: t.course_workspace.draft_archive_empty,
      );
    }
    return ListView(
      children: [
        if (_saving) const LinearProgressIndicator(),
        if (_error case final message?)
          Semantics(liveRegion: true, child: Text(message)),
        for (final folder in folders)
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(folder.name),
            trailing: IconButton(
              onPressed: _saving
                  ? null
                  : () => _restore(folder.id, folder: true),
              tooltip: t.course_workspace.material_restore_folder,
              icon: const Icon(Icons.unarchive_outlined),
            ),
          ),
        for (final file in files)
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(file.title),
            trailing: IconButton(
              onPressed: _saving
                  ? null
                  : () => _restore(file.id, folder: false),
              tooltip: t.course_workspace.material_restore_file,
              icon: const Icon(Icons.unarchive_outlined),
            ),
          ),
        if (_offset > 0 ||
            (files.length == AcademicDraftFolderRepository.pageSize ||
                folders.length == AcademicDraftFolderRepository.pageSize))
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              if (_offset > 0)
                TextButton(
                  onPressed: _saving ? null : () => _changePage(-1),
                  child: Text(t.extracted.previous),
                ),
              if ((files.length == AcademicDraftFolderRepository.pageSize ||
                  folders.length == AcademicDraftFolderRepository.pageSize))
                TextButton(
                  onPressed: _saving ? null : () => _changePage(1),
                  child: Text(t.extracted.next),
                ),
            ],
          ),
      ],
    );
  }
}
