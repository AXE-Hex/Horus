import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/presentation/providers/academic_draft_folders_provider.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_archive_controls.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_destination_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_name_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_search.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_files_dialog.dart';
import 'package:horus/shared/utils/directional_icons.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:uuid/uuid.dart';

enum _DraftFolderAction { rename, move, copy }

class CourseDraftFoldersDialog extends ConsumerStatefulWidget {
  const CourseDraftFoldersDialog({
    super.key,
    required this.courseId,
    required this.scope,
  });

  final String courseId;
  final AuthenticatedUiScope scope;

  @override
  ConsumerState<CourseDraftFoldersDialog> createState() =>
      _CourseDraftFoldersDialogState();
}

class _CourseDraftFoldersDialogState
    extends ConsumerState<CourseDraftFoldersDialog> {
  final _path = <AcademicDraftFolder>[];
  int _offset = 0;
  final _selection = AcademicDraftArchiveSelection();
  bool _saving = false;
  String? _saveError;
  AcademicDraftFolderCopy? _pendingCopy;
  final _search = TextEditingController();
  Timer? _searchDelay;
  bool _showFilters = false;
  String _query = '';
  AcademicDraftSort _sort = AcademicDraftSort.title;

  @override
  void dispose() {
    _searchDelay?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _setListCriteria(String query, AcademicDraftSort sort) {
    if (!_ownsScope || (_query == query && _sort == sort)) return;
    setState(() {
      _query = query;
      _sort = sort;
      _offset = 0;
      _selection.reset();
      _saveError = null;
    });
  }

  void _toggleFilters() {
    _clearSearch();
    _setListCriteria('', AcademicDraftSort.title);
    setState(() => _showFilters = !_showFilters);
  }

  void _clearSearch() {
    _searchDelay?.cancel();
    _search.clear();
  }

  void _queryChanged(String value) {
    _searchDelay?.cancel();
    _searchDelay = Timer(const Duration(milliseconds: 250), () {
      _setListCriteria(value.trim(), _sort);
    });
  }

  AcademicDraftFolderPage get _page => (
    courseId: widget.courseId,
    parentId: _path.lastOrNull?.id,
    offset: _offset,
    archived: _selection.archived,
    query: _query,
    sort: _sort,
    scope: widget.scope,
  );

  bool get _ownsScope =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      ref
          .read(authControllerProvider)
          .hasPermission(RolePermission.uploadMaterials);

  Future<void> _create() async {
    if (!_ownsScope || _saving) return;
    final page = _page;
    final name = await promptAcademicDraftName(
      context,
      scope: widget.scope,
      fieldLabel: t.course_workspace.folder_name,
    );
    if (name == null || !_ownsScope || _page != page) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref
          .read(academicDraftFolderRepositoryProvider)
          .create(courseId: page.courseId, parentId: page.parentId, name: name);
      if (_ownsScope && _page == page) {
        ref.invalidate(academicDraftFoldersProvider(page));
      }
    } on AppException {
      if (_ownsScope && _page == page) {
        setState(() => _saveError = t.course_workspace.folder_save_failed);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _rename(AcademicDraftFolder folder) async {
    if (!_ownsScope || _saving) return;
    final page = _page;
    final name = await promptAcademicDraftName(
      context,
      scope: widget.scope,
      fieldLabel: t.course_workspace.folder_name,
      initial: folder.name,
    );
    if (name == null || name == folder.name || !_ownsScope || _page != page) {
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref
          .read(academicDraftFolderRepositoryProvider)
          .renameFolder(courseId: page.courseId, folder: folder, newName: name);
      if (_ownsScope && _page == page) {
        final parentId = _path.length > 1 ? _path[_path.length - 2].id : null;
        setState(() => _path[_path.length - 1] = (id: folder.id, name: name));
        ref.invalidate(
          academicDraftFoldersProvider((
            courseId: page.courseId,
            parentId: parentId,
            offset: 0,
            archived: false,
            query: '',
            sort: AcademicDraftSort.title,
            scope: page.scope,
          )),
        );
      }
    } on AppException catch (error) {
      if (_ownsScope && _page == page) {
        setState(() => _saveError = error.message);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _move(AcademicDraftFolder folder) async {
    if (!_ownsScope || _saving) return;
    final page = _page;
    final parentId = _path.length > 1 ? _path[_path.length - 2].id : null;
    final destination = await pickAcademicDraftDestination(context, (
      courseId: page.courseId,
      scope: page.scope,
      excludedFolderId: parentId,
      action: AcademicDraftPlacementAction.move,
      excludedSubtreeId: folder.id,
    ));
    if (destination == null || !_ownsScope || _page != page) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref
          .read(academicDraftFolderRepositoryProvider)
          .moveFolder(
            courseId: page.courseId,
            folderId: folder.id,
            expectedParentId: parentId,
            destinationId: destination.lastOrNull?.id,
          );
      if (_ownsScope && _page == page) {
        setState(() {
          _path
            ..clear()
            ..addAll(destination);
          _offset = 0;
        });
        ref.invalidate(academicDraftFoldersProvider);
      }
    } on AppException catch (error) {
      if (_ownsScope && _page == page) {
        setState(() => _saveError = error.message);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _copy(AcademicDraftFolder folder) async {
    if (!_ownsScope || _saving) return;
    final page = _page;
    final destination = await pickAcademicDraftDestination(context, (
      courseId: page.courseId,
      scope: page.scope,
      excludedFolderId: null,
      excludedSubtreeId: folder.id,
      action: AcademicDraftPlacementAction.copy,
    ));
    if (destination == null || !mounted || !_ownsScope || _page != page) return;
    final name = await promptAcademicDraftName(
      context,
      fieldLabel: t.course_workspace.folder_name,
      scope: page.scope,
      initial: folder.name,
      actionLabel: t.course_workspace.draft_copy_folder,
    );
    if (name == null || !_ownsScope || _page != page) return;
    final copy = _folderCopyRequest(
      folder.id,
      destination.lastOrNull?.id,
      name,
    );
    _pendingCopy = copy;
    await _saveCopy(page, destination, copy);
  }

  AcademicDraftFolderCopy _folderCopyRequest(
    String sourceId,
    String? destinationId,
    String name,
  ) {
    final pending = _pendingCopy;
    if (pending != null &&
        pending.sourceId == sourceId &&
        pending.destinationId == destinationId &&
        pending.name == name) {
      return pending;
    }
    return (
      courseId: widget.courseId,
      sourceId: sourceId,
      destinationId: destinationId,
      copyId: const Uuid().v4(),
      name: name,
    );
  }

  Future<void> _saveCopy(
    AcademicDraftFolderPage page,
    List<AcademicDraftFolder> destination,
    AcademicDraftFolderCopy copy,
  ) async {
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref.read(academicDraftFolderRepositoryProvider).copyFolder(copy);
      if (_ownsScope && _page == page) {
        setState(() {
          _pendingCopy = null;
          _path
            ..clear()
            ..addAll(destination)
            ..add((id: copy.copyId, name: copy.name));
          _offset = 0;
        });
        ref.invalidate(academicDraftFoldersProvider);
      }
    } on AppException catch (error) {
      if (_ownsScope && _page == page) {
        setState(() => _saveError = error.message);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _goToDepth(int depth) {
    setState(() {
      _clearSearch();
      _query = '';
      _path.removeRange(depth, _path.length);
      _selection.reset();
      _offset = 0;
      _saveError = null;
    });
  }

  void _toggleArchive() => setState(() {
    _selection.toggleArchive();
    _offset = 0;
    _saveError = null;
  });

  Future<void> _setSelectedArchived() async {
    if (!_ownsScope || _saving || !_selection.hasItems) return;
    final page = _page;
    final selected = _selection.ids;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref
          .read(academicDraftFolderRepositoryProvider)
          .setFoldersArchived(
            courseId: page.courseId,
            parentId: page.parentId,
            ids: selected,
            archived: !page.archived,
          );
      if (_ownsScope && _page == page) {
        setState(() {
          _selection.reset();
          _offset = 0;
        });
        ref.invalidate(academicDraftFoldersProvider);
      }
    } on AppException catch (error) {
      if (_ownsScope && _page == page) {
        setState(() => _saveError = error.message);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    final folders = allowed
        ? ref.watch(academicDraftFoldersProvider(_page))
        : null;
    final labels = t.course_workspace;
    return HorusDialog(
      title: AcademicDraftArchiveHeader(
        title: allowed && _selection.archived
            ? labels.draft_archive
            : labels.draft_folders,
        selection: _selection,
        onToggleArchive: allowed && !_saving ? _toggleArchive : null,
        additionalAction: allowed
            ? IconButton(
                tooltip: _showFilters
                    ? labels.draft_close_search
                    : labels.draft_search_folders,
                onPressed: _saving ? null : _toggleFilters,
                icon: Icon(_showFilters ? Icons.search_off : Icons.search),
              )
            : null,
        onToggleSelection:
            allowed &&
                !_saving &&
                !_selection.archived &&
                (folders?.asData?.value.isNotEmpty == true ||
                    _selection.selecting)
            ? () => setState(_selection.toggleSelection)
            : null,
      ),
      content: SizedBox(
        width: 620,
        height: MediaQuery.sizeOf(context).height * (_showFilters ? .66 : .46),
        child: folders == null
            ? Text(t.resource_errors.forbidden)
            : _folderBody(context, folders),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.shared.close),
        ),
        if (folders?.hasValue == true && _selection.selecting)
          AcademicDraftArchiveAction(
            archived: _selection.archived,
            onPressed: _saving || !_selection.hasItems
                ? null
                : _setSelectedArchived,
          )
        else if (folders?.hasValue == true)
          FilledButton.icon(
            onPressed: _saving ? null : _create,
            icon: const Icon(Icons.create_new_folder_outlined),
            label: Text(labels.new_folder),
          ),
      ],
    );
  }

  Widget _folderActions(AcademicDraftFolder folder) => LayoutBuilder(
    builder: (context, constraints) {
      final compact =
          constraints.maxWidth < 420 ||
          MediaQuery.textScalerOf(context).scale(16) > 24;
      return Wrap(
        spacing: AppSpacing.sm,
        children: [
          TextButton.icon(
            onPressed: _saving
                ? null
                : () => showHorusDialog<void>(
                    context: context,
                    builder: (_) => CourseDraftFilesDialog(
                      courseId: widget.courseId,
                      folder: folder,
                      scope: widget.scope,
                    ),
                  ),
            icon: const Icon(Icons.image_outlined),
            label: Text(t.course_workspace.draft_files),
          ),

          if (compact)
            PopupMenuButton<_DraftFolderAction>(
              enabled: !_saving,
              tooltip: t.navigation.more,
              onSelected: (action) => switch (action) {
                _DraftFolderAction.rename => _rename(folder),
                _DraftFolderAction.move => _move(folder),
                _DraftFolderAction.copy => _copy(folder),
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _DraftFolderAction.rename,
                  child: Text(t.course_workspace.rename_draft),
                ),
                PopupMenuItem(
                  value: _DraftFolderAction.move,
                  child: Text(t.course_workspace.draft_move),
                ),
                PopupMenuItem(
                  value: _DraftFolderAction.copy,
                  child: Text(t.course_workspace.draft_copy_folder),
                ),
              ],
            )
          else ...[
            TextButton.icon(
              onPressed: _saving ? null : () => _rename(folder),
              icon: const Icon(Icons.edit_outlined),
              label: Text(t.course_workspace.rename_draft),
            ),
            TextButton.icon(
              onPressed: _saving ? null : () => _move(folder),
              icon: const Icon(Icons.drive_file_move_outlined),
              label: Text(t.course_workspace.draft_move),
            ),
            TextButton.icon(
              onPressed: _saving ? null : () => _copy(folder),
              icon: const Icon(Icons.copy_outlined),
              label: Text(t.course_workspace.draft_copy_folder),
            ),
          ],
        ],
      );
    },
  );

  Widget _folderBody(
    BuildContext context,
    AsyncValue<List<AcademicDraftFolder>> folders,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            TextButton(
              onPressed: _saving || _path.isEmpty ? null : () => _goToDepth(0),
              child: Text(t.course_workspace.draft_folders),
            ),
            for (var index = 0; index < _path.length; index++) ...[
              Icon(directionalChevron(context, forward: true)),
              TextButton(
                onPressed: _saving || index == _path.length - 1
                    ? null
                    : () => _goToDepth(index + 1),
                child: Text(_path[index].name),
              ),
            ],
          ],
        ),
      ),
      if (_showFilters) ...[
        AcademicDraftSearch(
          controller: _search,
          sort: _sort,
          folder: true,
          enabled: !_saving,
          onChanged: _queryChanged,
          onSort: (sort) {
            _searchDelay?.cancel();
            _setListCriteria(_search.text.trim(), sort);
          },
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
      if (_saving) const LinearProgressIndicator(),
      if (!_selection.selecting && _path.lastOrNull != null)
        _folderActions(_path.last),
      Expanded(
        child: folders.when(
          skipLoadingOnRefresh: false,
          loading: () => const HorusLoadingState(inline: true),
          error: (error, _) => HorusErrorState(
            message:
                error is AppException && error.kind == AppErrorKind.forbidden
                ? t.resource_errors.forbidden
                : t.academic.error,
            onRetry: () => ref.invalidate(academicDraftFoldersProvider(_page)),
          ),
          data: (rows) => rows.isEmpty && _saveError == null
              ? HorusEmptyState(
                  icon: Icons.folder_open_outlined,
                  title: _query.isNotEmpty
                      ? t.course_workspace.draft_folder_search_empty
                      : _selection.archived
                      ? t.course_workspace.draft_archive_empty
                      : t.course_workspace.no_draft_folders,
                )
              : ListView.builder(
                  itemCount: rows.length + (_saveError == null ? 0 : 1),
                  itemBuilder: (context, index) {
                    final error = _saveError;
                    if (error != null && index == 0) {
                      return Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Semantics(liveRegion: true, child: Text(error)),
                      );
                    }
                    final folder = rows[index - (error == null ? 0 : 1)];
                    if (_selection.selecting) {
                      return CheckboxListTile(
                        title: Text(folder.name),
                        value: _selection.contains(folder.id),
                        onChanged: _saving
                            ? null
                            : (selected) => setState(
                                () => _selection.select(
                                  folder.id,
                                  selected == true,
                                ),
                              ),
                      );
                    }
                    return ListTile(
                      leading: const Icon(Icons.folder_outlined),
                      title: Text(folder.name),
                      trailing: Icon(
                        directionalChevron(context, forward: true),
                      ),
                      onTap: _saving
                          ? null
                          : () => setState(() {
                              _clearSearch();
                              _query = '';
                              _path.add(folder);
                              _offset = 0;
                              _saveError = null;
                            }),
                    );
                  },
                ),
        ),
      ),
      if (_offset > 0 ||
          folders.asData?.value.length ==
              AcademicDraftFolderRepository.pageSize)
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            if (_offset > 0)
              TextButton(
                onPressed: _saving
                    ? null
                    : () => setState(() {
                        _selection.reset();
                        _offset -= AcademicDraftFolderRepository.pageSize;
                      }),
                child: Text(t.extracted.previous),
              ),
            if (folders.asData?.value.length ==
                AcademicDraftFolderRepository.pageSize)
              TextButton(
                onPressed: _saving
                    ? null
                    : () => setState(() {
                        _selection.reset();
                        _offset += AcademicDraftFolderRepository.pageSize;
                      }),
                child: Text(t.extracted.next),
              ),
          ],
        ),
    ],
  );
}
