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
    final controller = TextEditingController(text: post.content);
    showHorusBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => HorusBottomSheet(
        title: Text(t.extracted.edit_post),
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HorusTextField(
              controller: controller,
              label: t.extracted.edit_post,
              maxLines: 6,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () async {
                final newContent = controller.text.trim();
                try {
                  if (newContent.isNotEmpty && newContent != post.content) {
                    await ref
                        .read(postRepositoryProvider)
                        .updatePost(post.id, content: newContent);
                    ref.invalidate(feedProvider);
                  }
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                } catch (_) {
                  if (sheetContext.mounted) {
                    ScaffoldMessenger.of(
                      sheetContext,
                    ).showSnackBar(SnackBar(content: Text(t.academic.error)));
                  }
                }
              },
              child: Text(t.extracted.save_changes),
            ),
          ],
        ),
      ),
    ).whenComplete(controller.dispose);
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => HorusDialog(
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
      ),
    );
  }
}

// ─── Comment Sheet ────────────────────────────────────────────────────────────
