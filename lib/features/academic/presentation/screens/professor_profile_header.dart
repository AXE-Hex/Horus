part of 'professor_profile_screen.dart';

extension _ProfessorProfileHeader on ProfessorProfileScreen {
  Widget _buildHeader(BuildContext context, bool canMessage) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundImage: profile.avatarUrl?.trim().isNotEmpty == true
                    ? NetworkImage(profile.avatarUrl!.trim())
                    : null,
                onForegroundImageError:
                    profile.avatarUrl?.trim().isNotEmpty == true
                    ? (_, _) {}
                    : null,
                child: Icon(
                  LucideIcons.user,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.gridSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 6),
                    Text(
                      [
                        profile.roles.isEmpty
                            ? profile.role
                            : profile.roles
                                  .map((role) => role.displayName())
                                  .join(' · '),
                        profile.department,
                      ].where((value) => value.trim().isNotEmpty).join(' · '),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          Wrap(
            spacing: 20,
            runSpacing: AppSpacing.gridSpacing,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (profile.totalRatings > 0)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${t.professor.stats.rating}: '),
                      TextSpan(
                        text: '${profile.generalRating}',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              if (profile.officeSymbol.trim().isNotEmpty)
                Text(profile.officeSymbol, style: theme.textTheme.bodyMedium),
              if (canMessage) CollegeDirectMessageButton(peerId: profile.id),
              if (canMessage)
                FilledButton.icon(
                  key: const ValueKey('professor-team-message'),
                  onPressed: () =>
                      context.push('/professor-chat', extra: profile),
                  icon: const Icon(LucideIcons.messageSquare, size: 18),
                  label: Text(t.messaging.team_conversation),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
