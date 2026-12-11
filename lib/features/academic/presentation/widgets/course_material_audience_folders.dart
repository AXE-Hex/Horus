import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/course_material_audience_repository.dart';
import 'package:horus/features/academic/domain/course_material_audience.dart';
import 'package:horus/features/academic/presentation/widgets/course_draft_upload_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_archive_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_batch_upload_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_file_tile.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_folder_form.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_folder_menu.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_folder_tiles.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_search.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';

part 'course_material_folder_screen.dart';

String courseMaterialsLocation(String courseId) =>
    '/courses/${Uri.encodeComponent(courseId)}/materials';

String _folderLocation(String courseId, String folderId) =>
    '${courseMaterialsLocation(courseId)}/folders/${Uri.encodeComponent(folderId)}';

typedef _MaterialPageKey = ({
  String courseId,
  String? folderId,
  int offset,
  String query,
  CourseMaterialSort sort,
  CourseMaterialKind kind,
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
          query: page.query,
          sort: switch (page.sort) {
            CourseMaterialSort.created => CourseMaterialSort.created,
            CourseMaterialSort.modified => CourseMaterialSort.modified,
            _ => CourseMaterialSort.title,
          },
        ),
        page.folderId == null
            ? Future.value(const <CourseMaterialFile>[])
            : repository.listFiles(
                courseId: page.courseId,
                folderId: page.folderId!,
                offset: page.offset,
                query: page.query,
                sort: page.sort,
                kind: page.kind,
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

final _folderBrowsingMemory = Provider.autoDispose
    .family<
      _FolderBrowsingMemory,
      ({String courseId, AuthenticatedUiScope scope})
    >((_, _) => _FolderBrowsingMemory());

final class _FolderBrowsingMemory {
  final storage = PageStorageBucket();
  final filters = <String?, _FolderListingSettings>{};
  bool showGrid = false;
}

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

final _canAssignLegacyAudience = FutureProvider.autoDispose
    .family<bool, _MaterialParent>((ref, parent) async {
      final folderId = parent.folderId;
      if (folderId == null ||
          ref.watch(authenticatedUiScopeProvider) != parent.scope ||
          !ref
              .watch(authControllerProvider)
              .hasPermission(RolePermission.uploadMaterials)) {
        return false;
      }
      final eligible = await ref
          .watch(courseMaterialAudienceRepositoryProvider)
          .canAssignLegacyAudience(
            courseId: parent.courseId,
            folderId: folderId,
          );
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
      memory: ref.watch(
        _folderBrowsingMemory((courseId: courseId, scope: scope)),
      ),
      unfiled: unfiled,
    );
  }
}

class _FolderListing extends ConsumerStatefulWidget {
  const _FolderListing({
    super.key,
    required this.courseId,
    required this.scope,
    required this.memory,
    this.firstFolder,
    this.ancestors = const [],
    this.unfiled = const [],
  });

  final String courseId;
  final AuthenticatedUiScope scope;
  final _FolderBrowsingMemory memory;
  final CourseMaterialFolder? firstFolder;
  final List<CourseMaterialFolder> ancestors;
  final List<Widget> unfiled;

  @override
  ConsumerState<_FolderListing> createState() => _FolderListingState();
}

typedef _FolderListingSettings = ({
  String searchText,
  CourseMaterialSort? sort,
  CourseMaterialKind kind,
  int offset,
});

class _FolderListingState extends ConsumerState<_FolderListing> {
  final _search = TextEditingController();
  Timer? _searchDelay;
  String _query = '';
  CourseMaterialSort? _selectedSort;
  CourseMaterialKind _kind = CourseMaterialKind.all;
  int _offset = 0;

  CourseMaterialSort get _sort =>
      _selectedSort ??
      (_current == null ? CourseMaterialSort.title : CourseMaterialSort.recent);

  _MaterialPageKey get _page => (
    courseId: widget.courseId,
    folderId: _current?.id,
    offset: _offset,
    query: _query,
    sort: _sort,
    kind: _kind,
    scope: widget.scope,
  );

  void _setSearch(
    String query,
    CourseMaterialSort sort,
    CourseMaterialKind kind,
  ) {
    if (!mounted || ref.read(authenticatedUiScopeProvider) != widget.scope) {
      return;
    }
    setState(() {
      _query = query.trim();
      _selectedSort = sort;
      _kind = kind;
      _offset = 0;
    });
  }

  @override
  void initState() {
    super.initState();
    final previous = widget.memory.filters[widget.firstFolder?.id];
    if (previous == null) return;
    _search.text = previous.searchText;
    _query = previous.searchText.trim();
    _selectedSort = previous.sort;
    _kind = previous.kind;
    _offset = previous.offset;
  }

  @override
  void dispose() {
    _searchDelay?.cancel();
    final searchText = _search.text;
    widget.memory.filters[widget.firstFolder?.id] = (
      searchText: searchText,
      sort: _selectedSort,
      kind: _kind,
      offset: searchText.trim() == _query ? _offset : 0,
    );
    _search.dispose();
    super.dispose();
  }

  CourseMaterialFolder? get _current => widget.firstFolder;

  String? get _parentId => widget.ancestors.lastOrNull?.id;

  CourseMaterialFolder? get _audienceRoot =>
      widget.ancestors.firstOrNull ?? widget.firstFolder;

  void _back() {
    final parent = _parentId;
    context.go(
      parent == null
          ? courseMaterialsLocation(widget.courseId)
          : _folderLocation(widget.courseId, parent),
    );
  }

  void _open(CourseMaterialFolder folder) =>
      context.go(_folderLocation(widget.courseId, folder.id));

  Future<void> _createFolder(_MaterialPageKey page) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CourseMaterialFolderForm(
          courseId: page.courseId,
          parentId: page.folderId,
          scope: page.scope,
        ),
      ),
    );
    if (mounted &&
        created == true &&
        ref.read(authenticatedUiScopeProvider) == page.scope &&
        _current?.id == page.folderId) {
      ref.invalidate(_materialPages(page));
    }
  }

  Future<void> _assignAudience(CourseMaterialFolder folder) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CourseMaterialFolderForm(
          courseId: widget.courseId,
          parentId: null,
          scope: widget.scope,
          legacyFolder: folder,
        ),
      ),
    );
    if (mounted &&
        updated == true &&
        _current?.id == folder.id &&
        ref.read(authenticatedUiScopeProvider) == widget.scope) {
      ref.invalidate(_canAssignLegacyAudience);
      ref.invalidate(_canCreateFolder);
      ref.invalidate(_materialPages);
    }
  }

  Future<void> _uploadFile(
    _MaterialPageKey page,
    CourseDraftUploadKind? kind,
  ) async {
    final folderId = page.folderId;
    if (folderId == null ||
        ref.read(authenticatedUiScopeProvider) != page.scope) {
      return;
    }
    if (kind == null) {
      await showHorusDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => CourseMaterialBatchUploadDialog(
          courseId: page.courseId,
          folderId: folderId,
          scope: page.scope,
          onUploaded: () => _refreshAfterUpload(page, folderId),
        ),
      );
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
    if (uploaded == true) _refreshAfterUpload(page, folderId);
  }

  void _refreshAfterUpload(_MaterialPageKey page, String folderId) {
    if (mounted &&
        ref.read(authenticatedUiScopeProvider) == page.scope &&
        _current?.id == folderId) {
      setState(() => _offset = 0);
      ref.invalidate(_materialPages(_page));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentScope = ref.watch(authenticatedUiScopeProvider);
    final authorized =
        currentScope == widget.scope &&
        ref.watch(authControllerProvider.select((actor) => actor.isReady));
    final folder = _current;
    final page = _page;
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
    final canAssign =
        !canCreate &&
        authorized &&
        folder != null &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials) &&
        ref
                .watch(
                  _canAssignLegacyAudience((
                    courseId: widget.courseId,
                    folderId: folder.id,
                    scope: widget.scope,
                  )),
                )
                .value ==
            true;
    final assign = canAssign ? () => _assignAudience(folder) : null;
    final state = authorized ? ref.watch(request) : null;
    final content =
        state?.when(
          skipLoadingOnRefresh: false,
          data: (results) => _results(
            results,
            create,
            assign,
            canCreate && folder != null
                ? (kind) => _uploadFile(page, kind)
                : null,
            canCreate ? folder?.id : null,
            () {
              if (mounted &&
                  _current?.id == page.folderId &&
                  ref.read(authenticatedUiScopeProvider) == page.scope) {
                ref.invalidate(request);
              }
            },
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
        ) ??
        Center(child: Text(t.resource_errors.forbidden));

    final listing = authorized
        ? PageStorage(
            bucket: widget.memory.storage,
            child: Column(
              children: [
                CourseMaterialSearch(
                  controller: _search,
                  sort: _sort,
                  kind: _kind,
                  root: folder == null,
                  showGrid: widget.memory.showGrid,
                  onToggleLayout: (state?.asData?.value.folders.length ?? 0) < 2
                      ? null
                      : () => setState(
                          () =>
                              widget.memory.showGrid = !widget.memory.showGrid,
                        ),
                  onChanged: (value) {
                    _searchDelay?.cancel();
                    _searchDelay = Timer(
                      const Duration(milliseconds: 250),
                      () => _setSearch(value, _sort, _kind),
                    );
                  },
                  onSort: (sort) {
                    _searchDelay?.cancel();
                    _setSearch(_search.text, sort, _kind);
                  },
                  onKind: (kind) {
                    _searchDelay?.cancel();
                    _setSearch(_search.text, _sort, kind);
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                Expanded(child: content),
              ],
            ),
          )
        : content;
    if (folder == null) return listing;
    return PopScope(
      canPop: _parentId == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _parentId != null) _back();
      },
      child: HorusPageScaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _back),
          title: Text(authorized ? folder.name : t.course_workspace.materials),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (authorized)
              Wrap(
                spacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: () =>
                        context.go(courseMaterialsLocation(widget.courseId)),
                    child: Text(t.course_workspace.materials),
                  ),
                  for (final ancestor in widget.ancestors)
                    TextButton(
                      onPressed: () => context.go(
                        _folderLocation(widget.courseId, ancestor.id),
                      ),
                      child: Text(ancestor.name),
                    ),
                ],
              ),
            Expanded(child: listing),
          ],
        ),
      ),
    );
  }

  Widget _results(
    _MaterialPage page,
    VoidCallback? create,
    VoidCallback? assign,
    ValueChanged<CourseDraftUploadKind?>? upload,
    String? editableFolder,
    VoidCallback onChanged,
  ) {
    final unfiled = widget.unfiled;
    final hasResults = page.folders.isNotEmpty || page.files.isNotEmpty;
    final filtering = _query.isNotEmpty || _kind != CourseMaterialKind.all;
    if (create == null &&
        assign == null &&
        !hasResults &&
        !filtering &&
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
      key: PageStorageKey((_page, widget.memory.showGrid)),
      children: [
        if (assign != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: assign,
              icon: const Icon(Icons.lock_open_outlined),
              label: Text(t.course_workspace.material_assign_audience),
            ),
          ),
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
                if (editableFolder != null && _current != null)
                  CourseMaterialFolderMenu(
                    key: ValueKey(editableFolder),
                    courseId: widget.courseId,
                    folder: _current!,
                    parentId: _parentId,
                    audienceRoot: _audienceRoot!,
                    scope: widget.scope,
                    onRenamed: () {
                      ref.invalidate(
                        _folderPath((
                          courseId: widget.courseId,
                          folderId: editableFolder,
                          scope: widget.scope,
                        )),
                      );
                      ref.invalidate(_materialPages);
                    },
                    onMoved: () {
                      ref.invalidate(_materialPages);
                      _back();
                    },
                    onCopied: () => ref.invalidate(_materialPages),
                    onArchived: () {
                      ref.invalidate(_materialPages);
                      _back();
                    },
                  ),
                IconButton(
                  tooltip: t.course_workspace.draft_show_archive,
                  icon: const Icon(Icons.inventory_2_outlined),
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CourseMaterialArchiveScreen(
                        courseId: widget.courseId,
                        folderId: editableFolder,
                        scope: widget.scope,
                        onRestored: onChanged,
                      ),
                    ),
                  ),
                ),
                if (upload != null)
                  PopupMenuButton<({CourseDraftUploadKind? kind})>(
                    tooltip: t.academic.upload_files,
                    icon: const Icon(Icons.upload_file_outlined),
                    onSelected: (action) => upload(action.kind),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: (kind: null),
                        child: Text(t.course_workspace.material_batch_upload),
                      ),
                      for (final kind in CourseDraftUploadKind.values)
                        PopupMenuItem(
                          value: (kind: kind),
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
        if (widget.memory.showGrid && page.folders.isNotEmpty)
          CourseMaterialFolderGrid(folders: page.folders, onOpen: _open)
        else
          for (final folder in page.folders)
            ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: Text(folder.name),
              onTap: () => _open(folder),
            ),
        if (_current case final folder?)
          for (final file in page.files)
            CourseMaterialFileTile(
              key: ValueKey(file.id),
              file: file,
              courseId: widget.courseId,
              folderId: folder.id,
              scope: widget.scope,
              editableFolder: editableFolder,
              audienceRoot: editableFolder == null ? null : _audienceRoot,
              onChanged: onChanged,
            ),
        if (filtering && !hasResults)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(t.course_workspace.material_search_empty),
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
