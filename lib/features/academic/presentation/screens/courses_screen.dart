import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/features/academic/domain/course.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/utils/directional_icons.dart';
import 'package:horus/shared/utils/content_direction.dart';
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
      data: (data) => _CoursesContent(key: ValueKey(user.id), data: data),
    );
  }
}

class _CoursesContent extends StatefulWidget {
  const _CoursesContent({super.key, required this.data});
  final CourseCatalogState data;

  @override
  State<_CoursesContent> createState() => _CoursesContentState();
}

class _CoursesContentState extends State<_CoursesContent> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = widget.data;
    return DefaultTabController(
      key: ValueKey(data.showCatalog),
      length: data.showCatalog ? 2 : 1,
      child: HorusPageScaffold(
        applyPagePadding: false,
        appBar: AppBar(
          toolbarHeight: 48,
          title: Text(t.courses.title, style: theme.textTheme.titleMedium),
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final padding = AppSpacing.pagePaddingFor(constraints.maxWidth);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: padding,
                  child: TextField(
                    key: const ValueKey('course-search'),
                    onChanged: (query) => setState(() => _query = query),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: t.glass_ui.course_search,
                      labelText: t.glass_ui.course_search,
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      isDense: true,
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerLow,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        borderSide: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                if (data.showCatalog)
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      padding.horizontal / 2,
                      0,
                      padding.horizontal / 2,
                      AppSpacing.lg,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        dividerHeight: 0,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: theme.colorScheme.secondary,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        labelColor: theme.colorScheme.onSecondary,
                        unselectedLabelColor:
                            theme.colorScheme.onSurfaceVariant,
                        labelStyle: theme.textTheme.labelLarge,
                        labelPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl,
                        ),
                        tabs: [
                          Tab(
                            height: AppLayout.minimumTouchTarget,
                            text: t.courses.enrolled,
                          ),
                          Tab(
                            height: AppLayout.minimumTouchTarget,
                            text: t.courses.available,
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: data.showCatalog
                      ? TabBarView(
                          children: [
                            _CourseList(
                              courses: data.enrolledCourses,
                              accessibleIds: data.workspaceCourseIds,
                              query: _query,
                            ),
                            _CourseList(
                              courses: data.availableCourses,
                              accessibleIds: data.workspaceCourseIds,
                              query: _query,
                            ),
                          ],
                        )
                      : _CourseList(
                          courses: data.courses,
                          accessibleIds: data.workspaceCourseIds,
                          query: _query,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CourseList extends StatelessWidget {
  const _CourseList({
    required this.courses,
    required this.accessibleIds,
    required this.query,
  });
  final List<Course> courses;
  final Set<String> accessibleIds;
  final String query;

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = query.trim().toLowerCase();
    final visible = courses
        .where(
          (course) => '${course.code} ${course.name} ${course.nameAr ?? ''}'
              .toLowerCase()
              .contains(normalizedQuery),
        )
        .toList(growable: false);
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = AppSpacing.pagePaddingFor(constraints.maxWidth);
        Widget courseCard(int index) => _CourseCatalogCard(
          key: ValueKey('course-card-${visible[index].id}'),
          course: visible[index],
          canOpen: accessibleIds.contains(visible[index].id),
          compactDescription: false,
        );
        return CustomScrollView(
          slivers: [
            if (visible.isEmpty)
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
                sliver: SliverList.builder(
                  itemCount: visible.length,
                  itemBuilder: (_, index) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: courseCard(index),
                  ),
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
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 24;
    return HorusCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: canOpen
          ? () => context.push('/courses/${Uri.encodeComponent(course.id)}')
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Image.asset(
              'assets/images/HUE1.jpg',
              width: largeText ? 56 : 76,
              height: largeText ? 80 : 104,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: compactDescription ? 2 : null,
                  overflow: compactDescription ? TextOverflow.ellipsis : null,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  course.code,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                if (course.description?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    course.description!,
                    textDirection: contentDirection(
                      course.description!,
                      Directionality.of(context),
                    ),
                    textAlign: Directionality.of(context) == TextDirection.rtl
                        ? TextAlign.right
                        : TextAlign.left,
                    maxLines: compactDescription ? 2 : null,
                    overflow: compactDescription ? TextOverflow.ellipsis : null,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        '${course.credits} ${t.academic.credits}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      canOpen
                          ? directionalChevron(context, forward: true)
                          : Icons.lock_outline,
                      size: 18,
                      color: canOpen
                          ? theme.colorScheme.secondary
                          : theme.colorScheme.onSurfaceVariant,
                      semanticLabel: canOpen
                          ? t.course_workspace.overview
                          : t.course_workspace.access_denied,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
