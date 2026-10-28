import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:horus/features/feed/presentation/providers/feed_provider.dart';
import 'package:horus/features/feed/presentation/screens/feed_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _Publisher extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'visual-publisher',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'visual-publisher',
      email: 'fixture@example.invalid',
      fullName: 'Preview Publisher',
      roles: const [UserRole.dean],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: const {'profiles.read', 'posts.create'},
  );
}

class _ReferencePosts extends FeedNotifier {
  @override
  Future<List<PostModel>> build() async => [
    for (var index = 0; index < 3; index++)
      PostModel(
        id: 'visual-post-$index',
        authorId: 'visual-author-$index',
        authorName: 'University news · Visual fixture',
        content:
            'Synthetic preview content for the Home layout. Existing university updates appear here from the live feed.',
        mediaUrls: const [],
        type: PostType.announcement,
        createdAt: DateTime.utc(2026, 10, 28),
        updatedAt: DateTime.utc(2026, 10, 28),
        likesCount: 0,
        commentsCount: 0,
      ),
  ];
  @override
  bool get hasMore => false;
}

void main() {
  setUpAll(() async {
    for (final font in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ('Cairo', 'assets/fonts/Cairo-Regular.ttf'),
      ('Inter', 'assets/fonts/Inter-Regular.ttf'),
      (
        'packages/lucide_icons_flutter/Lucide',
        'packages/lucide_icons_flutter/assets/lucide.ttf',
      ),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  for (final scenario in [
    (390.0, 844.0, AppLocale.en, true, 1.0),
    (768.0, 1024.0, AppLocale.en, true, 1.0),
    (1366.0, 900.0, AppLocale.en, true, 1.0),
    (390.0, 844.0, AppLocale.ar, false, 1.0),
    (320.0, 900.0, AppLocale.ar, true, 2.0),
  ]) {
    testWidgets(
      'Home banner and authorized composer remain usable at $scenario',
      (tester) async {
        tester.view.physicalSize = Size(scenario.$1, scenario.$2);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => LocaleSettings.setLocale(scenario.$3));
        addTearDown(
          () => tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en)),
        );
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(_Publisher.new),
                feedProvider.overrideWith(_ReferencePosts.new),
              ],
              child: MaterialApp(
                theme: scenario.$4 ? AppTheme.darkTheme : AppTheme.lightTheme,
                locale: Locale(scenario.$3.languageCode),
                supportedLocales: AppLocaleUtils.supportedLocales,
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scenario.$5)),
                  child: child!,
                ),
                home: const RepaintBoundary(
                  key: ValueKey('feed-reference-capture'),
                  child: FeedScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final hero = find.byKey(const ValueKey('feed-university-banner'));
        final composer = find.byKey(const ValueKey('feed-create-prompt'));
        expect(hero, findsOneWidget);
        expect(composer, findsOneWidget);
        expect(find.byKey(const ValueKey('feed-create-post')), findsOneWidget);
        expect(
          tester.getBottomLeft(hero).dy,
          lessThan(tester.getTopLeft(composer).dy),
        );
        expect(tester.takeException(), isNull);
        const directory = String.fromEnvironment('HORUS_VISUAL_OUTPUT');
        if (directory.isNotEmpty) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('feed-reference-capture')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File(
              '$directory/feed-${scenario.$1.toInt()}-${scenario.$3.languageCode}-${scenario.$4}.png',
            );
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
      },
    );
  }
}
