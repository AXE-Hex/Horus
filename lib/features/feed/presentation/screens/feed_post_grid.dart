part of 'feed_screen.dart';

/// Keep chronological reading order while using wider screens for more cards.
class _FeedPostGrid extends StatelessWidget {
  const _FeedPostGrid({required this.posts});
  final List<PostModel> posts;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final capacity = scale > 1.5
          ? 1
          : AppLayout.columnsFor(
              constraints.crossAxisExtent,
              minimumWidth: 620 * scale.clamp(1, 1.5),
              gap: AppSpacing.lg,
              maximumColumns: 4,
            );
      final columns = capacity.clamp(1, posts.length);
      return SliverList.builder(
        itemCount: (posts.length / columns).ceil(),
        itemBuilder: (context, row) {
          if (columns == 1) {
            final post = posts[row];
            return _FeedContentWidth(
              child: _PostCard(key: ValueKey(post.id), post: post),
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < columns; column++)
                Expanded(
                  child: row * columns + column < posts.length
                      ? _PostCard(
                          key: ValueKey(posts[row * columns + column].id),
                          post: posts[row * columns + column],
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          );
        },
      );
    },
  );
}
