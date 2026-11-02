import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/feed/data/repositories/post_repository.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../support/feed_test_backend.dart';

class _PagedPostRepository extends PostRepository {
  _PagedPostRepository(this.pages)
    : super(SupabaseClient('http://127.0.0.1', 'test-key'));

  final Map<int, List<PostModel>> pages;
  final List<(int, int)> requests = [];
  final Set<int> failingOffsets = {};

  @override
  Future<List<PostModel>> getFeed({int limit = 20, int offset = 0}) async {
    requests.add((limit, offset));
    if (failingOffsets.remove(offset)) {
      throw Exception('private backend detail');
    }
    return pages[offset] ?? const [];
  }
}

PostModel _post(String id, {String? authorId}) => PostModel(
  id: id,
  authorId: authorId ?? 'author-$id',
  content: 'Post $id',
  mediaUrls: const [],
  type: PostType.text,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  likesCount: 0,
  commentsCount: 0,
);

Future<ProviderContainer> _containerFor(_PagedPostRepository repository) async {
  final client = FeedTestBackend().createClient();
  addTearDown(client.dispose);
  addTearDown(repository.supabase.dispose);
  return feedTestContainer(client, repository: repository);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'feed loads bounded pages and deduplicates posts across pages',
    () async {
      final firstPage = List.generate(
        feedPageSize,
        (index) => _post('post-$index'),
      );
      final repository = _PagedPostRepository({
        0: firstPage,
        feedPageSize: [_post('post-0'), _post('post-next')],
      });
      final container = await _containerFor(repository);
      addTearDown(container.dispose);

      await container.read(feedProvider.future);
      await container.read(feedProvider.notifier).loadMore();

      final posts = container.read(feedProvider).requireValue;
      expect(posts, hasLength(feedPageSize + 1));
      expect(posts.last.id, 'post-next');
      expect(repository.requests, [
        (feedPageSize, 0),
        (feedPageSize, feedPageSize),
      ]);
      expect(container.read(feedProvider.notifier).hasMore, isFalse);
    },
  );

  test('load-more failure keeps visible posts and can retry', () async {
    final firstPage = List.generate(
      feedPageSize,
      (index) => _post('post-$index'),
    );
    final repository = _PagedPostRepository({
      0: firstPage,
      feedPageSize: [_post('post-next')],
    })..failingOffsets.add(feedPageSize);
    final container = await _containerFor(repository);
    addTearDown(container.dispose);

    await container.read(feedProvider.future);
    final notifier = container.read(feedProvider.notifier);
    await notifier.loadMore();

    expect(container.read(feedProvider).requireValue, hasLength(feedPageSize));
    expect(notifier.loadMoreError, isNotNull);

    await notifier.loadMore();
    expect(
      container.read(feedProvider).requireValue,
      hasLength(feedPageSize + 1),
    );
    expect(notifier.loadMoreError, isNull);
  });

  test('refresh resets pagination to the first bounded page', () async {
    final repository = _PagedPostRepository({
      0: List.generate(feedPageSize, (index) => _post('post-$index')),
      feedPageSize: [_post('post-next')],
    });
    final container = await _containerFor(repository);
    addTearDown(container.dispose);

    await container.read(feedProvider.future);
    final notifier = container.read(feedProvider.notifier);
    await notifier.loadMore();
    await notifier.refresh();

    expect(repository.requests, [
      (feedPageSize, 0),
      (feedPageSize, feedPageSize),
      (feedPageSize, 0),
    ]);
    expect(container.read(feedProvider).requireValue, hasLength(feedPageSize));
    expect(notifier.hasMore, isTrue);
  });

  test('a newly created post advances the next page offset', () async {
    final repository = _PagedPostRepository({
      0: List.generate(feedPageSize, (index) => _post('post-$index')),
      feedPageSize + 1: [_post('next-post')],
    });
    final container = await _containerFor(repository);
    addTearDown(container.dispose);

    await container.read(feedProvider.future);
    final notifier = container.read(feedProvider.notifier);
    await notifier.addPost(_post('created-post', authorId: firstFeedUser));
    await notifier.loadMore();

    expect(repository.requests.last, (feedPageSize, feedPageSize + 1));
    expect(container.read(feedProvider).requireValue.first.id, 'created-post');
  });
}
