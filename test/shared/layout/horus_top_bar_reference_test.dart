import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/shared/layout/horus_top_bar.dart';
import 'package:http/http.dart' as http;
import '../../features/feed/support/feed_test_backend.dart';

class _TopBarBackend extends FeedTestBackend {
  _TopBarBackend({this.allowActions = true});
  final bool allowActions;
  @override
  Future<http.Response> respond(http.Request request) async {
    final response = await super.respond(request);
    if (!allowActions || !request.url.path.endsWith('/role_permissions')) {
      return response;
    }
    final permissions = jsonDecode(response.body) as List;
    for (final code in [
      'posts.create',
      'notifications.read',
      'forums.access',
      'profiles.self_edit',
    ]) {
      permissions.add({
        'role_id': 'student-role',
        'permissions': {'id': code, 'code': code},
      });
    }
    return http.Response(
      jsonEncode(permissions),
      200,
      headers: response.headers,
      request: request,
    );
  }
}

void main() {
  for (final (width, direction, dark, scale) in [
    (320.0, TextDirection.rtl, true, 2.0),
    (390.0, TextDirection.ltr, false, 1.0),
    (768.0, TextDirection.rtl, true, 1.5),
    (1024.0, TextDirection.ltr, false, 1.0),
    (1536.0, TextDirection.ltr, true, 1.0),
  ]) {
    testWidgets('reference topbar fits $width and keeps authorized actions', (
      tester,
    ) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      tester.view.physicalSize = Size(width, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final client = (await tester.runAsync(
        () async => _TopBarBackend().createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      final routes = <String>[];
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: MaterialApp(
                theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: Scaffold(
                  body: Directionality(
                    textDirection: direction,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: HorusTopBar(
                        section: t.navigation.feed,
                        onNavigate: routes.add,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(HorusTopBar)).height,
          width >= 900 ? 88 : 56,
        );
        final image = tester.widget<Image>(find.byType(Image));
        expect(
          (image.image as AssetImage).assetName,
          dark ? 'assets/images/Logo_dark.png' : 'assets/images/Logo_light.png',
        );
        expect(
          find.byKey(const ValueKey('horus-topbar-search')),
          width >= 900 ? findsOneWidget : findsNothing,
        );
        await tester.tap(find.byTooltip(t.feed.createPost));
        await tester.tap(find.byTooltip(t.students.notifications));
        expect(find.byTooltip(t.navigation.messages), findsNothing);
        expect(find.byType(PopupMenuButton<String>), findsNothing);
        expect(routes, ['/create-post', '/notifications']);
        if (width >= 900) {
          await tester.tap(find.byKey(const ValueKey('horus-topbar-search')));
        } else {
          await tester.tap(find.byTooltip(t.navigation.quickSearch));
        }
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.widgetWithText(ListTile, t.settings.title),
          120,
          scrollable: find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        );
        expect(find.widgetWithText(ListTile, t.settings.title), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'unmatched route xyz');
        await tester.pumpAndSettle();
        expect(find.text(t.extracted.no_results), findsOneWidget);
        expect(find.byType(ListTile), findsNothing);
        await tester.tap(
          find.byTooltip(
            MaterialLocalizations.of(
              tester.element(find.byType(TextField)),
            ).deleteButtonTooltip,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(t.extracted.no_results), findsNothing);
        await tester.scrollUntilVisible(
          find.widgetWithText(ListTile, t.settings.title),
          120,
          scrollable: find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        );
        expect(find.widgetWithText(ListTile, t.settings.title), findsOneWidget);
        await tester.enterText(find.byType(TextField), t.settings.title);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ListTile, t.settings.title));
        await tester.pumpAndSettle();
        expect(routes.last, '/settings');
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    });
  }

  testWidgets(
    'restricted topbar omits denied actions and preserves compact section back',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      tester.view.physicalSize = const Size(320, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final client = (await tester.runAsync(
        () async => _TopBarBackend(allowActions: false).createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      var back = 0;
      final routes = <String>[];
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: Scaffold(
                  body: Align(
                    alignment: Alignment.topCenter,
                    child: HorusTopBar(
                      section: t.navigation.feed,
                      pageLabel: t.settings.title,
                      onSection: () => back++,
                      onNavigate: routes.add,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byTooltip(t.feed.createPost), findsNothing);
        expect(find.byTooltip(t.students.notifications), findsNothing);
        expect(find.byTooltip(t.navigation.messages), findsNothing);
        expect(find.byTooltip(t.extracted.log_out), findsOneWidget);
        await tester.tap(find.byTooltip(t.navigation.backToSection));
        expect(back, 1);
        expect(routes, isEmpty);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    },
  );
  testWidgets(
    'route search cannot navigate using a previous account selection',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final client = (await tester.runAsync(
        () async => _TopBarBackend().createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      final routes = <String>[];
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: MaterialApp(
                theme: AppTheme.lightTheme,
                home: Scaffold(
                  body: Align(
                    alignment: Alignment.topCenter,
                    child: HorusTopBar(
                      section: t.navigation.feed,
                      onNavigate: routes.add,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.navigation.quickSearch));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), t.settings.title);
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await recoverFeedUser(client, secondFeedUser);
          await waitForFeedIdentity(container, secondFeedUser);
        });
        await tester.pump();
        await tester.tap(find.widgetWithText(ListTile, t.settings.title));
        await tester.pumpAndSettle();
        expect(routes, isEmpty);
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.runAsync(client.dispose);
      }
    },
  );
}
