part of 'create_post_screen.dart';

class _Toolbar extends StatelessWidget {
  final bool isDark;
  final bool enabled;
  final bool linkActive;
  final bool announcementActive;
  final int selectedCount;
  final bool canPostAnnouncement;
  final VoidCallback onPickImage;
  final VoidCallback onPickVideo;
  final VoidCallback onToggleLink;
  final VoidCallback onToggleAnnouncement;

  const _Toolbar({
    required this.isDark,
    required this.enabled,
    required this.linkActive,
    required this.announcementActive,
    required this.selectedCount,
    required this.canPostAnnouncement,
    required this.onPickImage,
    required this.onPickVideo,
    required this.onToggleLink,
    required this.onToggleAnnouncement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isDark ? _kSurface : AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: isDark
              ? AppColors.white.withValues(alpha: 0.18)
              : _kBorderLight,
        ),
      ),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            t.feed.addToPost,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 12,
              color: isDark
                  ? AppColors.white.withValues(alpha: 0.70)
                  : AppColors.neutral900.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(width: 4),
          _ToolBtn(
            icon: LucideIcons.image,
            label: t.feed.addImage,
            color: isDark ? AppColors.gold500 : AppColors.navy600,
            onTap: enabled ? onPickImage : null,
            badge: selectedCount > 0 ? '$selectedCount' : null,
          ),
          _ToolBtn(
            icon: LucideIcons.video,
            label: t.feed.addVideo,
            color: isDark ? AppColors.gold500 : AppColors.navy600,
            onTap: enabled ? onPickVideo : null,
          ),
          _ToolBtn(
            icon: LucideIcons.link,
            label: t.feed.manualLinkHint,
            color: isDark ? AppColors.gold500 : AppColors.navy600,
            onTap: enabled ? onToggleLink : null,
            isActive: linkActive,
          ),
          if (canPostAnnouncement)
            _ToolBtn(
              icon: LucideIcons.megaphone,
              label: t.feed.officialAnnouncement,
              color: AppColors.gold500,
              onTap: enabled ? onToggleAnnouncement : null,
              isActive: announcementActive,
            ),
        ],
      ),
    );
  }
}

class _ToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final String? badge;
  final bool isActive;

  const _ToolBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badge,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: label,
            onPressed: onTap,
            icon: Icon(
              icon,
              size: 22,
              color: onTap == null
                  ? Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.38)
                  : color,
            ),
            style: isActive
                ? IconButton.styleFrom(
                    backgroundColor: color.withValues(alpha: 0.12),
                  )
                : null,
          ),
          if (badge != null)
            PositionedDirectional(
              top: 4,
              end: 4,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
