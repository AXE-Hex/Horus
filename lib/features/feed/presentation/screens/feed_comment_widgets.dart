part of 'feed_screen.dart';

class _CommentItem extends StatelessWidget {
  final CommentModel comment;
  final bool isDark;
  const _CommentItem({required this.comment, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AvatarWidget(
          avatarUrl: comment.authorAvatarUrl,
          name: comment.authorName,
          radius: 16,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.white.withValues(alpha: 0.05)
                      : AppColors.neutral100,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(AppRadius.xl),
                    bottomLeft: Radius.circular(AppRadius.xl),
                    bottomRight: Radius.circular(AppRadius.xl),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.authorName ?? t.extracted.user,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: isDark ? AppColors.white : _kBg,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      comment.content,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        height: 1.4,
                        color: isDark
                            ? AppColors.white.withValues(alpha: 0.70)
                            : AppColors.neutral700,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.xs,
                  left: AppSpacing.xs,
                ),
                child: Text(
                  formatRelativeTime(
                    comment.createdAt,
                    languageCode: t.$meta.locale.languageCode,
                  ),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 10,
                    color: AppColors.neutral500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Avatar Widget ────────────────────────────────────────────────────────────
class _AvatarWidget extends StatelessWidget {
  final String? avatarUrl;
  final String? name;
  final double radius;
  final bool isOrg;
  final bool highlighted;

  const _AvatarWidget({
    required this.avatarUrl,
    required this.name,
    required this.radius,
    this.isOrg = false,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = name?.trim();
    final initials = displayName != null && displayName.isNotEmpty
        ? displayName
              .split(RegExp(r'\s+'))
              .where((word) => word.isNotEmpty)
              .take(2)
              .map((word) => word[0])
              .join()
        : '?';

    return CircleAvatar(
      radius: radius,
      backgroundColor: highlighted
          ? AppColors.gold500
          : isOrg
          ? _kPrimary.withValues(alpha: 0.15)
          : Theme.of(context).colorScheme.secondaryContainer,
      foregroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
      child: Text(
        isOrg ? '🏛' : initials,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: radius * 0.7,
          fontWeight: FontWeight.bold,
          color: highlighted
              ? AppColors.navy900
              : Theme.of(context).colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────
class _EmptyFeedState extends StatelessWidget {
  const _EmptyFeedState();

  @override
  Widget build(BuildContext context) {
    return HorusEmptyState(
      icon: LucideIcons.rss,
      title: t.feed.emptyTitle,
      subtitle: t.feed.emptyMessage,
    );
  }
}

// ─── Skeleton ─────────────────────────────────────────────────────────────────
class _PostSkeleton extends StatelessWidget {
  const _PostSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: AppSpacing.sm),
    child: HorusCardSkeleton(height: 188),
  );
}
