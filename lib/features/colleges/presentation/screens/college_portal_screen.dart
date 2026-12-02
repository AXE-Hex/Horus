import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/features/colleges/colleges.dart';
import '../catalog/academic_catalog_widgets.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';

part 'college_portal_overview.dart';
part 'college_portal_staff_sections.dart';
part 'college_portal_departments.dart';

class CollegePortalScreen extends ConsumerStatefulWidget {
  final StaticCollegeData college;

  const CollegePortalScreen({super.key, required this.college});

  @override
  ConsumerState<CollegePortalScreen> createState() =>
      _CollegePortalScreenState();
}

class _CollegePortalScreenState extends ConsumerState<CollegePortalScreen> {
  int _section = 0;

  @override
  void didUpdateWidget(covariant CollegePortalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.college.id != widget.college.id) _section = 0;
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final college = widget.college;
    final title = isArabic ? college.nameAr : college.nameEn;
    final color = Theme.of(context).colorScheme.primary;
    final sections = [
      t.navigation.overview,
      t.colleges.details.staff,
      t.colleges.details.departments,
      t.academic_catalog.programs,
    ];
    return HorusPageScaffold(
      applyPagePadding: false,
      body: CustomScrollView(
        key: ValueKey('faculty-scroll-${college.id}'),
        primary: false,
        slivers: [
          _buildSliverAppBar(context),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverToBoxAdapter(
              child: AcademicCatalogHero(
                preview: true,
                facultyId: college.id,
                title: title,
                subtitle: t.academic_catalog.title,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  for (var index = 0; index < sections.length; index++)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.sm,
                      ),
                      child: ChoiceChip(
                        key: ValueKey('college-section-$index'),
                        label: Text(sections[index]),
                        selected: _section == index,
                        showCheckmark: false,
                        selectedColor: AppColors.gold500,
                        labelStyle: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(
                              color: _section == index
                                  ? AppColors.navy900
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                        onSelected: (_) {
                          if (index >= 2) {
                            context.push(
                              _facultyDirectoryLocation(college, index),
                            );
                          } else {
                            setState(() => _section = index);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: switch (_section) {
                  1 => [
                    _buildDeanSection(college, color, isArabic),
                    const SizedBox(height: AppSpacing.fieldSpacing),
                    _buildStaffSection(college, color, isArabic),
                  ],
                  _ => [
                    if (college.id != 'nursing')
                      _buildStatsGrid(college, color, isArabic),
                    const SizedBox(height: AppSpacing.fieldSpacing),
                    _buildAboutSection(college, color, isArabic),
                  ],
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
