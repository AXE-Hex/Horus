import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/institutional/data/models/institutional_models.dart';
import 'package:horus/features/institutional/data/repositories/institutional_repository.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
    final collegeTitle = isArabic ? college.nameAr : college.nameEn;

    return HorusPageScaffold(
      maxContentWidth: 960,
      applyPagePadding: false,
      appBar: HorusAppBar(
        title: Text(collegeTitle),
        leading: IconButton(
          tooltip: t.shared.back,
          onPressed: () => context.backToHorus(),
          icon: const Icon(LucideIcons.arrowLeft),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 20),
            child: Text(
              '${college.studentCount} ${t.extracted.students}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<DepartmentModel>>(
              future: repository.getDepartments(collegeId: college.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const HorusLoadingState();
                }
                if (snapshot.hasError) {
                  return HorusErrorState(
                    message: t.enrollment.error_loading,
                    onRetry: () =>
                        ref.invalidate(institutionalRepositoryProvider),
                  );
                }
                final departments = snapshot.data ?? const <DepartmentModel>[];
                if (departments.isEmpty) {
                  return HorusEmptyState(
                    icon: LucideIcons.building,
                    title: t.academic.no_data,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 32),
                  itemCount: departments.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final department = departments[index];
                    final name = isArabic
                        ? department.nameAr
                        : department.nameEn;
                    return AppCard(
                      variant: AppCardVariant.academic,
                      padding: EdgeInsets.zero,
                      onTap: () => context.push(
                        Uri(
                          path: '/department-detail',
                          queryParameters: {'departmentId': department.id},
                        ).toString(),
                        extra: {'department': department, 'color': color},
                      ),
                      child: Semantics(
                        button: true,
                        label: name,
                        child: ListTile(
                          minTileHeight: 64,
                          leading: Icon(
                            LucideIcons.graduationCap,
                            color: color,
                          ),
                          title: Text(name),
                          subtitle: department.code == null
                              ? null
                              : Text(department.code!),
                          trailing: Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? LucideIcons.chevronLeft
                                : LucideIcons.chevronRight,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
