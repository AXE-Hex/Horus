import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/screens/feed_screen.dart';
import 'package:horus/shared/widgets/app_card.dart';

class _NoPermissionAuthController extends AuthController {
  @override
  AuthState build() => const AuthState();
}

class _SinglePostNotifier extends FeedNotifier {
  FeedFilter _selected = FeedFilter.all;
  List<PostModel> _original = [];

  @override
  FeedFilter get filter => _selected;

  @override
  Future<void> selectFilter(FeedFilter filter) async {
    if (_selected == FeedFilter.all) _original = state.requireValue;
    _selected = filter;
    state = AsyncValue.data(
      filter == FeedFilter.all ? _original : <PostModel>[],
    );
  }

  @override
  Future<List<PostModel>> build() async => [
    PostModel(
      id: 'post-1',
      authorId: 'author-1',
      content: 'A university community post',
      mediaUrls: const [],
      type: PostType.text,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
      likesCount: 2,
      commentsCount: 1,
      authorName: 'Horus Student',
    ),
  ];

  @override
  bool get hasMore => false;
}

void main() {
  testWidgets('Feed renders a readable post and marks unavailable controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    LocaleSettings.setLocale(AppLocale.en);

    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              _NoPermissionAuthController.new,
            ),
            feedProvider.overrideWith(_SinglePostNotifier.new),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const FeedScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A university community post'), findsOneWidget);
    expect(find.text('Horus Student'), findsOneWidget);
    expect(
      tester
          .getSize(
            find.ancestor(
              of: find.text('A university community post'),
              matching: find.byType(HorusCard),
            ),
          )
          .width,
      inInclusiveRange(1400, 1440),
    );
    expect(find.byType(ChoiceChip), findsNWidgets(2));
    await tester.tap(
      find.widgetWithText(ChoiceChip, t.extracted.announcements),
    );
    await tester.pumpAndSettle();
    expect(find.text('A university community post'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, t.academic.all));
    await tester.pumpAndSettle();
    expect(find.text('A university community post'), findsOneWidget);
    expect(find.byTooltip(t.feed.shareUnavailable), findsOneWidget);
    expect(find.text(t.feed.createPost), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Feed text and actions render in Arabic RTL and dark theme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    LocaleSettings.setLocale(AppLocale.ar);

    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              _NoPermissionAuthController.new,
            ),
            feedProvider.overrideWith(_SinglePostNotifier.new),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: FeedScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A university community post'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
