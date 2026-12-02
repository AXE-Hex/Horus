part of 'professor_profile_screen.dart';

extension _ProfessorProfileAnnouncements on ProfessorProfileScreen {
  Widget _buildAnnouncements(BuildContext context) {
    if (profile.announcements.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return _ProfessorSection(
      title: t.extracted.announcements,
      children: [
        for (final announcement in profile.announcements)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.gridSpacing,
                  runSpacing: AppSpacing.itemSpacing,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (announcement.isUrgent)
                      Icon(
                        LucideIcons.megaphone,
                        color: theme.colorScheme.primary,
                        semanticLabel: t.professor.urgent,
                      ),
                    Text(
                      announcement.title,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      DateFormat.yMMMd(
                        t.$meta.locale.languageCode,
                      ).add_jm().format(announcement.date),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(announcement.content, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTAs(BuildContext context) {
    if (profile.teachingAssistants.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return _ProfessorSection(
      title: t.professor.profile.teaching_assistants,
      children: [
        for (final assistant in profile.teachingAssistants)
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.user, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(assistant.name, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(assistant.role, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
