import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_widgets.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Resolve artwork only for an unambiguous faculty and department name match.
String? departmentArtworkId(
  AcademicCatalog catalog,
  CollegeModel college,
  DepartmentModel department,
) {
  if (department.collegeId != college.id) return null;
  final facultyMatches = allColleges
      .where(
        (faculty) =>
            (college.code?.trim().toLowerCase() == faculty.id.toLowerCase()) ||
            college.nameEn.trim().toLowerCase() ==
                faculty.nameEn.trim().toLowerCase(),
      )
      .toList();
  if (facultyMatches.length != 1) return null;
  final name = department.nameEn.trim().toLowerCase();
  if (name.isEmpty) return null;
  final matches = catalog
      .departments(facultyMatches.single.id)
      .where((entry) => entry.nameEn.trim().toLowerCase() == name)
      .toList();
  return matches.length == 1 ? matches.single.id : null;
}

class CollegeDepartmentsScreen extends ConsumerWidget {
  const CollegeDepartmentsScreen({
    super.key,
    required this.college,
    required this.color,
  });

  final CollegeModel college;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final repository = ref.watch(institutionalRepositoryProvider);
    final catalog = ref.watch(academicCatalogProvider).asData?.value;
    final collegeTitle = isArabic ? college.nameAr : college.nameEn;

    return HorusPageScaffold(
      applyPagePadding: false,
      appBar: AppBar(
        title: Text(t.colleges.details.departments),
        leading: BackButton(onPressed: () => context.backToHorus()),
      ),
      body: FutureBuilder<List<DepartmentModel>>(
        future: repository.getDepartments(collegeId: college.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const HorusLoadingState();
          }
          if (snapshot.hasError) {
            return HorusErrorState(
              message: t.enrollment.error_loading,
              onRetry: () => ref.invalidate(institutionalRepositoryProvider),
            );
          }
          final departments = snapshot.data ?? const <DepartmentModel>[];
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverToBoxAdapter(
                  child: AcademicCatalogHero(
                    facultyId: college.id,
                    title: collegeTitle,
                    subtitle: t.colleges.details.departments,
                  ),
                ),
              ),
              if (departments.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: HorusEmptyState(
                    icon: LucideIcons.building,
                    title: t.academic.no_data,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
                  sliver: AcademicCardSliver(
                    itemCount: departments.length,
                    itemBuilder: (context, index) {
                      final department = departments[index];
                      final name = isArabic
                          ? department.nameAr
                          : department.nameEn;
                      return AcademicEntityCard(
                        entityId: catalog == null
                            ? department.id
                            : departmentArtworkId(
                                    catalog,
                                    college,
                                    department,
                                  ) ??
                                  department.id,
                        facultyId: department.collegeId,
                        title: name,
                        subtitle: department.code?.trim().isNotEmpty == true
                            ? department.code!
                            : t.academic_catalog.department,
                        onTap: () => context.push(
                          Uri(
                            path: '/department-detail',
                            queryParameters: {'departmentId': department.id},
                          ).toString(),
                          extra: {'department': department, 'color': color},
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
