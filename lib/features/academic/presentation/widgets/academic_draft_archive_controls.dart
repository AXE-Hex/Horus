import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/utils/responsive_helper.dart';

/// Selection applies to the current list page.
class AcademicDraftArchiveSelection {
  final _ids = <String>{};
  bool archived = false;
  bool _selecting = false;

  bool get selecting => _selecting || archived;
  bool get hasItems => _ids.isNotEmpty;
  List<String> get ids => List.unmodifiable(_ids);

  bool contains(String id) => _ids.contains(id);

  void select(String id, bool selected) {
    if (selected) {
      _ids.add(id);
    } else {
      _ids.remove(id);
    }
  }

  void toggleArchive() {
    archived = !archived;
    reset();
  }

  void toggleSelection() {
    _selecting = !_selecting;
    _ids.clear();
  }

  void reset() {
    _selecting = false;
    _ids.clear();
  }
}

class AcademicDraftArchiveHeader extends StatelessWidget {
  const AcademicDraftArchiveHeader({
    super.key,
    required this.title,
    required this.selection,
    this.onToggleArchive,
    this.onToggleSelection,
    this.additionalAction,
  });

  final String title;
  final AcademicDraftArchiveSelection selection;
  final VoidCallback? onToggleArchive;
  final VoidCallback? onToggleSelection;
  final Widget? additionalAction;

  @override
  Widget build(BuildContext context) {
    final actions = [
      ?additionalAction,
      if (onToggleSelection != null)
        IconButton(
          onPressed: onToggleSelection,
          tooltip: selection.selecting
              ? t.course_workspace.draft_cancel_selection
              : t.course_workspace.draft_select_items,
          icon: Icon(
            selection.selecting ? Icons.close : Icons.checklist_outlined,
          ),
        ),
      if (onToggleArchive != null)
        IconButton(
          onPressed: onToggleArchive,
          tooltip: selection.archived
              ? t.course_workspace.draft_show_active
              : t.course_workspace.draft_show_archive,
          icon: Icon(
            selection.archived
                ? Icons.folder_open_outlined
                : Icons.inventory_2_outlined,
          ),
        ),
    ];
    if (additionalAction != null &&
        (ResponsiveHelper.isCompact(context) ||
            MediaQuery.textScalerOf(context).scale(16) >= 24)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title),
          Wrap(alignment: WrapAlignment.end, children: actions),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: Text(title)),
        ...actions,
      ],
    );
  }
}

class AcademicDraftArchiveAction extends StatelessWidget {
  const AcademicDraftArchiveAction({
    super.key,
    required this.archived,
    required this.onPressed,
  });

  final bool archived;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    icon: Icon(archived ? Icons.unarchive_outlined : Icons.archive_outlined),
    label: Text(
      archived
          ? t.course_workspace.draft_restore_selected
          : t.course_workspace.draft_archive_selected,
    ),
  );
}
