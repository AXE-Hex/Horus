import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/features/academic/domain/course_material_audience.dart';
import 'package:horus/shared/widgets/horus_search_field.dart';

class CourseMaterialSearch extends StatelessWidget {
  const CourseMaterialSearch({
    super.key,
    required this.controller,
    required this.sort,
    required this.kind,
    required this.root,
    required this.showGrid,
    this.onToggleLayout,
    required this.onChanged,
    required this.onSort,
    required this.onKind,
  });

  final TextEditingController controller;
  final CourseMaterialSort sort;
  final CourseMaterialKind kind;
  final bool root;
  final bool showGrid;
  final VoidCallback? onToggleLayout;
  final ValueChanged<String> onChanged;
  final ValueChanged<CourseMaterialSort> onSort;
  final ValueChanged<CourseMaterialKind> onKind;

  @override
  Widget build(BuildContext context) {
    final labels = t.course_workspace;
    final caption = root
        ? labels.material_find_folders
        : labels.material_find_content;
    final sorts = root
        ? const [
            CourseMaterialSort.title,
            CourseMaterialSort.created,
            CourseMaterialSort.modified,
          ]
        : CourseMaterialSort.values;
    final search = HorusSearchField(
      controller: controller,
      label: caption,
      hintText: caption,
      clearLabel: labels.draft_clear_search,
      showSearchIcon: !ResponsiveHelper.isCompact(context),
      maxLength: 120,
      onChanged: onChanged,
    );
    final controls = <Widget>[
      PopupMenuButton<CourseMaterialSort>(
        tooltip: labels.material_sort,
        icon: const Icon(Icons.sort),
        initialValue: sort,
        onSelected: onSort,
        itemBuilder: (_) => [
          for (final choice in sorts)
            PopupMenuItem(
              value: choice,
              child: Text(switch (choice) {
                CourseMaterialSort.recent => labels.draft_sort_recent,
                CourseMaterialSort.title => labels.draft_sort_title,
                CourseMaterialSort.created => labels.draft_sort_created,
                CourseMaterialSort.modified => labels.draft_sort_modified,
                CourseMaterialSort.size => labels.draft_sort_size,
                CourseMaterialSort.type => labels.draft_sort_type,
              }),
            ),
        ],
      ),
      if (!root)
        PopupMenuButton<CourseMaterialKind>(
          tooltip: labels.material_filter,
          icon: Icon(
            kind == CourseMaterialKind.all
                ? Icons.filter_list
                : Icons.filter_list_alt,
          ),
          initialValue: kind,
          onSelected: onKind,
          itemBuilder: (_) => [
            for (final choice in CourseMaterialKind.values)
              PopupMenuItem(
                value: choice,
                child: Text(switch (choice) {
                  CourseMaterialKind.all => labels.material_filter_all,
                  CourseMaterialKind.image => labels.material_filter_image,
                  CourseMaterialKind.video => labels.material_filter_video,
                  CourseMaterialKind.document =>
                    labels.material_filter_document,
                }),
              ),
          ],
        ),
      if (onToggleLayout != null)
        IconButton(
          tooltip: showGrid
              ? labels.material_show_folder_list
              : labels.material_show_folder_grid,
          icon: Icon(showGrid ? Icons.view_list_outlined : Icons.grid_view),
          onPressed: onToggleLayout,
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 320 ||
            (constraints.maxWidth < 420 &&
                MediaQuery.textScalerOf(context).scale(16) >= 26);
        if (!compact) {
          return Row(
            children: [
              Expanded(child: search),
              ...controls,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            search,
            const SizedBox(height: AppSpacing.xs),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: controls),
          ],
        );
      },
    );
  }
}
