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
    final isAnnouncement = widget.post.type == PostType.announcement;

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

    String? extractedLink = widget.post.linkUrl;
    if (extractedLink == null) {
      final urlRegExp = RegExp(
        r'(https?:\/\/(?:www\.|(?!www))[a-zA-Z0-9][a-zA-Z0-9-]+[a-zA-Z0-9]\.[^\s]{2,}|www\.[a-zA-Z0-9][a-zA-Z0-9-]+[a-zA-Z0-9]\.[^\s]{2,})',
      );
      final match = urlRegExp.firstMatch(content);
      if (match != null) {
        extractedLink = content.substring(match.start, match.end);
        if (!extractedLink.startsWith('http')) {
          extractedLink = 'https://$extractedLink';
        }
      }
    }

    return HorusCard(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Announcement Banner ──────────────────────────────────────────
          if (isAnnouncement)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _kGold.withValues(alpha: 0.15),
                    _kGold.withValues(alpha: 0.05),
                  ],
                ),
                border: Border(
                  bottom: BorderSide(color: _kGold.withValues(alpha: 0.25)),
                ),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.megaphone, color: _kGold, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    t.feed.officialAnnouncement,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: _kGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),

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
                  radius: 22,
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
                                    fontSize: 15,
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
                      Row(
                        children: [
                          if (subLabel != null) ...[
                            _RoleChip(
                              label: subLabel,
                              color: _kPrimary,
                              isDark: isDark,
                            ),
                            const SizedBox(width: 6),
                          ] else if (widget.post.authorRole != null) ...[
                            _RoleChip(
                              label: _roleLabel(widget.post.authorRole!),
                              color: _roleColor(widget.post.authorRole!),
                              isDark: isDark,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            timeago.format(widget.post.createdAt),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: isDark
                                      ? AppColors.white.withValues(alpha: 0.38)
                                      : AppColors.neutral900.withValues(
                                          alpha: 0.38,
                                        ),
                                  fontSize: 11,
                                ),
                          ),
                        ],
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
                          ? AppColors.white.withValues(alpha: 0.38)
                          : AppColors.neutral900.withValues(alpha: 0.38),
                    ),
                  ),
              ],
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
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      height: 1.55,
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
                          color: _kPrimary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

          // ── Link Preview ─────────────────────────────────────────────────
          if (extractedLink != null && widget.post.mediaUrls.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: LinkPreviewWidget(url: extractedLink),
            ),

          // ── Media ────────────────────────────────────────────────────────
          if (widget.post.mediaUrls.isNotEmpty)
            ClipRRect(
              child: MediaGrid(
                mediaUrls: widget.post.mediaUrls,
                borderRadius: 0,
              ),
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
                                    ? AppColors.white.withValues(alpha: 0.38)
                                    : AppColors.neutral900.withValues(
                                        alpha: 0.38,
                                      ),
                              ),
                        ),
                      ],
                    ),
                  const Spacer(),
                  if (widget.post.commentsCount > 0)
                    Text(
                      '${widget.post.commentsCount} ${t.feed.comments}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.white.withValues(alpha: 0.38)
                            : AppColors.neutral900.withValues(alpha: 0.38),
                      ),
                    ),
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
            ? AppColors.white.withValues(alpha: 0.54)
            : AppColors.neutral900.withValues(alpha: 0.45));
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: c,
                      ),
                    )
                  else
                    Icon(icon, size: 18, color: c),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c,
                    ),
                  ),
                ],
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ─── Options Menu ─────────────────────────────────────────────────────────────
