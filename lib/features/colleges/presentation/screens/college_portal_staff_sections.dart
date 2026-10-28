part of 'college_portal_screen.dart';

extension _CollegePortalStaffSections on _CollegePortalScreenState {
  Widget _buildDeanSection(
    StaticCollegeData college,
    Color color,
    bool isArabic,
  ) {
    final staffAsync = ref.watch(legacyCollegeStaffProvider(college.id));
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          t.extracted.faculty_management,
          LucideIcons.award,
          color,
        ),
        const SizedBox(height: 12),
        staffAsync.when(
          loading: () => const AppCard(child: HorusLoadingState(inline: true)),
          error: (error, stackTrace) => HorusErrorState(
            message: t.academic.error,
            onRetry: () =>
                ref.invalidate(legacyCollegeStaffProvider(college.id)),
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
            final name = isArabic
                ? dean.fullNameAr ?? dean.fullName
                : dean.fullName;
            return AppCard(
              variant: AppCardVariant.academic,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    foregroundImage: dean.avatarUrl == null
                        ? null
                        : NetworkImage(dean.avatarUrl!),
                    child: Icon(LucideIcons.userRound, color: color),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: theme.textTheme.titleMedium),
                        Text(
                          t.colleges.details.dean_title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStaffSection(
    StaticCollegeData college,
    Color color,
    bool isArabic,
  ) {
    final staffAsync = ref.watch(legacyCollegeStaffProvider(college.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(t.extracted.faculty_staff, LucideIcons.users, color),
        const SizedBox(height: 12),
        staffAsync.when(
          loading: () => const HorusLoadingState(),
          error: (error, stackTrace) => HorusErrorState(
            message: t.academic.error,
            onRetry: () =>
                ref.invalidate(legacyCollegeStaffProvider(college.id)),
          ),
          data: (staff) {
            final dean = staff
                .where((member) => member.roles.contains(UserRole.dean))
                .firstOrNull;
            final remaining = staff
                .where((member) => member.id != dean?.id)
                .toList();
            if (remaining.isEmpty) {
              return HorusEmptyState(
                icon: LucideIcons.users,
                title: staff.isEmpty
                    ? t.extracted.no_staff_registered_yet
                    : t.academic.no_data,
              );
            }
            return Column(
              children: [
                for (final member in remaining)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 8),
                    child: AppCard(
                      variant: AppCardVariant.standard,
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        minTileHeight: 68,
                        leading: CircleAvatar(
                          foregroundImage: member.avatarUrl == null
                              ? null
                              : NetworkImage(member.avatarUrl!),
                          child: const Icon(LucideIcons.userRound),
                        ),
                        title: Text(
                          isArabic
                              ? member.fullNameAr ?? member.fullName
                              : member.fullName,
                        ),
                        subtitle: Text(
                          member.roles
                              .map((role) => role.displayName())
                              .join(' · '),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _sectionHeading(String label, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.titleLarge),
        ),
      ],
    );
  }
}
