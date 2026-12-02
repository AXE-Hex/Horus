part of 'professor_profile_screen.dart';

extension _ProfessorProfileGroupsFiles on ProfessorProfileScreen {
  Widget _buildGroups(BuildContext context) {
    if (profile.groups.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return _ProfessorSection(
      title: t.professor.stats.groups,
      children: [
        for (final group in profile.groups)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(group.name, style: theme.textTheme.titleMedium),
                if (group.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(group.description, style: theme.textTheme.bodyMedium),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: AppSpacing.gridSpacing,
                  runSpacing: AppSpacing.itemSpacing,
                  children: [
                    Text(
                      t.ui.formats.student_count(
                        value: group.studentCount.toString(),
                      ),
                    ),
                    if (group.isJoined)
                      Text(
                        t.academic.joined,
                        style: TextStyle(color: theme.colorScheme.primary),
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSharedFiles(BuildContext context) {
    if (profile.sharedFiles.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return _ProfessorSection(
      title: t.professor.profile.shared_resources,
      children: [
        for (final file in profile.sharedFiles)
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  file.fileType == SharedFileType.pdf
                      ? LucideIcons.fileText
                      : LucideIcons.file,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(file.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        '${file.fileType.name.toUpperCase()} · ${formatCourseFileSize(file.fileSizeBytes) ?? '—'}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (file.courseId case final courseId?)
                  CourseFileActions(
                    courseId: courseId,
                    fileId: file.id,
                    fileType: file.fileType,
                    title: file.title,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildOfficeHours(BuildContext context) {
    if (profile.officeHours.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return _ProfessorSection(
      title: t.professor.profile.office_hours,
      children: [
        for (final hours in profile.officeHours)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(hours.dayOfWeek, style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  hours.timeRange,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(hours.location, style: theme.textTheme.bodyMedium),
                if (hours.isWalkIn) ...[
                  const SizedBox(height: 8),
                  Text(t.professor.walk_in, style: theme.textTheme.labelLarge),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
