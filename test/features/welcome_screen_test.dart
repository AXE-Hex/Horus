import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/welcome/presentation/screens/welcome_screen.dart';

class _SignedOutAuth extends AuthController {
  @override
  AuthState build() => const AuthState();
}

void main() {
  for (final size in [
    (320.0, AppLocale.ar, ThemeMode.dark, 2.0),
    (1366.0, AppLocale.en, ThemeMode.light, 1.0),
  ]) {
    testWidgets(
      'welcome keeps sign-in usable at ${size.$1}px with text scale ${size.$4}',
      (tester) async {
        tester.view.physicalSize = Size(size.$1, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => LocaleSettings.setLocale(size.$2));
        addTearDown(
          () => tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en)),
        );
        final router = GoRouter(
          initialLocation: '/welcome',
          routes: [
            GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
            GoRoute(
              path: '/login',
              builder: (_, _) =>
                  const Scaffold(body: Text('Actual login destination')),
            ),
            GoRoute(
              path: '/language-selection',
              builder: (_, _) =>
                  const Scaffold(body: Text('Language selection destination')),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          TranslationProvider(
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(_SignedOutAuth.new),
              ],
              child: MaterialApp.router(
                routerConfig: router,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: size.$3,
                builder: (context, child) => Directionality(
                  textDirection: size.$2 == AppLocale.ar
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(size.$4),
                      disableAnimations: true,
                    ),
                    child: child!,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text(t.auth.login.submit));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.auth.login.submit));
        await tester.pumpAndSettle();
        expect(find.text('Actual login destination'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
