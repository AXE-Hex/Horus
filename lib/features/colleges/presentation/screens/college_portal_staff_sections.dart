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
    return staffAsync.when(
      loading: () => const HorusLoadingState(),
      error: (error, stackTrace) => HorusErrorState(
        message: t.academic.error,
        onRetry: () => ref.invalidate(legacyCollegeStaffProvider(college.id)),
      ),
      data: (staff) {
        final heads = staff
            .where(
              (member) =>
                  !member.roles.contains(UserRole.dean) &&
                  member.roles.contains(UserRole.departmentHead),
            )
            .toList();
        final remaining = staff
            .where(
              (member) =>
                  !member.roles.contains(UserRole.dean) &&
                  !member.roles.contains(UserRole.departmentHead),
            )
            .toList();
        final professors = remaining
            .where(
              (member) =>
                  member.roles.contains(UserRole.professor) ||
                  member.roles.contains(UserRole.lecturer),
            )
            .toList(growable: false);
        final professorIds = professors.map((member) => member.id).toSet();
        final assistants = remaining
            .where(
              (member) =>
                  !professorIds.contains(member.id) &&
                  member.roles.contains(UserRole.teachingAssistant),
            )
            .toList(growable: false);
        final assistantIds = assistants.map((member) => member.id).toSet();
        final otherStaff = remaining
            .where(
              (member) =>
                  !professorIds.contains(member.id) &&
                  !assistantIds.contains(member.id),
            )
            .toList(growable: false);
        final groups = [
          (
            key: 'professors',
            label: t.extracted.faculty_members,
            icon: LucideIcons.graduationCap,
            members: professors,
          ),
          (
            key: 'teaching-assistants',
            label: t.colleges.details.teaching_assistants,
            icon: LucideIcons.users,
            members: assistants,
          ),
          (
            key: 'other-staff',
            label: t.extracted.faculty_staff,
            icon: LucideIcons.users,
            members: otherStaff,
          ),
        ];
        final departments = heads.isEmpty
            ? null
            : ref.watch(legacyCollegeDepartmentsProvider(college.id));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (heads.isNotEmpty) ...[
              _sectionHeading(
                t.roles.names.department_head,
                LucideIcons.award,
                color,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final member in heads)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.sm,
                  ),
                  child: AppCard(
                    variant: AppCardVariant.academic,
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      key: ValueKey('college-department-head-${member.id}'),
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
                        [
                          t.roles.names.department_head,
                          for (final department
                              in departments?.asData?.value ?? const [])
                            if (department.headId == member.id &&
                                department.collegeId == member.collegeId)
                              isArabic ? department.nameAr : department.nameEn,
                        ].join(' · '),
                      ),
                    ),
                  ),
                ),
              if (departments?.isLoading == true)
                const HorusLoadingState(inline: true),
              if (departments?.hasError == true)
                HorusErrorState(
                  message: t.academic.error,
                  onRetry: () => ref.invalidate(
                    legacyCollegeDepartmentsProvider(college.id),
                  ),
                ),
              const SizedBox(height: AppSpacing.fieldSpacing),
            ],
            if (remaining.isEmpty && heads.isEmpty)
              HorusEmptyState(
                icon: LucideIcons.users,
                title: staff.isEmpty
                    ? t.extracted.no_staff_registered_yet
                    : t.academic.no_data,
              ),
            for (final group in groups)
              if (group.members.isNotEmpty) ...[
                KeyedSubtree(
                  key: ValueKey('college-staff-group-${group.key}'),
                  child: _sectionHeading(group.label, group.icon, color),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final member in group.members)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: AppSpacing.sm,
                    ),
                    child: AppCard(
                      variant: AppCardVariant.standard,
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        key: ValueKey(
                          'college-staff-${group.key}-${member.id}',
                        ),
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
                const SizedBox(height: AppSpacing.sectionSpacing),
              ],
          ],
        );
      },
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
