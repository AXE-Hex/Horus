import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/shared/widgets/horus_search_field.dart';

class AcademicDraftSearch extends StatelessWidget {
  const AcademicDraftSearch({
    super.key,
    required this.controller,
    required this.sort,
    required this.folder,
    required this.enabled,
    required this.onChanged,
    required this.onSort,
  });

  final TextEditingController controller;
  final AcademicDraftSort sort;
  final bool folder;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final ValueChanged<AcademicDraftSort> onSort;

  @override
  Widget build(BuildContext context) {
    final labels = t.course_workspace;
    final caption = folder
        ? labels.draft_search_folders
        : labels.draft_search_files;
    return Row(
      children: [
        Expanded(
          child: HorusSearchField(
            controller: controller,
            label: caption,
            hintText: caption,
            clearLabel: labels.draft_clear_search,
            enabled: enabled,
            showSearchIcon: !ResponsiveHelper.isCompact(context),
            maxLength: 120,
            onChanged: onChanged,
          ),
        ),
        PopupMenuButton<AcademicDraftSort>(
          enabled: enabled,
          tooltip: labels.draft_sort_files,
          icon: const Icon(Icons.sort),
          initialValue: sort,
          onSelected: onSort,
          itemBuilder: (_) => [
            if (!folder)
              PopupMenuItem(
                value: AcademicDraftSort.recent,
                child: Text(labels.draft_sort_recent),
              ),
            PopupMenuItem(
              value: AcademicDraftSort.title,
              child: Text(labels.draft_sort_title),
            ),
            PopupMenuItem(
              value: AcademicDraftSort.created,
              child: Text(labels.draft_sort_created),
            ),
            PopupMenuItem(
              value: AcademicDraftSort.modified,
              child: Text(labels.draft_sort_modified),
            ),
            if (!folder) ...[
              PopupMenuItem(
                value: AcademicDraftSort.size,
                child: Text(labels.draft_sort_size),
              ),
              PopupMenuItem(
                value: AcademicDraftSort.type,
                child: Text(labels.draft_sort_type),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
