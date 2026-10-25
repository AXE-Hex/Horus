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
        maxContentWidth: double.infinity,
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
        body: Column(
          children: [
            Expanded(
              child: data.showCatalog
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
          ],
        ),
      ),
    );
  }
}

class _CourseList extends StatefulWidget {
  const _CourseList({required this.courses, required this.accessibleIds});

  final List<Course> courses;
  final Set<String> accessibleIds;

  @override
  State<_CourseList> createState() => _CourseListState();
}

class _CourseListState extends State<_CourseList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _query.trim().toLowerCase();
    final courses = widget.courses
        .where(
          (course) => '${course.code} ${course.name} ${course.nameAr ?? ''}'
              .toLowerCase()
              .contains(normalizedQuery),
        )
        .toList(growable: false);
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = AppSpacing.pagePaddingFor(constraints.maxWidth);
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final columns = scale > 1.5
            ? 1
            : AppLayout.columnsFor(
                constraints.maxWidth - padding.horizontal,
                minimumWidth: 310 * scale.clamp(1, 1.5),
                gap: AppSpacing.lg,
              );
        Widget courseCard(int index) => _CourseCatalogCard(
          key: ValueKey('course-card-${courses[index].id}'),
          course: courses[index],
          canOpen: widget.accessibleIds.contains(courses[index].id),
          compactDescription: columns > 1,
        );
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: padding,
              sliver: SliverToBoxAdapter(
                child: TextField(
                  key: const ValueKey('course-search'),
                  onChanged: (query) => setState(() => _query = query),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: t.glass_ui.course_search,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
            ),
            if (courses.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: HorusEmptyState(
                  icon: Icons.search_outlined,
                  title: normalizedQuery.isEmpty
                      ? t.course_workspace.no_courses
                      : t.glass_ui.no_search_results,
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  padding.horizontal / 2,
                  0,
                  padding.horizontal / 2,
                  AppSpacing.xxxl,
                ),
                sliver: columns == 1
                    ? SliverList.builder(
                        itemCount: courses.length,
                        itemBuilder: (_, index) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: courseCard(index),
                        ),
                      )
                    : SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: AppSpacing.lg,
                          mainAxisSpacing: AppSpacing.lg,
                          mainAxisExtent: 224 + (scale - 1).clamp(0, .5) * 160,
                        ),
                        itemCount: courses.length,
                        itemBuilder: (_, index) => courseCard(index),
                      ),
              ),
          ],
        );
      },
    );
  }
}

class _CourseCatalogCard extends StatelessWidget {
  const _CourseCatalogCard({
    super.key,
    required this.course,
    required this.canOpen,
    required this.compactDescription,
  });
  final Course course;
  final bool canOpen;
  final bool compactDescription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final arabic = t.$meta.locale.languageCode == 'ar';
    final name = arabic && course.nameAr?.trim().isNotEmpty == true
        ? course.nameAr!
        : course.name;
    return HorusCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      onTap: canOpen
          ? () => context.push('/courses/${Uri.encodeComponent(course.id)}')
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                course.code,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule_outlined, size: 16),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      '${course.credits} ${t.academic.credits}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: compactDescription ? 3 : null,
                  overflow: compactDescription ? TextOverflow.ellipsis : null,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Icon(
                canOpen ? Icons.chevron_right : Icons.lock_outline,
                semanticLabel: canOpen
                    ? t.course_workspace.overview
                    : t.course_workspace.access_denied,
              ),
            ],
          ),
          if (course.description?.trim().isNotEmpty == true) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              course.description!,
              maxLines: compactDescription ? 2 : null,
              overflow: compactDescription ? TextOverflow.ellipsis : null,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
