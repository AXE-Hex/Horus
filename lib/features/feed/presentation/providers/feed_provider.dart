import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/data/repositories/post_repository.dart';

final feedProvider = AsyncNotifierProvider<FeedNotifier, List<PostModel>>(
  FeedNotifier.new,
);

const feedPageSize = 20;

class FeedNotifier extends AsyncNotifier<List<PostModel>> {
  PostRepository get _repo => ref.read(postRepositoryProvider);
  int _nextOffset = 0;
  bool _hasMore = true;
  bool _loadingMore = false;
  Object? _loadMoreError;

  bool get isLoadingMore => _loadingMore;
  bool get hasMore => _hasMore;
  Object? get loadMoreError => _loadMoreError;

  @override
  Future<List<PostModel>> build() async {
    _nextOffset = 0;
    _hasMore = true;
    _loadingMore = false;
    _loadMoreError = null;
    final posts = await _repo.getFeed(limit: feedPageSize, offset: 0);
    _nextOffset = posts.length;
    _hasMore = posts.length == feedPageSize;
    return posts;
  }

  Future<void> refresh() async {
    _nextOffset = 0;
    _hasMore = true;
    _loadMoreError = null;
    state = const AsyncValue.loading();
    final refreshed = await AsyncValue.guard(
      () => _repo.getFeed(limit: feedPageSize, offset: 0),
    );
    state = refreshed;
    refreshed.whenData((posts) {
      _nextOffset = posts.length;
      _hasMore = posts.length == feedPageSize;
    });
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (_loadingMore || !_hasMore || current == null) return;

    _loadingMore = true;
    _loadMoreError = null;
    state = AsyncValue.data(current);
    try {
      final nextPage = await _repo.getFeed(
        limit: feedPageSize,
        offset: _nextOffset,
      );
      final existingIds = current.map((post) => post.id).toSet();
      final additions = nextPage.where(
        (post) => !existingIds.contains(post.id),
      );
      state = AsyncValue.data([...current, ...additions]);
      _nextOffset += nextPage.length;
      _hasMore = nextPage.length == feedPageSize;
    } catch (error) {
      _loadMoreError = error;
      state = AsyncValue.data(current);
    } finally {
      _loadingMore = false;
      // Trigger a rebuild so the inline progress/error state is refreshed.
      if (state.value != null) {
        state = AsyncValue.data(state.value!);
      }
    }
  }

  Future<void> addPost(PostModel post) async {
    final current = state.value ?? [];
    if (!current.any((existing) => existing.id == post.id)) {
      // The new row is now at the start of the backend's ordered feed. Move
      // the offset past it so the next page does not repeat an existing row.
      _nextOffset++;
    }
    state = AsyncValue.data([post, ...current]);
  }

  Future<void> toggleLike(String postId) async {
    final currentPosts = state.value ?? [];
    final postIndex = currentPosts.indexWhere((p) => p.id == postId);
    if (postIndex == -1) return;

    final post = currentPosts[postIndex];
    final wasLiked = post.isLiked;

    final updatedPost = PostModel(
      id: post.id,
      authorId: post.authorId,
      collegeId: post.collegeId,
      departmentId: post.departmentId,
      content: post.content,
      mediaUrls: post.mediaUrls,
      linkUrl: post.linkUrl,
      type: post.type,
      createdAt: post.createdAt,
      updatedAt: post.updatedAt,
      likesCount: wasLiked ? post.likesCount - 1 : post.likesCount + 1,
      commentsCount: post.commentsCount,
      isLiked: !wasLiked,
      authorName: post.authorName,
      authorAvatarUrl: post.authorAvatarUrl,
      authorRole: post.authorRole,
      collegeNameEn: post.collegeNameEn,
      collegeNameAr: post.collegeNameAr,
      departmentNameEn: post.departmentNameEn,
      departmentNameAr: post.departmentNameAr,
    );

    final newPosts = [...currentPosts];
    newPosts[postIndex] = updatedPost;
    state = AsyncValue.data(newPosts);

    try {
      if (wasLiked) {
        await _repo.unlikePost(postId);
      } else {
        await _repo.likePost(postId);
      }
    } catch (e) {
      state = AsyncValue.data(currentPosts);
    }
  }

  Future<void> deletePost(String postId) async {
    final currentPosts = state.value ?? [];
    state = AsyncValue.data(currentPosts.where((p) => p.id != postId).toList());

    try {
      await _repo.deletePost(postId);
    } catch (e) {
      state = AsyncValue.data(currentPosts);
    }
  }
}

final commentsProvider = FutureProvider.family<List<CommentModel>, String>((
  ref,
  postId,
) {
  return ref.read(postRepositoryProvider).getComments(postId);
});
