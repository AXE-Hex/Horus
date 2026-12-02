part of 'college_details_screen.dart';

extension _CollegeDetailsSections on _CollegeDetailsScreenState {
  Widget _buildSectionHeader(BuildContext context, String title, Color accent) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
      ],
    );
  }

  Widget _buildDeanCard(BuildContext context, WidgetRef ref, Color accent) {
    final staffAsync = ref.watch(
      legacyCollegeStaffProvider(collegeData['id']?.toString() ?? ''),
    );
    return staffAsync.when(
      loading: () => const HorusLoadingState(inline: true),
      error: (error, stackTrace) => HorusErrorState(
        message: t.academic.error,
        onRetry: () => ref.invalidate(
          legacyCollegeStaffProvider(collegeData['id']?.toString() ?? ''),
        ),
      ),
      data: (staff) {
        final dean = staff
            .where((member) => member.roles.contains(UserRole.dean))
            .firstOrNull;
        if (dean == null) {
          return HorusEmptyState(
            icon: LucideIcons.userRound,
            title: t.academic.no_data,
          );
        }
        final name = t.$meta.locale.languageCode == 'ar'
            ? dean.fullNameAr ?? dean.fullName
            : dean.fullName;
        final theme = Theme.of(context);
        return AppCard(
          variant: AppCardVariant.academic,
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: accent.withValues(alpha: 0.12),
                foregroundColor: accent,
                foregroundImage: dean.avatarUrl?.trim().isNotEmpty == true
                    ? NetworkImage(dean.avatarUrl!.trim())
                    : null,
                child: const Icon(LucideIcons.userRound),
              ),
              const SizedBox(width: AppSpacing.gridSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      t.colleges.details.dean_title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.award, color: accent),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStaffList(BuildContext context, WidgetRef ref, Color accent) {
    final staffProvider = legacyCollegeStaffProvider(
      collegeData['id']?.toString() ?? '',
    );
    final staffAsync = ref.watch(staffProvider);
    return staffAsync.when(
      loading: () => const HorusLoadingState(inline: true),
      error: (error, stackTrace) => HorusErrorState(
        message: t.academic.error,
        onRetry: () => ref.invalidate(staffProvider),
      ),
      data: (staff) {
        if (staff.isEmpty) {
          return HorusEmptyState(
            icon: LucideIcons.users,
            title: t.academic.no_data,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final member in staff)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _StaffCard(member: member, accent: accent),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDepartmentsButton(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> college,
    Color accent,
  ) {
    final theme = Theme.of(context);
    return AppCard(
      variant: AppCardVariant.academic,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(LucideIcons.layoutGrid, color: accent),
        title: Text(
          t.colleges.details.departments,
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Text(t.colleges.details.explore_majors),
        trailing: Icon(directionalChevron(context, forward: true), size: 16),
        onTap: () async {
          final result = await ref.read(
            legacyCollegeProvider(college['id']?.toString() ?? '').future,
          );
          if (!context.mounted || result == null) return;
          context.push(
            Uri(
              path: '/college-departments',
              queryParameters: {'collegeId': result.id},
            ).toString(),
            extra: {'college': result, 'color': accent},
          );
        },
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, Color accent) {
    final stats = collegeData['stats'] as Map<String, dynamic>? ?? {};
    if (stats.isEmpty) return const SizedBox.shrink();

    final statItems = [
      (key: 'students', value: stats['students'], icon: LucideIcons.users),
      (
        key: 'academic_staff',
        value: stats['academic_staff'],
        icon: LucideIcons.userCheck,
      ),
      (
        key: 'teaching_assistants',
        value: stats['teaching_assistants'],
        icon: LucideIcons.graduationCap,
      ),
      (
        key: 'published_articles',
        value: stats['published_articles'],
        icon: LucideIcons.fileText,
      ),
    ].where((item) => _meaningfulStat(item.value)).toList();
    if (statItems.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final enlarged = MediaQuery.textScalerOf(context).scale(16) > 24;
        final columns = enlarged || constraints.maxWidth < 600
            ? 1
            : constraints.maxWidth >= 1000
            ? 4
            : 2;
        final width = (constraints.maxWidth - 8 * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.itemSpacing,
          runSpacing: AppSpacing.itemSpacing,
          children: [
            for (final item in statItems)
              SizedBox(
                width: width,
                child: AppCard(
                  variant: AppCardVariant.academic,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.icon, color: accent),
                      const SizedBox(height: 12),
                      Text(
                        item.value.toString(),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        t['colleges.details.${item.key}'] as String,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StaffCard extends StatelessWidget {
  const _StaffCard({required this.member, required this.accent});

  final DirectoryProfileModel member;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final name = t.$meta.locale.languageCode == 'ar'
        ? member.fullNameAr ?? member.fullName
        : member.fullName;
    final theme = Theme.of(context);
    return AppCard(
      variant: AppCardVariant.academic,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: accent.withValues(alpha: 0.12),
            foregroundColor: accent,
            foregroundImage: member.avatarUrl?.trim().isNotEmpty == true
                ? NetworkImage(member.avatarUrl!.trim())
                : null,
            child: const Icon(LucideIcons.userRound),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  member.roles.map((role) => role.displayName()).join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
