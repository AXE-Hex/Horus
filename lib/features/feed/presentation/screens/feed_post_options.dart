part of 'feed_screen.dart';

class _OptionsMenu extends ConsumerWidget {
  final PostModel post;
  final bool isDark;
  const _OptionsMenu({required this.post, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      icon: Icon(
        LucideIcons.moreHorizontal,
        size: 18,
        color: isDark
            ? AppColors.white.withValues(alpha: 0.38)
            : AppColors.neutral900.withValues(alpha: 0.38),
      ),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      color: isDark ? AppColors.neutral800 : AppColors.white,
      elevation: 8,
      onSelected: (value) {
        if (value == 'delete') _confirmDelete(context, ref);
        if (value == 'edit') _handleEdit(context, ref);
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(
                LucideIcons.pencil,
                size: 16,
                color: isDark
                    ? AppColors.white.withValues(alpha: 0.70)
                    : AppColors.neutral900.withValues(alpha: 0.87),
              ),
              const SizedBox(width: 10),
              Text(
                t.extracted.edit_post,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              const Icon(LucideIcons.trash2, size: 16, color: _kDanger),
              const SizedBox(width: 10),
              Text(
                t.extracted.delete,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontSize: 14, color: _kDanger),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleEdit(BuildContext context, WidgetRef ref) {
    final identity = ref.read(authControllerProvider);
    if (!_canModifyPost(ref, identity, post)) return;
    showHorusBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PostEditSheet(post: post, identity: identity),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    final identity = ref.read(authControllerProvider);
    if (!_canModifyPost(ref, identity, post)) return;
    showDialog(
      context: context,
      builder: (_) => _PostDeleteDialog(post: post, identity: identity),
    );
  }
}

bool _canModifyPost(WidgetRef ref, AuthState identity, PostModel post) =>
    identical(ref.read(authControllerProvider), identity) &&
    canAccessRouteForState('/feed', identity) &&
    identity.user?.id == post.authorId;

class _PostEditSheet extends ConsumerStatefulWidget {
  const _PostEditSheet({required this.post, required this.identity});
  final PostModel post;
  final AuthState identity;

  @override
  ConsumerState<_PostEditSheet> createState() => _PostEditSheetState();
}

class _PostEditSheetState extends ConsumerState<_PostEditSheet> {
  late final _controller = TextEditingController(text: widget.post.content);
  bool _isSaving = false;

  bool get _canSave =>
      mounted && _canModifyPost(ref, widget.identity, widget.post);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_canSave) return;
    final content = _controller.text.trim();
    if (content.isEmpty || content == widget.post.content) {
      Navigator.pop(context);
      return;
    }
    setState(() => _isSaving = true);
    try {
      await ref
          .read(postRepositoryProvider)
          .updatePost(widget.post.id, content: content);
      if (!mounted || !_canSave) return;
      ref.invalidate(feedProvider);
      Navigator.pop(context);
    } catch (_) {
      if (mounted && _canSave) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.academic.error)));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (_, next) {
      if (!identical(next, widget.identity)) {
        _controller.clear();
        if (ModalRoute.of(context)?.isCurrent == true) Navigator.pop(context);
      }
    });
    return HorusBottomSheet(
      title: Text(t.extracted.edit_post),
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HorusTextField(
            controller: _controller,
            label: t.extracted.edit_post,
            maxLines: 6,
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: Text(t.extracted.save_changes),
          ),
        ],
      ),
    );
  }
}

class _PostDeleteDialog extends ConsumerWidget {
  const _PostDeleteDialog({required this.post, required this.identity});
  final PostModel post;
  final AuthState identity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authControllerProvider, (_, next) {
      if (!identical(next, identity) &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
      }
    });
    return HorusDialog(
      semanticLabel: t.feed.deletePostTitle,
      title: Text(t.feed.deletePostTitle),
      content: Text(t.feed.deletePostConfirmation),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            t.common.cancel,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.neutral500),
          ),
        ),
        TextButton(
          onPressed: () {
            if (!context.mounted || !_canModifyPost(ref, identity, post)) {
              return;
            }
            ref.read(feedProvider.notifier).deletePost(post.id);
            Navigator.pop(context);
          },
          child: Text(
            t.extracted.delete,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: _kDanger,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
