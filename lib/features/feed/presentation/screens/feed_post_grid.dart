part of 'feed_screen.dart';

/// The reference uses one chronological reading stream at every viewport.
class _FeedPostGrid extends StatelessWidget {
  const _FeedPostGrid({required this.posts});
  final List<PostModel> posts;

  @override
  Widget build(BuildContext context) => SliverList.builder(
    itemCount: posts.length,
    itemBuilder: (context, index) => _FeedContentWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: _PostCard(key: ValueKey(posts[index].id), post: posts[index]),
      ),
    ),
  );
}
