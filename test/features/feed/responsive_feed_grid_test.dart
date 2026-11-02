import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/screens/feed_screen.dart';

class _Auth extends AuthController {
  @override
  AuthState build() => const AuthState();
}

class _Feed extends FeedNotifier {
  @override
  Future<List<PostModel>> build() async => [
    for (var i = 0; i < 8; i++)
      PostModel(
        id: 'post-$i',
        authorId: 'author-$i',
        content: 'Chronological post $i',
        mediaUrls: const [],
        type: PostType.text,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
        authorName: 'Member $i',
        likesCount: 0,
        commentsCount: 0,
      ),
  ];
  @override
  bool get hasMore => false;
}

final _longBody = List.filled(60, 'Expanded post content.').join(' ');

class _LongFeed extends FeedNotifier {
  @override
  Future<List<PostModel>> build() async => [
    for (var i = 0; i < 2; i++)
      PostModel(
        id: 'long-$i',
        authorId: 'author-$i',
        content: i == 0 ? _longBody : 'Second post',
        mediaUrls: const [],
        type: PostType.text,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        likesCount: 0,
        commentsCount: 0,
        authorName: 'Member $i',
      ),
  ];
  @override
  bool get hasMore => false;
}

void main() {
  testWidgets('expanding a post survives responsive reference reflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_Auth.new),
            feedProvider.overrideWith(_LongFeed.new),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const FeedScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.feed.showMore));
    await tester.pumpAndSettle();
    expect(find.text(_longBody), findsOneWidget);
    tester.view.physicalSize = const Size(768, 1600);
    await tester.pumpAndSettle();
    expect(find.text(_longBody), findsOneWidget);
    expect(find.text(t.feed.showLess), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [390.0, 768.0, 1366.0, 1920.0, 3440.0]) {
    testWidgets('feed adapts chronologically to ${width}px', (tester) async {
      tester.view.physicalSize = Size(width, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_Auth.new),
              feedProvider.overrideWith(_Feed.new),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Directionality(
                textDirection: TextDirection.rtl,
                child: FeedScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final first = tester.getRect(find.text('Chronological post 0'));
      final second = tester.getRect(find.text('Chronological post 1'));
      // The approved reference replaces the legacy card grid with a single
      // chronological stream, including ultrawide displays.
      expect(second.top, greaterThan(first.bottom));
      expect((first.left - second.left).abs(), lessThan(1));
      expect(tester.takeException(), isNull);
    });
  }
}
