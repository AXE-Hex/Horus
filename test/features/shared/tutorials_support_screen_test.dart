import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/shared/presentation/screens/support_screen.dart';
import 'package:horus/features/shared/presentation/screens/tutorials_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

// Overrides the external identity snapshot; route capabilities stay real.
class _GuideIdentity extends AuthController {
  _GuideIdentity(this.identity);
  final AuthState identity;

  @override
  AuthState build() => identity;
}

AuthState _identity(Set<String> permissions) => AuthState(
  user: User(
    id: 'tutorial-test-user',
    aud: 'authenticated',
    appMetadata: const {},
    userMetadata: const {},
    createdAt: '2026-01-01T00:00:00Z',
  ),
  profile: ProfileModel(
    id: 'tutorial-test-user',
    email: 'tutorial@example.invalid',
    fullName: 'Tutorial Fixture',
    roles: const [UserRole.student],
    isActive: true,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: permissions,
);

typedef _GuideDisplay = ({double width, AppLocale locale, ThemeMode theme});

Future<GoRouter> _pumpGuides(
  WidgetTester tester,
  AuthState auth,
  _GuideDisplay display,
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
    initialLocation: '/tutorials',
    routes: [
      GoRoute(path: '/tutorials', builder: (_, _) => const TutorialsScreen()),
      GoRoute(path: '/support', builder: (_, _) => const SupportScreen()),
      for (final path in [
        '/feed',
        '/conversations',
        '/courses',
        '/university',
        '/more',
      ])
        GoRoute(
          path: path,
          builder: (_, _) => Scaffold(body: Text('Destination $path')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => _GuideIdentity(auth)),
        ],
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
  return router;
}

void main() {
  for (final display in <_GuideDisplay>[
    (width: 320, locale: AppLocale.ar, theme: ThemeMode.dark),
    (width: 768, locale: AppLocale.en, theme: ThemeMode.light),
    (width: 1440, locale: AppLocale.de, theme: ThemeMode.dark),
    (width: 1920, locale: AppLocale.zh, theme: ThemeMode.light),
  ]) {
    testWidgets('guides open a real permitted area at ${display.width}', (
      tester,
    ) async {
      final router = await _pumpGuides(
        tester,
        _identity({'profiles.read', 'forums.access', 'courses.enroll'}),
        display,
      );
      expect(find.text(t.shared.tutorial_guides.intro), findsOneWidget);
      expect(find.byIcon(Icons.play_circle_outline), findsNothing);
      await tester.tap(find.text(t.navigation.feed));
      await tester.pumpAndSettle();
      expect(find.text('Destination /feed'), findsOneWidget);
      router.go('/support');
      await tester.pumpAndSettle();
      expect(find.text('19XXX'), findsNothing);
      expect(find.text('support@hue.edu.eg'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('guides hide destinations without the account capability', (
    tester,
  ) async {
    await _pumpGuides(tester, _identity({'courses.enroll'}), (
      width: 768,
      locale: AppLocale.en,
      theme: ThemeMode.light,
    ));
    expect(find.text(t.navigation.feed), findsNothing);
    expect(find.text(t.navigation.messages), findsNothing);
    expect(find.text(t.navigation.courses), findsOneWidget);
    expect(find.text(t.navigation.university), findsOneWidget);
  });

  testWidgets('guides do not offer a domain while identity is unavailable', (
    tester,
  ) async {
    await _pumpGuides(tester, const AuthState(), (
      width: 768,
      locale: AppLocale.en,
      theme: ThemeMode.light,
    ));
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.text(t.navigation.university), findsNothing);
  });
}
