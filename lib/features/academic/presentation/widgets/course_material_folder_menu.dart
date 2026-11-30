import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/data/repositories/course_material_audience_repository.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_destination_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/academic_draft_name_dialog.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:uuid/uuid.dart';

enum _FolderCommand { rename, move, copy, archive }

class CourseMaterialFolderMenu extends ConsumerStatefulWidget {
  const CourseMaterialFolderMenu({
    super.key,
    required this.courseId,
    required this.folder,
    required this.parentId,
    required this.audienceRoot,
    required this.scope,
    required this.onRenamed,
    required this.onMoved,
    required this.onCopied,
    required this.onArchived,
  });

  final String courseId;
  final CourseMaterialFolder folder;
  final String? parentId;
  final CourseMaterialFolder audienceRoot;
  final AuthenticatedUiScope scope;
  final ValueChanged<String> onRenamed;
  final VoidCallback onMoved;
  final VoidCallback onCopied;
  final VoidCallback onArchived;

  @override
  ConsumerState<CourseMaterialFolderMenu> createState() =>
      _CourseMaterialFolderMenuState();
}

class _CourseMaterialFolderMenuState
    extends ConsumerState<CourseMaterialFolderMenu> {
  bool _busy = false;
  AcademicDraftFolderCopy? _pendingCopy;

  bool get _ownsScope =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      ref
          .read(authControllerProvider)
          .hasPermission(RolePermission.uploadMaterials);

  Future<void> _run(_FolderCommand command) async {
    if (_busy || !_ownsScope) return;
    setState(() => _busy = true);
    try {
      if (command == _FolderCommand.rename) {
        await _rename();
      } else if (command == _FolderCommand.archive) {
        await ref
            .read(academicDraftFolderRepositoryProvider)
            .setFoldersArchived(
              courseId: widget.courseId,
              parentId: widget.parentId,
              ids: [widget.folder.id],
              archived: true,
            );
        if (_ownsScope) widget.onArchived();
      } else {
        await _place(copy: command == _FolderCommand.copy);
      }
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
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename() async {
    final source = widget.folder;
    final name = await promptAcademicDraftName(
      context,
      fieldLabel: t.course_workspace.folder_name,
      scope: widget.scope,
      initial: source.name,
    );
    if (!_ownsScope || name == null || name == source.name) return;
    await ref
        .read(academicDraftFolderRepositoryProvider)
        .renameFolder(courseId: widget.courseId, folder: source, newName: name);
    if (_ownsScope) widget.onRenamed(name);
  }

  Future<void> _place({required bool copy}) async {
    final parent = widget.parentId;
    if (parent == null) return;
    final action = copy
        ? AcademicDraftPlacementAction.copy
        : AcademicDraftPlacementAction.move;
    final path = await pickAcademicDraftDestination(context, (
      courseId: widget.courseId,
      scope: widget.scope,
      excludedFolderId: parent,
      action: action,
      excludedSubtreeId: widget.folder.id,
    ), restrictedRoot: widget.audienceRoot);
    final destination = path?.lastOrNull?.id;
    if (!mounted || !_ownsScope || destination == null) return;
    if (!copy) {
      await ref
          .read(academicDraftFolderRepositoryProvider)
          .moveFolder(
            courseId: widget.courseId,
            folderId: widget.folder.id,
            expectedParentId: parent,
            destinationId: destination,
          );
      if (_ownsScope) widget.onMoved();
      return;
    }

    final name = await promptAcademicDraftName(
      context,
      fieldLabel: t.course_workspace.folder_name,
      scope: widget.scope,
      actionLabel: t.course_workspace.draft_copy_folder,
    );
    if (!_ownsScope || name == null) return;
    final previous = _pendingCopy;
    final request =
        previous != null &&
            previous.destinationId == destination &&
            previous.name == name
        ? previous
        : (
            courseId: widget.courseId,
            sourceId: widget.folder.id,
            destinationId: destination,
            copyId: const Uuid().v4(),
            name: name,
          );
    _pendingCopy = request;
    await ref.read(academicDraftFolderRepositoryProvider).copyFolder(request);
    _pendingCopy = null;
    if (_ownsScope) widget.onCopied();
  }

  @override
  Widget build(BuildContext context) => PopupMenuButton<_FolderCommand>(
    enabled: !_busy,
    tooltip: t.navigation.more,
    onSelected: _run,
    icon: const Icon(Icons.more_horiz),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: _FolderCommand.rename,
        child: Text(t.course_workspace.rename_draft),
      ),
      PopupMenuItem(
        value: _FolderCommand.archive,
        child: Text(t.course_workspace.draft_archive),
      ),
      if (widget.parentId != null) ...[
        PopupMenuItem(
          value: _FolderCommand.move,
          child: Text(t.course_workspace.draft_move),
        ),
        PopupMenuItem(
          value: _FolderCommand.copy,
          child: Text(t.course_workspace.draft_copy_folder),
        ),
      ],
    ],
  );
}
