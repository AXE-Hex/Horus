part of 'create_post_screen.dart';

class _AnnouncementBanner extends StatelessWidget {
  const _AnnouncementBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.itemSpacing,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.gold500.withValues(alpha: 0.15),
            AppColors.warning.withValues(alpha: 0.05),
          ],
        ),
        border: const Border(
          bottom: BorderSide(color: AppColors.gold500, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.megaphone, color: AppColors.gold500, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              t.feed.postingAsAnnouncement,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.gold500,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.1, end: 0);
  }
}

// ─── Author Header ────────────────────────────────────────────────────────────
class _AuthorHeader extends StatelessWidget {
  final AuthState authState;
  final bool canPostAsCollege;
  final bool postAsCollege;
  final bool isDark;
  final VoidCallback onToggleCollege;

  const _AuthorHeader({
    required this.authState,
    required this.canPostAsCollege,
    required this.postAsCollege,
    required this.isDark,
    required this.onToggleCollege,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundImage: authState.profile?.avatarUrl != null
              ? NetworkImage(authState.profile!.avatarUrl!)
              : null,
          backgroundColor: (isDark ? AppColors.gold500 : _kPrimary).withValues(
            alpha: 0.12,
          ),
          child: authState.profile?.avatarUrl == null
              ? Icon(
                  LucideIcons.user,
                  color: isDark ? AppColors.gold500 : _kPrimary,
                  size: 22,
                )
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                authState.profile?.fullName ?? t.feed.userFallback,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: isDark ? AppColors.white : _kBg,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                children: [
                  _BadgeChip(
                    icon: LucideIcons.globe,
                    label: t.feed.publicAudience,
                    isDark: isDark,
                    color: isDark ? AppColors.gold500 : _kPrimary,
                  ),
                  if (canPostAsCollege)
                    FilterChip(
                      avatar: const Icon(LucideIcons.building, size: 16),
                      label: Text(t.feed.asCollege),
                      selected: postAsCollege,
                      onSelected: (_) => onToggleCollege(),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final Color color;

  const _BadgeChip({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.white.withValues(alpha: 0.10)
            : AppColors.neutral900.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Mentions Row ─────────────────────────────────────────────────────────────
