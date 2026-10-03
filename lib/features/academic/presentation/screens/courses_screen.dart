import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) {
      return HorusPageScaffold(
        appBar: AppBar(title: Text(t.courses.title)),
        body: HorusEmptyState(
          icon: Icons.school_outlined,
          title: t.courses.no_courses_available,
        ),
      );
    }

    final catalog = ref.watch(courseCatalogProvider(user.id));
    return catalog.when(
      loading: () => HorusPageScaffold(
        appBar: AppBar(title: Text(t.courses.title)),
        body: const HorusLoadingState(),
      ),
      error: (_, _) => HorusPageScaffold(
        appBar: AppBar(title: Text(t.courses.title)),
        body: HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(courseCatalogProvider(user.id)),
        ),
      ),
      data: (data) => _CoursesContent(data: data),
    );
  }
}

class _CoursesContent extends StatelessWidget {
  const _CoursesContent({required this.data});

  final CourseCatalogState data;

  @override
  Widget build(BuildContext context) {
    final tabCount = data.showCatalog ? 2 : 1;
    return DefaultTabController(
      length: tabCount,
      child: HorusPageScaffold(
        maxContentWidth: AppLayout.readingWidth,
        applyPagePadding: false,
        appBar: AppBar(
          title: Text(t.courses.title),
          bottom: data.showCatalog
              ? TabBar(
                  tabs: [
                    Tab(text: t.courses.enrolled),
                    Tab(text: t.courses.available),
                  ],
                )
              : null,
        ),
        body: data.showCatalog
            ? TabBarView(
                children: [
                  _CourseList(
                    courses: data.enrolledCourses,
                    accessibleIds: data.workspaceCourseIds,
                  ),
                  _CourseList(
                    courses: data.availableCourses,
                    accessibleIds: data.workspaceCourseIds,
                  ),
                ],
              )
            : _CourseList(
                courses: data.courses,
                accessibleIds: data.workspaceCourseIds,
              ),
      ),
    );
  }
}

class _CourseList extends StatelessWidget {
  const _CourseList({required this.courses, required this.accessibleIds});

  final List<Course> courses;
  final Set<String> accessibleIds;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return HorusEmptyState(
        icon: Icons.school_outlined,
        title: t.course_workspace.no_courses,
      );
    }

    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xxxl,
      ),
      itemCount: courses.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final course = courses[index];
        final canOpen = accessibleIds.contains(course.id);
        final isArabic = t.$meta.locale.languageCode == 'ar';
        final name = isArabic
            ? (course.nameAr?.trim().isNotEmpty == true
                  ? course.nameAr!
                  : course.name)
            : course.name;

        return HorusCard(
          onTap: canOpen
              ? () => context.push('/courses/${Uri.encodeComponent(course.id)}')
              : null,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  Icons.menu_book_outlined,
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.code,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(name, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${course.credits} ${t.academic.credits}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (canOpen)
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                  semanticLabel: MaterialLocalizations.of(
                    context,
                  ).openAppDrawerTooltip,
                ),
            ],
          ),
        );
      },
    );
  }
}
