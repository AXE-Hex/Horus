import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/auth/auth_provider.dart' hide AuthState;
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/settings/presentation/screens/change_password_screen.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/widgets/app_text_field.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../feed/support/feed_test_backend.dart';
import '../messaging/support/realtime_test_cleanup.dart';

class _PasswordBackend extends FeedTestBackend {
  final submissions = <http.Request>[];
  final release = Completer<void>();
  bool reject = false;
  bool holdSecond = false;
  bool missingProfile = false;
  final secondRelease = Completer<void>();

  @override
  Future<http.Response> respond(http.Request request) async {
    if (missingProfile && request.url.path.endsWith('/profiles')) {
      return http.Response(
        '{"code":"PGRST116","message":"Synthetic missing profile"}',
        404,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.url.path.endsWith('/logout')) {
      return http.Response('', 204, request: request);
    }
    if (request.method != 'PUT' ||
        !request.url.path.endsWith('/auth/v1/user')) {
      return super.respond(request);
    }
    submissions.add(request);
    final owner = request.headers['authorization']!.contains(secondFeedUser)
        ? secondFeedUser
        : firstFeedUser;
    await (holdSecond && submissions.length == 2 ? secondRelease : release)
        .future;
    return http.Response(
      jsonEncode(
        reject
            ? {'code': 'user_banned', 'msg': 'Synthetic denied update'}
            : {
                'id': owner,
                'aud': 'authenticated',
                'email': '$owner@example.invalid',
                'app_metadata': <String, Object>{},
                'user_metadata': <String, Object>{},
                'created_at': '2026-01-01T00:00:00Z',
              },
      ),
      reject ? 403 : 200,
      request: request,
      headers: {'content-type': 'application/json'},
    );
  }
}

Future<void> _drain(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pump();
}

Future<void> _enter(WidgetTester tester, String password) async {
  final scrollable = find
      .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
      .first;
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await tester.pump();
  for (final label in [t.settings.new_password, t.settings.confirm_password]) {
    final field = find.descendant(
      of: find.byWidgetPredicate(
        (widget) => widget is HorusTextField && widget.label == label,
      ),
      matching: find.byType(TextField),
    );
    await tester.scrollUntilVisible(field, 180, scrollable: scrollable);
    await tester.enterText(field, password);
  }
}

void main() {
  for (final scenario in [
    'sameOwner',
    'sameOwnerDenied',
    'switch',
    'roundTrip',
    'deniedAfterSwitch',
    'logout',
  ]) {
    testWidgets(
      'password composer binds private draft and completion to $scenario owner',
      (tester) async {
        await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
        final backend = _PasswordBackend()
          ..reject =
              scenario == 'deniedAfterSwitch' || scenario == 'sameOwnerDenied';
        final client = (await tester.runAsync(
          () async => backend.createClient(),
        ))!;
        final container = (await tester.runAsync(
          () => feedTestContainer(client),
        ))!;
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(body: Text('Settings parent')),
            ),
            GoRoute(
              path: '/password',
              builder: (_, _) => const ChangePasswordScreen(),
            ),
          ],
        );
        try {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: TranslationProvider(
                child: MaterialApp.router(routerConfig: router),
              ),
            ),
          );
          unawaited(router.push<void>('/password'));
          await tester.pumpAndSettle();
          await _enter(tester, 'SyntheticOld1!');
          final button = find.byType(HorusButton);
          await tester.ensureVisible(button);
          await tester.tap(button);
          await _drain(tester);
          expect(backend.submissions, hasLength(1));
          await tester.runAsync(() async {
            if (scenario.startsWith('sameOwner')) {
              await recoverFeedUser(client, firstFeedUser);
              await waitForFeedIdentity(container, firstFeedUser);
            } else if (scenario == 'logout') {
              await client.auth.signOut(scope: SignOutScope.local);
            } else {
              await recoverFeedUser(client, secondFeedUser);
              await waitForFeedIdentity(container, secondFeedUser);
              if (scenario == 'roundTrip') {
                await recoverFeedUser(client, firstFeedUser);
                await waitForFeedIdentity(container, firstFeedUser);
              }
            }
          });
          await tester.pump();
          final draft = tester
              .widget<TextField>(find.byType(TextField).first)
              .controller!;
          expect(
            draft.text,
            scenario.startsWith('sameOwner') ? 'SyntheticOld1!' : isEmpty,
          );
          if (!scenario.startsWith('sameOwner')) {
            await _enter(tester, 'SyntheticNew2!');
          }
          backend.release.complete();
          await _drain(tester);
          await tester.pumpAndSettle();
          if (scenario == 'sameOwner') {
            expect(find.byType(ChangePasswordScreen), findsNothing);
            expect(find.text('Settings parent'), findsOneWidget);
          } else if (scenario == 'sameOwnerDenied') {
            expect(find.byType(ChangePasswordScreen), findsOneWidget);
            expect(draft.text, 'SyntheticOld1!');
            expect(
              find.text(t.auth.password_policy.not_allowed),
              findsOneWidget,
            );
            expect(
              tester.widget<HorusButton>(find.byType(HorusButton)).isLoading,
              isFalse,
            );
          } else {
            expect(find.byType(ChangePasswordScreen), findsOneWidget);
            expect(find.text('Settings parent'), findsNothing);
            expect(
              tester
                  .widget<TextField>(find.byType(TextField).first)
                  .controller!
                  .text,
              'SyntheticNew2!',
            );
            expect(
              find.text(t.settings.password_changed_successfully),
              findsNothing,
            );
            expect(find.text(t.auth.password_policy.not_allowed), findsNothing);
            if (scenario == 'logout') {
              await tester.tap(find.byType(HorusButton));
              await tester.pumpAndSettle();
              expect(backend.submissions, hasLength(1));
              expect(
                find.text(t.auth.password_policy.sign_in_again),
                findsOneWidget,
              );
            }
          }
          expect(tester.takeException(), isNull);
        } finally {
          if (!backend.release.isCompleted) backend.release.complete();
          await _drain(tester);
          await tester.pumpWidget(const SizedBox.shrink());
          router.dispose();
          container.dispose();
          await tester.runAsync(() async {
            await client.removeAllChannels();
            await client.dispose();
          });
          await finishRealtimeTestCleanup(tester, client);
        }
      },
    );
  }

  testWidgets(
    'password submit rejects duplicate activation before the next frame',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _PasswordBackend();
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: const MaterialApp(home: ChangePasswordScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _enter(tester, 'SyntheticOld1!');
        final button = find.byType(HorusButton);
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.tap(button);
        await _drain(tester);
        expect(backend.submissions, hasLength(1));
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        backend.release.complete();
        await _drain(tester);
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    },
  );
  testWidgets('old password completion never pops a newer route', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    final backend = _PasswordBackend();
    final client = (await tester.runAsync(() async => backend.createClient()))!;
    final container = (await tester.runAsync(() => feedTestContainer(client)))!;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const ChangePasswordScreen()),
        GoRoute(
          path: '/other',
          builder: (_, _) => const Scaffold(body: Text('Other current route')),
        ),
      ],
    );
    try {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TranslationProvider(
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _enter(tester, 'SyntheticOld1!');
      await tester.ensureVisible(find.byType(HorusButton));
      await tester.tap(find.byType(HorusButton));
      await _drain(tester);
      expect(backend.submissions, hasLength(1));
      unawaited(router.push<void>('/other'));
      await tester.pumpAndSettle();
      backend.release.complete();
      await _drain(tester);
      await tester.pumpAndSettle();
      expect(find.text('Other current route'), findsOneWidget);
      expect(find.text(t.settings.password_changed_successfully), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      if (!backend.release.isCompleted) backend.release.complete();
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
      container.dispose();
      await tester.runAsync(() async {
        await client.removeAllChannels();
        await client.dispose();
      });
      await finishRealtimeTestCleanup(tester, client);
    }
  });

  testWidgets(
    'own Auth credential change does not require an academic profile',
    (tester) async {
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final backend = _PasswordBackend()..missingProfile = true;
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      await tester.runAsync(() => recoverFeedUser(client, firstFeedUser));
      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(client)],
      );
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: const MaterialApp(home: ChangePasswordScreen()),
            ),
          ),
        );
        await _drain(tester);
        expect(container.read(authControllerProvider).profile, isNull);
        expect(container.read(authControllerProvider).user?.id, firstFeedUser);
        await _enter(tester, 'SyntheticOld1!');
        await tester.ensureVisible(find.byType(HorusButton));
        await tester.tap(find.byType(HorusButton));
        await _drain(tester);
        expect(backend.submissions, hasLength(1));
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        backend.release.complete();
        await _drain(tester);
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    },
  );

  for (final (width, locale, dark) in [
    (320.0, AppLocale.ar, true),
    (768.0, AppLocale.en, false),
    (1366.0, AppLocale.ar, false),
  ]) {
    testWidgets('password fields remain usable at 200 percent $width $locale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => LocaleSettings.setLocale(locale));
      final backend = _PasswordBackend();
      final client = (await tester.runAsync(
        () async => backend.createClient(),
      ))!;
      final container = (await tester.runAsync(
        () => feedTestContainer(client),
      ))!;
      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TranslationProvider(
              child: MaterialApp(
                locale: Locale(locale.languageCode),
                theme: dark
                    ? AppTheme.darkThemeFor(Locale(locale.languageCode))
                    : AppTheme.lightThemeFor(Locale(locale.languageCode)),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(2)),
                  child: Directionality(
                    textDirection: locale == AppLocale.ar
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: child!,
                  ),
                ),
                home: const ChangePasswordScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _enter(tester, 'SyntheticOld1!');
        await tester.ensureVisible(find.byType(HorusButton));
        await tester.tap(find.byType(HorusButton));
        await _drain(tester);
        expect(backend.submissions, hasLength(1));
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        backend.release.complete();
        await _drain(tester);
        container.dispose();
        await tester.runAsync(() async {
          await client.removeAllChannels();
          await client.dispose();
        });
        await finishRealtimeTestCleanup(tester, client);
      }
    });
  }
  testWidgets('old account completion cannot unlock a newer password request', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    final backend = _PasswordBackend()..holdSecond = true;
    final client = (await tester.runAsync(() async => backend.createClient()))!;
    final container = (await tester.runAsync(() => feedTestContainer(client)))!;
    try {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TranslationProvider(
            child: const MaterialApp(home: ChangePasswordScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _enter(tester, 'SyntheticOld1!');
      await tester.ensureVisible(find.byType(HorusButton));
      await tester.tap(find.byType(HorusButton));
      await _drain(tester);
      await tester.runAsync(() async {
        await recoverFeedUser(client, secondFeedUser);
        await waitForFeedIdentity(container, secondFeedUser);
      });
      await tester.pump();
      await _enter(tester, 'SyntheticNew2!');
      await tester.ensureVisible(find.byType(HorusButton));
      await tester.tap(find.byType(HorusButton));
      await _drain(tester);
      expect(backend.submissions, hasLength(2));
      backend.release.complete();
      await _drain(tester);
      expect(
        tester.widget<HorusButton>(find.byType(HorusButton)).isLoading,
        isTrue,
      );
      expect(find.text(t.settings.password_changed_successfully), findsNothing);
      await tester.tap(find.byType(HorusButton));
      await _drain(tester);
      expect(backend.submissions, hasLength(2));
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      if (!backend.release.isCompleted) backend.release.complete();
      backend.secondRelease.complete();
      await _drain(tester);
      container.dispose();
      await tester.runAsync(() async {
        await client.removeAllChannels();
        await client.dispose();
      });
      await finishRealtimeTestCleanup(tester, client);
    }
  });
}
