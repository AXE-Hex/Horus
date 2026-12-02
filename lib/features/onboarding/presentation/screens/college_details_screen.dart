import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/features/colleges/colleges.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/profiles/profiles.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_widgets.dart';
import 'package:horus/shared/utils/directional_icons.dart';

part 'college_details_sections.dart';

class CollegeDetailsScreen extends ConsumerStatefulWidget {
  const CollegeDetailsScreen({super.key, required this.collegeData});

  final Map<String, dynamic> collegeData;

  @override
  ConsumerState<CollegeDetailsScreen> createState() =>
      _CollegeDetailsScreenState();
}

class _CollegeDetailsScreenState extends ConsumerState<CollegeDetailsScreen> {
  int _section = 0;
  Map<String, dynamic> get collegeData => widget.collegeData;
  bool get _hasStats => (collegeData['stats'] as Map<String, dynamic>? ?? {})
      .values
      .any(_meaningfulStat);

  bool _meaningfulStat(dynamic value) {
    final number = value is num ? value : num.tryParse(value?.toString() ?? '');
    return number != null && number > 0;
  }

  @override
  void didUpdateWidget(covariant CollegeDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collegeData['id'] != collegeData['id']) _section = 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    final title = (collegeData['title'] as String Function(Translations))(t);
    final sections = [
      t.navigation.overview,
      t.colleges.details.staff,
      t.colleges.details.departments,
    ];
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.home.colleges),
        leading: BackButton(onPressed: () => context.backToHorus()),
      ),
      body: ListView(
        children: [
          AcademicCatalogHero(
            preview: true,
            facultyId: collegeData['id']?.toString() ?? 'faculty',
            title: title,
            subtitle: t.colleges.details.explore_majors,
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var index = 0; index < sections.length; index++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      key: ValueKey('college-detail-section-$index'),
                      label: Text(sections[index]),
                      selected: _section == index,
                      showCheckmark: false,
                      selectedColor: AppColors.gold500,
                      labelStyle: theme.textTheme.labelLarge?.copyWith(
                        color: _section == index
                            ? AppColors.navy900
                            : theme.colorScheme.onSurface,
                      ),
                      onSelected: (_) => setState(() => _section = index),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          if (_section == 0) ...[
            ref
                .watch(academicCatalogProvider)
                .when(
                  loading: () => const HorusLoadingState(inline: true),
                  error: (_, _) => HorusErrorState(
                    message: t.academic.error,
                    onRetry: () => ref.invalidate(academicCatalogProvider),
                  ),
                  data: (catalog) {
                    final content =
                        catalog.facultyContent[collegeData['id']?.toString()];
                    return content == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: AcademicEducationalSection(content: content),
                          );
                  },
                ),
            if (_hasStats) ...[
              _buildSectionHeader(
                context,
                t.colleges.details.academic_statistics,
                color,
              ),
              const SizedBox(height: 12),
              _buildStatsGrid(context, color),
              const SizedBox(height: AppSpacing.sectionSpacing),
            ],
            _buildSectionHeader(context, t.colleges.details.dean, color),
            const SizedBox(height: 12),
            _buildDeanCard(context, ref, color),
          ] else if (_section == 1) ...[
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: const ValueKey('college-detail-all-staff'),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  context.push(
                    Uri(
                      path: '/academic-staff',
                      queryParameters: {
                        if (allColleges.any(
                          (college) => college.id == collegeData['id'],
                        ))
                          'collegeKey': collegeData['id'].toString()
                        else
                          'collegeId': collegeData['id'].toString(),
                      },
                    ).toString(),
                    extra: collegeData,
                  );
                },
                icon: const Icon(LucideIcons.users),
                label: Text(t.colleges.details.view_all),
              ),
            ),
            _buildStaffList(context, ref, color),
          ] else
            _buildDepartmentsButton(context, ref, collegeData, color),
          const SizedBox(height: AppSpacing.sectionSpacing),
        ],
      ),
    );
  }
}
