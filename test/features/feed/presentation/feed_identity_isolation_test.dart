import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import '../support/feed_test_backend.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('feed and comment caches reload for the current account', () async {
    final backend = FeedTestBackend();
    final client = backend.createClient();
    final container = await feedTestContainer(client);
    addTearDown(() async {
      container.dispose();
      await client.dispose();
    });
    expect(
      (await container.read(feedProvider.future)).first.authorId,
      firstFeedUser,
    );
    expect(
      (await container.read(
        commentsProvider('shared-post').future,
      )).single.authorId,
      firstFeedUser,
    );
    await recoverFeedUser(client, secondFeedUser);
    await waitForFeedIdentity(container, secondFeedUser);
    expect(await container.read(feedProvider.future), hasLength(20));
    expect(
      (await container.read(
        feedProvider.future,
      )).every((p) => p.authorId == secondFeedUser),
      isTrue,
    );
    expect(
      (await container.read(
        commentsProvider('shared-post').future,
      )).single.authorId,
      secondFeedUser,
    );
    backend.grantRead = false;
    WidgetsBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.inactive,
    );
    WidgetsBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    await waitForFeedIdentity(container, secondFeedUser);
    final reads = backend.requests
        .where(
          (r) =>
              r.url.path.endsWith('/posts') ||
              r.url.path.endsWith('/post_comments'),
        )
        .length;
    expect(await container.read(feedProvider.future), isEmpty);
    expect(
      await container.read(commentsProvider('shared-post').future),
      isEmpty,
    );
    expect(
      backend.requests
          .where(
            (r) =>
                r.url.path.endsWith('/posts') ||
                r.url.path.endsWith('/post_comments'),
          )
          .length,
      reads,
    );
    expect(container.read(authControllerProvider).permissionCodes, isEmpty);
  });
  for (final operation in ['page', 'like', 'delete']) {
    test(
      'late $operation result cannot restore the previous account feed',
      () async {
        final backend = FeedTestBackend();
        final client = backend.createClient();
        final container = await feedTestContainer(client);
        addTearDown(() async {
          container.dispose();
          await client.dispose();
        });
        final first = await container.read(feedProvider.future);
        final notifier = container.read(feedProvider.notifier);
        final gate = Completer<void>();
        late Future<void> pending;
        if (operation == 'page') {
          backend.holdPageOwner = firstFeedUser;
          backend.pageGate = gate;
          pending = notifier.loadMore();
        } else {
          backend.mutationGate = gate;
          backend.failMutation = true;
          pending = operation == 'like'
              ? notifier.toggleLike(first.first.id)
              : notifier.deletePost(first.first.id);
        }
        await recoverFeedUser(client, secondFeedUser);
        await waitForFeedIdentity(container, secondFeedUser);
        final current = await container.read(feedProvider.future);
        expect(current, hasLength(20));
        expect(current.every((p) => p.authorId == secondFeedUser), isTrue);
        gate.complete();
        await pending;
        expect(
          container.read(feedProvider).requireValue.map((p) => p.id),
          current.map((p) => p.id),
        );
        expect(
          container
              .read(feedProvider)
              .requireValue
              .every((p) => p.authorId == secondFeedUser),
          isTrue,
        );
        expect(notifier.isLoadingMore, isFalse);
        expect(notifier.loadMoreError, isNull);
      },
    );
  }
  test(
    'refresh supersedes an in-flight page without appending stale rows',
    () async {
      final backend = FeedTestBackend();
      final client = backend.createClient();
      final container = await feedTestContainer(client);
      addTearDown(() async {
        container.dispose();
        await client.dispose();
      });
      await container.read(feedProvider.future);
      final notifier = container.read(feedProvider.notifier);
      backend.holdPageOwner = firstFeedUser;
      backend.pageGate = Completer<void>();
      final pending = notifier.loadMore();
      await notifier.refresh();
      final refreshed = container
          .read(feedProvider)
          .requireValue
          .map((post) => post.id)
          .toList();
      backend.pageGate!.complete();
      await pending;
      expect(
        container.read(feedProvider).requireValue.map((post) => post.id),
        refreshed,
      );
      expect(notifier.hasMore, isTrue);
      expect(notifier.isLoadingMore, isFalse);
    },
  );

  test(
    'failed like rollback preserves another successfully liked post',
    () async {
      final backend = FeedTestBackend();
      final client = backend.createClient();
      final container = await feedTestContainer(client);
      addTearDown(() async {
        container.dispose();
        await client.dispose();
      });
      final posts = await container.read(feedProvider.future);
      final notifier = container.read(feedProvider.notifier);
      backend.gatedMutationPost = posts.first.id;
      backend.mutationGate = Completer<void>();
      backend.failMutation = true;
      final failed = notifier.toggleLike(posts.first.id);
      await notifier.toggleLike(posts[1].id);
      expect(container.read(feedProvider).requireValue[1].isLiked, isTrue);
      backend.mutationGate!.complete();
      await failed;
      expect(container.read(feedProvider).requireValue.first.isLiked, isFalse);
      expect(container.read(feedProvider).requireValue[1].isLiked, isTrue);
    },
  );
  test('refresh does not race the initial feed build', () async {
    final backend = FeedTestBackend()
      ..holdFirstPage = true
      ..holdPageOwner = firstFeedUser
      ..pageGate = Completer<void>();
    final client = backend.createClient();
    final container = await feedTestContainer(client);
    addTearDown(() async {
      container.dispose();
      await client.dispose();
    });
    final initial = container.read(feedProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final refresh = container.read(feedProvider.notifier).refresh();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final reads = backend.requests
        .where((r) => r.url.path.endsWith('/posts'))
        .length;
    backend.pageGate!.complete();
    await initial;
    await refresh;
    expect(reads, 1);
    expect(container.read(feedProvider).requireValue, hasLength(20));
  });
}
