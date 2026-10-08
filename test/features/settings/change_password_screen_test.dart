import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/auth/presentation/screens/guest_registration_screen.dart';
import 'package:horus/features/settings/presentation/screens/change_password_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _user = {
  'id': 'password-test-user',
  'aud': 'authenticated',
  'email': 'fixture@horus.edu.eg',
  'app_metadata': <String, Object>{},
  'user_metadata': <String, Object>{},
  'created_at': '2026-01-01T00:00:00Z',
};

Future<void> _restoreSession(SupabaseClient client) async {
  await client.auth.recoverSession(
    jsonEncode({
      'access_token': 'test-token-only',
      'refresh_token': 'test-refresh-only',
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'user': _user,
    }),
  );
}

Future<SupabaseClient> _createClient(
  WidgetTester tester,
  MockClient httpClient,
) async {
  // The SDK creates a JSON isolate; initialize it outside Flutter fake async.
  return (await tester.runAsync(
    () async => SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: httpClient,
    ),
  ))!;
}

typedef _Display = ({double width, AppLocale locale, ThemeMode theme});

Future<GoRouter> _pumpPassword(
  WidgetTester tester,
  SupabaseClient client,
  _Display display,
) async {
  tester.view.physicalSize = Size(display.width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.runAsync(() => LocaleSettings.setLocale(display.locale));
  addTearDown(
    () => tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en)),
  );
  final router = GoRouter(
    initialLocation: '/change-password',
    routes: [
      GoRoute(
        path: '/change-password',
        builder: (_, _) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/more',
        builder: (_, _) => const Scaffold(body: Text('Password destination')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [supabaseClientProvider.overrideWithValue(client)],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: display.theme,
          builder: (context, child) => Directionality(
            textDirection: display.locale == AppLocale.ar
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
  return router;
}

Future<void> _submit(WidgetTester tester, String password) async {
  await tester.enterText(find.byType(TextFormField).at(0), password);
  await tester.enterText(find.byType(TextFormField).at(1), password);
  final button = find.widgetWithText(
    ElevatedButton,
    t.settings.change_password,
  );
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

void main() {
  for (final display in <_Display>[
    (width: 320, locale: AppLocale.ar, theme: ThemeMode.dark),
    (width: 768, locale: AppLocale.en, theme: ThemeMode.light),
    (width: 1440, locale: AppLocale.de, theme: ThemeMode.dark),
    (width: 1920, locale: AppLocale.zh, theme: ThemeMode.light),
  ]) {
    testWidgets('weak password is not sent at ${display.width}', (
      tester,
    ) async {
      final client = await _createClient(
        tester,
        MockClient((_) async => fail('Unexpected Auth request')),
      );
      addTearDown(() => tester.runAsync(client.dispose));
      await _pumpPassword(tester, client, display);
      await _submit(tester, 'abcdefghijkl');
      expect(find.byType(ChangePasswordScreen), findsOneWidget);
      expect(find.text(t.auth.password_policy.requirements), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scenario in [
    ('weak_password', 422, AppLocale.ar),
    ('over_request_rate_limit', 429, AppLocale.en),
    ('invalid_credentials', 401, AppLocale.de),
    ('unexpected_failure', 500, AppLocale.zh),
  ]) {
    testWidgets('Auth ${scenario.$1} is safe and localized', (tester) async {
      final client = await _createClient(
        tester,
        MockClient((request) async {
          // Profile loading is outside this password-flow test; no real network.
          if (request.method != 'PUT') {
            return http.Response(
              '{"code":"PGRST116","message":"missing"}',
              404,
            );
          }
          return http.Response(
            jsonEncode({
              'code': scenario.$1,
              'msg': 'PRIVATE_AUTH_DIAGNOSTIC',
              if (scenario.$1 == 'weak_password')
                'weak_password': {
                  'reasons': ['characters'],
                },
            }),
            scenario.$2,
          );
        }),
      );
      addTearDown(() => tester.runAsync(client.dispose));
      await tester.runAsync(() => _restoreSession(client));
      await _pumpPassword(tester, client, (
        width: 768,
        locale: scenario.$3,
        theme: ThemeMode.light,
      ));
      await _submit(tester, 'Abcdefghij1!');
      await tester.pumpAndSettle();
      final copy = t.auth.password_policy;
      final expected = switch (scenario.$1) {
        'weak_password' => copy.rejected,
        'over_request_rate_limit' => copy.rate_limited,
        'invalid_credentials' => copy.sign_in_again,
        _ => copy.update_failed,
      };
      expect(find.text(expected), findsOneWidget);
      expect(find.textContaining('PRIVATE_AUTH_DIAGNOSTIC'), findsNothing);
      expect(find.byType(ChangePasswordScreen), findsOneWidget);
    });
  }

  testWidgets('password success waits for Auth confirmation', (tester) async {
    final confirmation = Completer<http.Response>();
    final client = await _createClient(
      tester,
      MockClient((request) async {
        if (request.method == 'PUT') return confirmation.future;
        return http.Response('{"code":"PGRST116","message":"missing"}', 404);
      }),
    );
    addTearDown(() => tester.runAsync(client.dispose));
    await tester.runAsync(() => _restoreSession(client));
    final router = await _pumpPassword(tester, client, (
      width: 768,
      locale: AppLocale.en,
      theme: ThemeMode.light,
    ));
    await _submit(tester, 'Abcdefghij1!');
    expect(find.text(t.settings.password_changed_successfully), findsNothing);
    expect(find.byType(ChangePasswordScreen), findsOneWidget);
    confirmation.complete(http.Response(jsonEncode(_user), 200));
    await tester.pumpAndSettle();
    expect(find.text(t.settings.password_changed_successfully), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/more');
  });

  testWidgets('guest signup rejects a password without required classes', (
    tester,
  ) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    final client = await _createClient(
      tester,
      MockClient((_) async => fail('Weak signup reached Auth')),
    );
    addTearDown(() => tester.runAsync(client.dispose));
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [supabaseClientProvider.overrideWithValue(client)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const GuestRegistrationScreen(),
          ),
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    for (final entry in [
      'Fixture',
      'fixture',
      'abcdefghijkl',
      'abcdefghijkl',
    ].asMap().entries) {
      await tester.enterText(fields.at(entry.key), entry.value);
    }
    final button = find.widgetWithText(
      ElevatedButton,
      t.auth.guest_registration.submit,
    );
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    expect(find.text(t.auth.password_policy.requirements), findsWidgets);
    expect(find.byType(GuestRegistrationScreen), findsOneWidget);
  });
}
