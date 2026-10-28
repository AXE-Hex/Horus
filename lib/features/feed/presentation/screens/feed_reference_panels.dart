part of 'feed_screen.dart';

/// Only authorized, already-loaded records are summarized here. Reference
/// sample events, trending counts and group memberships are not fabricated.
// Retained for potential reuse in other feed layouts.
// ignore: unused_element
class _FeedReferencePanels extends StatelessWidget {
  const _FeedReferencePanels({required this.posts});
  final List<PostModel> posts;

  @override
  Widget build(BuildContext context) {
    final announcements = posts
        .where((post) => post.type == PostType.announcement)
        .take(3);
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(0, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (announcements.isNotEmpty)
            HorusCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.extracted.announcements,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  for (final post in announcements)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            LucideIcons.megaphone,
                            size: 18,
                            color: AppColors.gold500,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              post.content,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
