import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/course_material_audience_repository.dart'
    show CourseMaterialFolder;

/// Arranges one authorized folder page without changing file rows or paging.
class CourseMaterialFolderGrid extends StatelessWidget {
  const CourseMaterialFolderGrid({
    super.key,
    required this.folders,
    required this.onOpen,
  });

  final List<CourseMaterialFolder> folders;
  final ValueChanged<CourseMaterialFolder> onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = AppSpacing.gridSpacing;
      final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final columns = AppLayout.columnsFor(
        constraints.maxWidth,
        minimumWidth: AppLayout.minimumCardWidth * textScale.clamp(1, 2),
        maximumColumns: 4,
      );
      final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final folder in folders)
            SizedBox(
              width: width,
              child: Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(folder.name),
                  onTap: () => onOpen(folder),
                ),
              ),
            ),
        ],
      );
    },
  );
}
