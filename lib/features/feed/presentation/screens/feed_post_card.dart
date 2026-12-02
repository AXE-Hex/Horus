part of 'feed_screen.dart';

class _PostCard extends ConsumerStatefulWidget {
  final PostModel post;
  const _PostCard({super.key, required this.post});

  @override
  ConsumerState<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<_PostCard>
    with SingleTickerProviderStateMixin {
  bool _isLiking = false;
  late AnimationController _likeAnim;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _likeAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _expanded =
        PageStorage.maybeOf(
          context,
        )?.readState(context, identifier: 'feed-expanded-${widget.post.id}') ==
        true;
  }

  void _toggleExpanded() {
    setState(() => _expanded = !_expanded);
    PageStorage.maybeOf(context)?.writeState(
      context,
      _expanded,
      identifier: 'feed-expanded-${widget.post.id}',
    );
  }

  @override
  void dispose() {
    _likeAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final authState = ref.watch(authControllerProvider);
    final isAuthor = authState.user?.id == widget.post.authorId;
    final isCollegePost = widget.post.collegeId != null;

    final senderName = isCollegePost
        ? (isArabic ? widget.post.collegeNameAr : widget.post.collegeNameEn) ??
              t.feed.collegeFallback
        : widget.post.authorName ?? t.feed.userFallback;

    final subLabel = widget.post.departmentId != null
        ? (isArabic
              ? widget.post.departmentNameAr
              : widget.post.departmentNameEn)
        : null;

    final content = widget.post.content;
    final isLong = content.length > 280;
    final displayContent = (!_expanded && isLong)
        ? '${content.substring(0, 280)}…'
        : content;

    final extractedLink = widget.post.linkUrl ?? extractPostLink(content);

    return HorusCard(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Author Header ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              14,
              AppSpacing.md,
              AppSpacing.itemSpacing,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AvatarWidget(
                  avatarUrl: widget.post.authorAvatarUrl,
                  name: senderName,
                  radius: 18,
                  isOrg: isCollegePost,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              senderName,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: isDark
                                        ? AppColors.white
                                        : AppColors.darkBackground,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          if (isCollegePost ||
                              widget.post.authorRole == UserRole.professor ||
                              widget.post.authorRole == UserRole.rector)
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: _kPrimary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: AppColors.white,
                                size: 10,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      LayoutBuilder(
                        builder: (context, constraints) => Wrap(
                          spacing: 6,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (subLabel != null)
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth,
                                ),
                                child: _RoleChip(
                                  label: subLabel,
                                  color: _kPrimary,
                                  isDark: isDark,
                                ),
                              )
                            else if (widget.post.authorRole != null)
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth,
                                ),
                                child: _RoleChip(
                                  label: _roleLabel(widget.post.authorRole!),
                                  color: _roleColor(widget.post.authorRole!),
                                  isDark: isDark,
                                ),
                              ),
                            Text(
                              formatRelativeTime(
                                widget.post.createdAt,
                                languageCode: t.$meta.locale.languageCode,
                              ),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: isDark
                                        ? AppColors.white.withValues(
                                            alpha: 0.68,
                                          )
                                        : AppColors.neutral900.withValues(
                                            alpha: 0.68,
                                          ),
                                    fontSize: 11,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (isAuthor)
                  _OptionsMenu(post: widget.post, isDark: isDark)
                else
                  IconButton(
                    onPressed: null,
                    tooltip: t.feed.nonAuthorOptionsUnavailable,
                    constraints: const BoxConstraints(
                      minWidth: AppLayout.minimumTouchTarget,
                      minHeight: AppLayout.minimumTouchTarget,
                    ),
                    icon: Icon(
                      LucideIcons.moreHorizontal,
                      size: 18,
                      color: isDark
                          ? AppColors.white.withValues(alpha: 0.68)
                          : AppColors.neutral900.withValues(alpha: 0.68),
                    ),
                  ),
              ],
            ),
          ),

          if (widget.post.type == PostType.announcement)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Semantics(
                header: true,
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.megaphone,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        t.feed.officialAnnouncement,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Content ──────────────────────────────────────────────────────
          if (content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayContent,
                    textDirection: contentDirection(
                      content,
                      Directionality.of(context),
                    ),
                    textAlign: Directionality.of(context) == TextDirection.rtl
                        ? TextAlign.right
                        : TextAlign.left,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      height: 1.45,
                      color: isDark
                          ? AppColors.white.withValues(alpha: 0.87)
                          : AppColors.neutral800,
                    ),
                  ),
                  if (isLong) ...[
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: _toggleExpanded,
                      child: Text(
                        _expanded ? t.feed.showLess : t.feed.showMore,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

          // ── Link Preview ─────────────────────────────────────────────────
          // ── Media ────────────────────────────────────────────────────────
          if (widget.post.mediaUrls.isNotEmpty)
            const SizedBox(height: AppSpacing.xs),
          if (widget.post.mediaUrls.isNotEmpty)
            LayoutBuilder(
              builder: (context, constraints) => MediaGrid(
                mediaUrls: widget.post.mediaUrls,
                mosaic: true,
                aspectRatio: widget.post.mediaUrls.any(isVideoMediaUrl)
                    ? 16 / 9
                    : widget.post.mediaUrls.length > 1
                    ? (constraints.maxWidth / 480).clamp(1.6, 3.2)
                    : constraints.maxWidth >= 600
                    ? 5
                    : 2,
                imageFit: BoxFit.cover,
              ),
            ),

          if (extractedLink != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: LinkPreviewWidget(url: extractedLink),
            ),

          // ── Stats Bar ────────────────────────────────────────────────────
          if (widget.post.likesCount > 0 || widget.post.commentsCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  if (widget.post.likesCount > 0)
                    Row(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: _kDanger,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.favorite,
                            color: AppColors.white,
                            size: 10,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.post.likesCount}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontSize: 12,
                                color: isDark
                                    ? AppColors.white.withValues(alpha: 0.68)
                                    : AppColors.neutral900.withValues(
                                        alpha: 0.68,
                                      ),
                              ),
                        ),
                      ],
                    ),
                  if (widget.post.commentsCount > 0) ...[
                    if (widget.post.likesCount > 0)
                      const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        t.feed.commentCount(count: widget.post.commentsCount),
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.white.withValues(alpha: 0.68)
                              : AppColors.neutral900.withValues(alpha: 0.68),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

          // ── Divider ──────────────────────────────────────────────────────
          Divider(
            height: 1,
            color: isDark
                ? AppColors.white.withValues(alpha: 0.06)
                : _kBorderLight,
          ),

          // ── Action Buttons ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 2,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: widget.post.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    label: t.feed.like,
                    color: widget.post.isLiked ? _kDanger : null,
                    isDark: isDark,
                    onTap: _handleLike,
                    isLoading: _isLiking,
                  ),
                ),
                Expanded(
                  child: _ActionButton(
                    icon: LucideIcons.messageSquare,
                    label: t.feed.comment,
                    isDark: isDark,
                    onTap: _showComments,
                  ),
                ),
                Expanded(
                  child: _ActionButton(
                    icon: LucideIcons.share2,
                    label: t.feed.share,
                    tooltip: t.feed.shareUnavailable,
                    isDark: isDark,
                    onTap: null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleLike() async {
    if (_isLiking) return;
    HapticFeedback.lightImpact();
    setState(() => _isLiking = true);
    await ref.read(feedProvider.notifier).toggleLike(widget.post.id);
    if (mounted) setState(() => _isLiking = false);
  }

  void _showComments() {
    showHorusBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CommentSheet(post: widget.post),
    );
  }

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.rector:
        return t.feed.roleRector;
      case UserRole.dean:
        return t.feed.roleDean;
      case UserRole.professor:
        return t.feed.roleProfessor;
      case UserRole.teachingAssistant:
        return t.feed.roleTa;
      default:
        return t.feed.roleStudent;
    }
  }

  Color _roleColor(UserRole role) {
    switch (role) {
      case UserRole.rector:
        return _kGold;
      case UserRole.dean:
        return AppColors.warning;
      case UserRole.professor:
        return _kPrimary;
      case UserRole.teachingAssistant:
        return AppColors.success;
      default:
        return AppColors.neutral500;
    }
  }
}

// ─── Action Button ────────────────────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final bool isDark;
  final VoidCallback? onTap;
  final bool isLoading;
  final String? tooltip;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
    this.color,
    this.isLoading = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final c =
        color ??
        (isDark
            ? AppColors.white.withValues(alpha: 0.80)
            : AppColors.neutral900.withValues(alpha: 0.80));
    return Tooltip(
      message: tooltip ?? label,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppLayout.minimumTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stacked =
                      constraints.maxWidth < 120 &&
                      MediaQuery.textScalerOf(context).scale(13) > 19.5;
                  final symbol = isLoading
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            color: c,
                          ),
                        )
                      : Icon(icon, size: 18, color: c);
                  final caption = Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: stacked ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c,
                    ),
                  );
                  if (stacked) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [symbol, const SizedBox(height: 4), caption],
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      symbol,
                      const SizedBox(width: 6),
                      Flexible(child: caption),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Role Chip ────────────────────────────────────────────────────────────────
class _RoleChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isDark;
  const _RoleChip({
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = isDark ? Theme.of(context).colorScheme.primary : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ─── Options Menu ─────────────────────────────────────────────────────────────
