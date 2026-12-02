part of 'college_portal_screen.dart';

extension _CollegePortalOverview on _CollegePortalScreenState {
  Widget _buildSliverAppBar(BuildContext context) => SliverAppBar(
    pinned: true,
    title: Text(t.home.colleges),
    leading: IconButton(
      tooltip: t.shared.back,
      icon: const BackButtonIcon(),
      onPressed: () => context.backToHorus(),
    ),
  );

  Widget _buildStatsGrid(
    StaticCollegeData college,
    Color color,
    bool isArabic,
  ) {
    final statsAsync = ref.watch(legacyCollegeStatsProvider(college.id));

    return statsAsync.when(
      data: (stats) {
        final items = [
          (key: 'students', value: stats['students'], icon: LucideIcons.users),
          (
            key: 'academic_staff',
            value: stats['faculty'],
            icon: LucideIcons.userCheck,
          ),
          (
            key: 'teaching_assistants',
            value: stats['assistants'],
            icon: LucideIcons.graduationCap,
          ),
          (
            key: 'published_articles',
            value: stats['research'],
            icon: LucideIcons.fileText,
          ),
        ].where((item) => item.value != null && item.value! > 0).toList();
        if (items.isEmpty) return const SizedBox.shrink();
        return LayoutBuilder(
          builder: (context, constraints) {
            final columns = MediaQuery.textScalerOf(context).scale(16) > 24
                ? 1
                : constraints.maxWidth >= 1000
                ? 4
                : 2;
            final itemWidth =
                (constraints.maxWidth - 12 * (columns - 1)) / columns;
            return Wrap(
              spacing: AppSpacing.gridSpacing,
              runSpacing: AppSpacing.gridSpacing,
              children: [
                for (final item in items)
                  _buildStatItem(
                    item.key,
                    item.value.toString(),
                    item.icon,
                    color,
                    itemWidth,
                  ),
              ],
            );
          },
        );
      },
      loading: () => const HorusLoadingState(),
      error: (error, stackTrace) => HorusErrorState(
        message: t.academic.error,
        onRetry: () => ref.invalidate(legacyCollegeStatsProvider(college.id)),
      ),
    );
  }

  Widget _buildStatItem(
    String key,
    String value,
    IconData icon,
    Color color,
    double width,
  ) {
    final label = t['colleges.details.$key'];

    final cardContent = SizedBox(
      width: width,
      child: AppCard(
        variant: AppCardVariant.academic,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: AppSpacing.fieldSpacing),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );

    return cardContent;
  }

  Widget _buildAboutSection(
    StaticCollegeData college,
    Color color,
    bool isArabic,
  ) => ref
      .watch(academicCatalogProvider)
      .when(
        loading: () => const HorusLoadingState(inline: true),
        error: (_, _) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(academicCatalogProvider),
        ),
        data: (catalog) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.extracted.about_college,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (college.id == 'nursing') ...[
              const AcademicCatalogNotice(note: 'nursing_unknown'),
              const SizedBox(height: 12),
            ],
            if (catalog.facultyContent[college.id] case final content?)
              AcademicEducationalSection(
                key: ValueKey('academic-education-${college.id}'),
                content: content,
              ),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(LucideIcons.building, color: color),
                title: Text(t.academic_catalog.departments),
                onTap: () =>
                    context.push(academicDepartmentsLocation(college.id)),
                subtitle: Text(
                  catalog.departments(college.id).isEmpty
                      ? t.academic_catalog.unconfirmed
                      : catalog.departments(college.id).length.toString(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(LucideIcons.graduationCap, color: color),
                title: Text(t.academic_catalog.programs),
                onTap: () => context.push(academicProgramsLocation(college.id)),
                subtitle: Text(
                  catalog.offerings(college.id).isEmpty
                      ? t.academic_catalog.unconfirmed
                      : catalog.offerings(college.id).length.toString(),
                ),
              ),
            ),
          ],
        ),
      );
}
