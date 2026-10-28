part of 'feed_screen.dart';

class _CommentSheet extends ConsumerStatefulWidget {
  final PostModel post;
  const _CommentSheet({required this.post});

  @override
  ConsumerState<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends ConsumerState<_CommentSheet> {
  final _controller = TextEditingController();
  bool _isSending = false;
  int _sendGeneration = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final commentsAsync = ref.watch(commentsProvider(widget.post.id));
    ref.listen(authControllerProvider, (previous, next) {
      if (previous?.user?.id != next.user?.id) {
        _sendGeneration++;
        _controller.clear();
        setState(() => _isSending = false);
        if (ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      }
    });

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: isDark ? _kSurface : AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.neutral500.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.sm,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Text(
                  t.feed.commentsTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.white : _kBg,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _kPrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    '${widget.post.commentsCount}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _kPrimary,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    LucideIcons.x,
                    size: 20,
                    color: isDark
                        ? AppColors.white.withValues(alpha: 0.54)
                        : AppColors.neutral900.withValues(alpha: 0.54),
                  ),
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            color: isDark
                ? AppColors.white.withValues(alpha: 0.10)
                : _kBorderLight,
          ),

          // Comments List
          Expanded(
            child: commentsAsync.when(
              data: (comments) {
                if (comments.isEmpty) {
                  return HorusEmptyState(
                    icon: LucideIcons.messageSquare,
                    title: t.feed.noComments,
                    subtitle: t.feed.firstComment,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: comments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (_, i) =>
                      _CommentItem(comment: comments[i], isDark: isDark),
                );
              },
              loading: () => const HorusLoadingState(),
              error: (err, _) => HorusErrorState(
                message: t.academic.error,
                onRetry: () => ref.invalidate(commentsProvider(widget.post.id)),
              ),
            ),
          ),

          // Input
          Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              top: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: isDark ? _kSurface : AppColors.white,
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? AppColors.white.withValues(alpha: 0.10)
                      : _kBorderLight,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.white.withValues(alpha: 0.05)
                          : AppColors.neutral100,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendComment(),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: t.feed.addComment,
                        hintStyle: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(
                              color: isDark
                                  ? AppColors.white.withValues(alpha: 0.30)
                                  : AppColors.neutral900.withValues(
                                      alpha: 0.30,
                                    ),
                              fontSize: 14,
                            ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.white.withValues(alpha: 0.87)
                            : _kBg,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _isSending ? null : _sendComment,
                  tooltip: t.feed.submitComment,
                  constraints: const BoxConstraints(
                    minWidth: AppLayout.minimumTouchTarget,
                    minHeight: AppLayout.minimumTouchTarget,
                  ),
                  icon: _isSending
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _canContinueComment(AuthState identity, int generation) =>
      mounted &&
      generation == _sendGeneration &&
      identical(ref.read(authControllerProvider), identity) &&
      canAccessRouteForState('/feed', identity);

  void _sendComment() async {
    final content = _controller.text.trim();
    if (content.isEmpty || _isSending) return;
    final identity = ref.read(authControllerProvider);
    final generation = ++_sendGeneration;
    if (!_canContinueComment(identity, generation)) return;
    HapticFeedback.lightImpact();
    setState(() => _isSending = true);
    try {
      await ref
          .read(postRepositoryProvider)
          .addComment(widget.post.id, content);
      if (!_canContinueComment(identity, generation)) return;
      _controller.clear();
      ref.invalidate(commentsProvider(widget.post.id));
      ref.invalidate(feedProvider);
    } catch (_) {
      if (mounted && _canContinueComment(identity, generation)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.academic.error)));
      }
    } finally {
      if (mounted && generation == _sendGeneration) {
        setState(() => _isSending = false);
      }
    }
  }
}

// ─── Comment Item ─────────────────────────────────────────────────────────────
