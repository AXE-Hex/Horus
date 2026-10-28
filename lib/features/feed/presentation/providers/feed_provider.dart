import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/data/repositories/post_repository.dart';

final feedProvider = AsyncNotifierProvider<FeedNotifier, List<PostModel>>(
  FeedNotifier.new,
);

const feedPageSize = 20;

enum FeedFilter { all, announcements }

class FeedNotifier extends AsyncNotifier<List<PostModel>> {
  PostRepository get _repo => ref.read(postRepositoryProvider);
  int _generation = 0;
  AuthState? _identity;
  FeedFilter _filter = FeedFilter.all;
  final _mutationVersions = <String, int>{};
  int _nextOffset = 0;
  bool _hasMore = true;
  bool _loadingMore = false;
  Object? _loadMoreError;

  FeedFilter get filter => _filter;

  Future<List<PostModel>> _fetchPage(int offset) => switch (_filter) {
    FeedFilter.all => _repo.getFeed(limit: feedPageSize, offset: offset),
    FeedFilter.announcements => _repo.getAnnouncements(
      limit: feedPageSize,
      offset: offset,
    ),
  };

  bool get isLoadingMore => _loadingMore;
  bool get hasMore => _hasMore;
  Object? get loadMoreError => _loadMoreError;

  bool _isCurrent(int generation, AuthState identity) =>
      ref.mounted &&
      generation == _generation &&
      identical(ref.read(authControllerProvider), identity) &&
      canAccessRouteForState('/feed', identity);

  void _resetPageState() {
    _nextOffset = 0;
    _hasMore = false;
    _loadingMore = false;
    _loadMoreError = null;
    _mutationVersions.clear();
  }

  @override
  Future<List<PostModel>> build() async {
    final identity = ref.watch(authControllerProvider);
    _identity = identity;
    final generation = ++_generation;
    _resetPageState();
    if (!canAccessRouteForState('/feed', identity)) return const [];
    final posts = await _fetchPage(0);
    if (!_isCurrent(generation, identity)) return const [];
    _nextOffset = posts.length;
    _hasMore = posts.length == feedPageSize;
    return posts;
  }

  Future<void> selectFilter(FeedFilter filter) async {
    if (_filter == filter) return;
    final identity = _identity;
    if (identity == null || !_isCurrent(_generation, identity)) return;
    _filter = filter;
    final generation = ++_generation;
    _resetPageState();
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() => _fetchPage(0));
    if (!_isCurrent(generation, identity)) return;
    state = result;
    result.whenData((posts) {
      _nextOffset = posts.length;
      _hasMore = posts.length == feedPageSize;
    });
  }

  Future<void> refresh() async {
    final identity = _identity;
    if (state.isLoading ||
        identity == null ||
        !_isCurrent(_generation, identity)) {
      return;
    }
    final generation = ++_generation;
    _resetPageState();
    state = const AsyncValue.loading();
    final refreshed = await AsyncValue.guard(() => _fetchPage(0));
    if (!_isCurrent(generation, identity)) return;
    state = refreshed;
    refreshed.whenData((posts) {
      _nextOffset = posts.length;
      _hasMore = posts.length == feedPageSize;
    });
  }

  Future<void> loadMore() async {
    final current = state.value;
    final identity = _identity;
    final generation = _generation;
    if (state.isLoading ||
        _loadingMore ||
        !_hasMore ||
        current == null ||
        identity == null ||
        !_isCurrent(generation, identity)) {
      return;
    }
    _loadingMore = true;
    _loadMoreError = null;
    state = AsyncValue.data(current);
    try {
      final nextPage = await _fetchPage(_nextOffset);
      if (!_isCurrent(generation, identity)) return;
      final visible = state.value ?? current;
      final existingIds = visible.map((post) => post.id).toSet();
      final additions = nextPage.where((post) => existingIds.add(post.id));
      state = AsyncValue.data([...visible, ...additions]);
      _nextOffset += nextPage.length;
      _hasMore = nextPage.length == feedPageSize;
    } catch (error) {
      if (!_isCurrent(generation, identity)) return;
      _loadMoreError = error;
    } finally {
      if (_isCurrent(generation, identity)) {
        _loadingMore = false;
        if (state.value case final visible?) state = AsyncValue.data(visible);
      }
    }
  }

  Future<void> addPost(PostModel post) async {
    final identity = _identity;
    if (state.isLoading ||
        identity == null ||
        !_isCurrent(_generation, identity) ||
        post.authorId != identity.user?.id) {
      return;
    }
    if (_filter == FeedFilter.announcements &&
        post.type != PostType.announcement) {
      return;
    }
    final current = state.value ?? [];
    if (!current.any((existing) => existing.id == post.id)) {
      // The new row is now at the start of the backend's ordered feed. Move
      // the offset past it so the next page does not repeat an existing row.
      _nextOffset++;
    }
    state = AsyncValue.data([post, ...current]);
  }

  Future<void> toggleLike(String postId) async {
    final identity = _identity;
    final generation = _generation;
    if (state.isLoading ||
        identity == null ||
        !_isCurrent(generation, identity)) {
      return;
    }
    final mutation = (_mutationVersions[postId] ?? 0) + 1;
    _mutationVersions[postId] = mutation;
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
    } catch (_) {
      if (!_isCurrent(generation, identity) ||
          _mutationVersions[postId] != mutation) {
        return;
      }
      state = AsyncValue.data([
        for (final visible in state.value ?? <PostModel>[])
          if (identical(visible, updatedPost)) post else visible,
      ]);
    }
  }

  Future<void> deletePost(String postId) async {
    final identity = _identity;
    final generation = _generation;
    if (state.isLoading ||
        identity == null ||
        !_isCurrent(generation, identity)) {
      return;
    }
    final mutation = (_mutationVersions[postId] ?? 0) + 1;
    _mutationVersions[postId] = mutation;
    final currentPosts = state.value ?? [];
    final index = currentPosts.indexWhere((post) => post.id == postId);
    if (index < 0) return;
    state = AsyncValue.data(currentPosts.where((p) => p.id != postId).toList());

    try {
      await _repo.deletePost(postId);
    } catch (_) {
      if (!_isCurrent(generation, identity) ||
          _mutationVersions[postId] != mutation) {
        return;
      }
      final visible = [...?state.value];
      if (visible.any((post) => post.id == postId)) return;
      visible.insert(index.clamp(0, visible.length), currentPosts[index]);
      state = AsyncValue.data(visible);
    }
  }
}

final commentsProvider = FutureProvider.family<List<CommentModel>, String>((
  ref,
  postId,
) {
  final identity = ref.watch(authControllerProvider);
  if (!canAccessRouteForState('/feed', identity)) return const [];
  return ref.watch(postRepositoryProvider).getComments(postId);
});
