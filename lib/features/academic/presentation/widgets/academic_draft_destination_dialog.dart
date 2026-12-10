import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/presentation/providers/academic_draft_folders_provider.dart';
import 'package:horus/shared/utils/directional_icons.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';

enum AcademicDraftPlacementAction { move, copy }

typedef AcademicDraftDestinationScope = ({
  String courseId,
  AuthenticatedUiScope scope,
  String? excludedFolderId,
  AcademicDraftPlacementAction action,
  String? excludedSubtreeId,
});

Future<List<AcademicDraftFolder>?> pickAcademicDraftDestination(
  BuildContext context,
  AcademicDraftDestinationScope target, {
  AcademicDraftFolder? restrictedRoot,
}) {
  if (restrictedRoot != null) {
    return Navigator.of(context).push<List<AcademicDraftFolder>>(
      MaterialPageRoute(
        builder: (_) => _AcademicDraftDestinationPicker(
          target: target,
          restrictedRoot: restrictedRoot,
        ),
      ),
    );
  }
  return showHorusDialog<List<AcademicDraftFolder>>(
    context: context,
    builder: (_) => _AcademicDraftDestinationPicker(target: target),
  );
}

class _AcademicDraftDestinationPicker extends ConsumerStatefulWidget {
  const _AcademicDraftDestinationPicker({
    required this.target,
    this.restrictedRoot,
  });

  final AcademicDraftDestinationScope target;
  final AcademicDraftFolder? restrictedRoot;

  @override
  ConsumerState<_AcademicDraftDestinationPicker> createState() =>
      _AcademicDraftDestinationPickerState();
}

class _AcademicDraftDestinationPickerState
    extends ConsumerState<_AcademicDraftDestinationPicker> {
  final _path = <AcademicDraftFolder>[];
  int _offset = 0;

  @override
  void initState() {
    super.initState();
    if (widget.restrictedRoot case final root?) _path.add(root);
  }

  AcademicDraftFolderPage get _page => (
    courseId: widget.target.courseId,
    parentId: _path.lastOrNull?.id,
    offset: _offset,
    archived: false,
    query: '',
    sort: AcademicDraftSort.title,
    scope: widget.target.scope,
  );

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.target.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    final page = _page;
    final folders = allowed
        ? ref.watch(academicDraftFoldersProvider(page))
        : null;
    final canSelect =
        folders?.asData != null &&
        !folders!.isLoading &&
        (widget.target.action == AcademicDraftPlacementAction.copy ||
            page.parentId != widget.target.excludedFolderId) &&
        (page.parentId != null || widget.target.excludedSubtreeId != null);
    final content = folders == null
        ? Center(child: Text(t.resource_errors.forbidden))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _locationHeader(context),
              Expanded(
                child: folders.when(
                  skipLoadingOnRefresh: false,
                  loading: () => const HorusLoadingState(),
                  error: (_, _) => HorusErrorState(
                    message: t.course_workspace.file_action_failed,
                    onRetry: () =>
                        ref.invalidate(academicDraftFoldersProvider(page)),
                  ),
                  data: _folderList,
                ),
              ),
              _pagination(folders.asData?.value.length),
            ],
          );
    final confirm = FilledButton(
      onPressed: canSelect
          ? () => Navigator.of(
              context,
            ).pop(List<AcademicDraftFolder>.unmodifiable(_path))
          : null,
      child: Text(switch (widget.target.action) {
        AcademicDraftPlacementAction.move => t.course_workspace.draft_move_here,
        AcademicDraftPlacementAction.copy => t.course_workspace.draft_copy_here,
      }),
    );
    final title = Text(t.course_workspace.draft_move_destination);
    if (widget.restrictedRoot != null) {
      return HorusPageScaffold(
        maxContentWidth: AppLayout.formWidth,
        appBar: AppBar(title: title),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: content),
            if (allowed)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: confirm,
                ),
              ),
          ],
        ),
      );
    }
    return HorusDialog(
      title: title,
      content: SizedBox(
        width: 520,
        height: MediaQuery.sizeOf(context).height * .42,
        child: content,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.shared.cancel),
        ),
        if (allowed) confirm,
      ],
    );
  }

  Widget _locationHeader(BuildContext context) => Row(
    children: [
      if (_path.length > (widget.restrictedRoot == null ? 0 : 1))
        IconButton(
          tooltip: t.extracted.previous,
          icon: Icon(directionalChevron(context, forward: false)),
          onPressed: () => setState(() {
            _path.removeLast();
            _offset = 0;
          }),
        ),
      Expanded(
        child: Text(_path.lastOrNull?.name ?? t.course_workspace.draft_folders),
      ),
    ],
  );

  Widget _folderList(List<AcademicDraftFolder> rows) {
    final eligible = rows
        .where((row) => row.id != widget.target.excludedSubtreeId)
        .toList();
    if (eligible.isEmpty) {
      return HorusEmptyState(
        icon: Icons.folder_open_outlined,
        title: widget.restrictedRoot == null
            ? t.course_workspace.no_draft_folders
            : t.course_workspace.no_materials,
      );
    }
    return ListView.builder(
      itemCount: eligible.length,
      itemBuilder: (context, index) {
        final folder = eligible[index];
        return ListTile(
          leading: const Icon(Icons.folder_outlined),
          title: Text(folder.name),
          trailing: Icon(directionalChevron(context, forward: true)),
          onTap: () => setState(() {
            _path.add(folder);
            _offset = 0;
          }),
        );
      },
    );
  }

  Widget _pagination(int? count) => Wrap(
    children: [
      if (_offset > 0)
        TextButton(
          onPressed: () =>
              setState(() => _offset -= AcademicDraftFolderRepository.pageSize),
          child: Text(t.extracted.previous),
        ),
      if (count == AcademicDraftFolderRepository.pageSize)
        TextButton(
          onPressed: () =>
              setState(() => _offset += AcademicDraftFolderRepository.pageSize),
          child: Text(t.extracted.next),
        ),
    ],
  );
}
