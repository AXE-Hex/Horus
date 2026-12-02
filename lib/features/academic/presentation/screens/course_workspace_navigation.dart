part of 'course_workspace_screen.dart';

/// The same routed sections stay visible on desktop and scroll on phones.
class _CourseSectionNavigation extends StatefulWidget {
  const _CourseSectionNavigation({
    required this.section,
    required this.visibleSections,
    required this.onSelected,
    required this.expanded,
  });

  final CourseWorkspaceSection section;
  final List<CourseWorkspaceSection> visibleSections;
  final ValueChanged<CourseWorkspaceSection> onSelected;
  final bool expanded;

  @override
  State<_CourseSectionNavigation> createState() =>
      _CourseSectionNavigationState();
}

class _CourseSectionNavigationState extends State<_CourseSectionNavigation> {
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _revealSelected();
  }

  @override
  void didUpdateWidget(_CourseSectionNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section != widget.section ||
        oldWidget.expanded != widget.expanded) {
      _revealSelected();
    }
  }

  void _revealSelected() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final selectedContext = _selectedKey.currentContext;
    if (!mounted || selectedContext == null) return;
    Scrollable.ensureVisible(selectedContext, alignment: .5);
  });

  @override
  Widget build(BuildContext context) {
    if (widget.expanded) {
      return SingleChildScrollView(
        child: HorusCard(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final section in widget.visibleSections)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: ListTile(
                    key: section == widget.section
                        ? _selectedKey
                        : ValueKey(section),
                    selected: section == widget.section,
                    selectedTileColor: Theme.of(
                      context,
                    ).colorScheme.tertiaryContainer,
                    leading: Icon(_icon(section), size: 20),
                    title: Text(
                      section.label(context),
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(letterSpacing: 0),
                    ),
                    onTap: () => widget.onSelected(section),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        0,
      ),
      child: Row(
        children: [
          for (final section in widget.visibleSections)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: ChoiceChip(
                key: section == widget.section
                    ? _selectedKey
                    : ValueKey(section),
                avatar: Icon(
                  _icon(section),
                  size: 18,
                  color: section == widget.section
                      ? Theme.of(context).colorScheme.onSecondary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                label: Text(section.label(context)),
                selected: section == widget.section,
                selectedColor: Theme.of(context).colorScheme.secondary,
                labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: section == widget.section
                      ? Theme.of(context).colorScheme.onSecondary
                      : Theme.of(context).colorScheme.onSurface,
                ),
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => widget.onSelected(section),
              ),
            ),
        ],
      ),
    );
  }

  IconData _icon(CourseWorkspaceSection section) => switch (section) {
    CourseWorkspaceSection.overview => Icons.dashboard_outlined,
    CourseWorkspaceSection.posts => Icons.campaign_outlined,
    CourseWorkspaceSection.materials => Icons.folder_open_outlined,
    CourseWorkspaceSection.assignments => Icons.assignment_outlined,
    CourseWorkspaceSection.attendance => Icons.fact_check_outlined,
    CourseWorkspaceSection.grades => Icons.grade_outlined,
    CourseWorkspaceSection.schedule => Icons.calendar_month_outlined,
    CourseWorkspaceSection.exams => Icons.event_note_outlined,
    CourseWorkspaceSection.people => Icons.people_outline,
    CourseWorkspaceSection.groups => Icons.groups_outlined,
  };
}
