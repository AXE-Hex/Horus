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
  AuthState build() => AuthState();
}

class _Posts extends FeedNotifier {
  @override
  Future<List<PostModel>> build() async => [
    PostModel(
      id: 'fixture',
      authorId: 'fixture',
      collegeId: 'college',
      departmentId: 'department',
      collegeNameEn: 'Development College',
      departmentNameEn: 'Development Computing',
      content: 'Synthetic post.',
      mediaUrls: const [],
      type: PostType.text,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      likesCount: 0,
      commentsCount: 1,
    ),
  ];
  @override
  bool get hasMore => false;
}

void main() {
  test(
    'comment counts render a localized summary for each enabled locale',
    () async {
      final english = (await AppLocale.en.build()).feed;
      expect(english.commentCount(count: 1), 'Comments: 1');
      expect(english.commentCount(count: 2), 'Comments: 2');

      final arabic = (await AppLocale.ar.build()).feed;
      expect(arabic.commentCount(count: 1), 'التعليقات: 1');
      expect(arabic.commentCount(count: 2), 'التعليقات: 2');
      expect(arabic.commentCount(count: 3), 'التعليقات: 3');
      expect(arabic.commentCount(count: 11), 'التعليقات: 11');

      final german = (await AppLocale.de.build()).feed;
      expect(german.commentCount(count: 1), 'Kommentare: 1');
      expect(german.commentCount(count: 2), 'Kommentare: 2');

      final chinese = (await AppLocale.zh.build()).feed;
      expect(chinese.commentCount(count: 1), '评论：1 条');
      expect(chinese.commentCount(count: 2), '评论：2 条');
    },
  );

  for (final scenario in [
    (320.0, TextDirection.ltr, 1.0),
    (320.0, TextDirection.rtl, 2.0),
    (768.0, TextDirection.ltr, 2.0),
    (1440.0, TextDirection.rtl, 1.0),
  ]) {
    testWidgets('long college metadata fits at $scenario', (tester) async {
      tester.view.physicalSize = Size(scenario.$1, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        TranslationProvider(
          child: ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(_Auth.new),
              feedProvider.overrideWith(_Posts.new),
            ],
            child: MaterialApp(
              builder: (context, child) => Directionality(
                textDirection: scenario.$2,
                child: MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scenario.$3)),
                  child: child!,
                ),
              ),
              home: const FeedScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final postContent = tester.widget<Text>(find.text('Synthetic post.'));
      expect(postContent.textDirection, TextDirection.ltr);
      expect(
        postContent.textAlign,
        scenario.$2 == TextDirection.rtl ? TextAlign.right : TextAlign.left,
      );
      expect(find.text('Comments: 1'), findsOneWidget);
      expect(find.text('1 comments'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('department label uses the dark theme accessible accent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_Auth.new),
            feedProvider.overrideWith(_Posts.new),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const FeedScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text('Development Computing').first);
    expect(text.style?.color, AppTheme.darkTheme.colorScheme.primary);
    expect(tester.takeException(), isNull);
  });
}
