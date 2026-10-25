part of 'college_portal_screen.dart';

extension _CollegePortalOverview on _CollegePortalScreenState {
  Widget _buildSliverAppBar(
    BuildContext context,
    StaticCollegeData college,
    String title,
    Color color,
  ) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: color,
      leading: IconButton(
        tooltip: t.shared.back,
        icon: const BackButtonIcon(),
        onPressed: () => context.backToHorus(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color,
                    color.withValues(alpha: 0.7),
                    color.withValues(alpha: 0.9),
                  ],
                ),
              ),
              child: Opacity(
                opacity: 0.1,
                child: Icon(
                  LucideIcons.school,
                  size: 200,
                  color: AppColors.white,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.navy950.withValues(alpha: 0.2),
                    AppColors.navy950.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${t.extracted.est} ${college.established}',
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: AppColors.white),
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.5),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.white,
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(
    StaticCollegeData college,
    Color color,
    bool isArabic,
  ) {
    final statsAsync = ref.watch(legacyCollegeStatsProvider(college.id));

    return statsAsync.when(
      data: (stats) => LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildStatItem(
                'students',
                stats['students']?.toString() ?? '—',
                LucideIcons.users,
                color,
                itemWidth,
              ),
              _buildStatItem(
                'academic_staff',
                stats['faculty']?.toString() ?? '—',
                LucideIcons.userCheck,
                color,
                itemWidth,
              ),
              _buildStatItem(
                'teaching_assistants',
                stats['assistants']?.toString() ?? '—',
                LucideIcons.graduationCap,
                color,
                itemWidth,
              ),
              _buildStatItem(
                'published_articles',
                stats['research']?.toString() ?? '—',
                LucideIcons.fileText,
                color,
                itemWidth,
              ),
            ],
          );
        },
      ),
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

    final cardContent = AppCard(
      variant: AppCardVariant.academic,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: width,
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
            const SizedBox(height: 16),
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
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.info, color: color, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                t.extracted.about_college,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildExpandableCard(
          t.extracted.origins_roots,
          isArabic ? college.about.originsAr : college.about.originsEn,
          color,
          0,
        ),
        const SizedBox(height: 12),
        _buildExpandableCard(
          t.extracted.vision_mission,
          '${isArabic ? college.about.visionAr : college.about.visionEn}\n\n${isArabic ? college.about.missionAr : college.about.missionEn}',
          color,
          1,
        ),
        const SizedBox(height: 12),
        _buildExpandableCard(
          t.extracted.strategic_goals,
          (isArabic ? college.about.goalsAr : college.about.goalsEn).join(
            '\n• ',
          ),
          color,
          2,
        ),
      ],
    );
  }

  Widget _buildExpandableCard(
    String title,
    String content,
    Color color,
    int index,
  ) {
    return AppCard(
      variant: AppCardVariant.standard,
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        title: Text(title),
        textColor: color,
        iconColor: color,
        childrenPadding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
        children: [Text(content)],
      ),
    ).animate().fadeIn(delay: (index * 150).ms).slideX(begin: 0.1);
  }
}
