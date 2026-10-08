import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/features/shared/presentation/screens/security_screen.dart';

typedef _SecurityDisplay = ({double width, AppLocale locale, ThemeMode theme});

Future<void> _pumpSecurity(
  WidgetTester tester,
  _SecurityDisplay display,
) async {
  tester.view.physicalSize = Size(display.width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.runAsync(() => LocaleSettings.setLocale(display.locale));
  addTearDown(() => LocaleSettings.setLocale(AppLocale.en));
  final router = GoRouter(
    initialLocation: '/biometrics',
    routes: [
      GoRoute(path: '/biometrics', builder: (_, _) => const SecurityScreen()),
      for (final path in ['/sessions', '/change-password'])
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
}

void main() {
  for (final width in [390.0, 768.0, 1440.0]) {
    for (final locale in [AppLocale.en, AppLocale.ar]) {
      for (final theme in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets(
          'security shows supported actions at $width ${locale.name} ${theme.name}',
          (tester) async {
            await _pumpSecurity(tester, (
              width: width,
              locale: locale,
              theme: theme,
            ));
            expect(find.text(t.shared.biometric_login), findsNothing);
            expect(find.text(t.shared.twofactor_auth), findsNothing);
            expect(find.byType(SwitchListTile), findsNothing);
            expect(find.text(t.shared.view_active_sessions), findsOneWidget);
            expect(find.text(t.shared.change_password), findsOneWidget);
            final screenContext = tester.element(find.byType(SecurityScreen));
            expect(
              Directionality.of(screenContext),
              locale == AppLocale.ar ? TextDirection.rtl : TextDirection.ltr,
            );
            expect(
              Theme.of(screenContext).brightness,
              theme == ThemeMode.dark ? Brightness.dark : Brightness.light,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  for (final path in ['/sessions', '/change-password']) {
    testWidgets('security action opens $path', (tester) async {
      await _pumpSecurity(tester, (
        width: 390,
        locale: AppLocale.en,
        theme: ThemeMode.light,
      ));
      final label = path == '/sessions'
          ? t.shared.view_active_sessions
          : t.shared.change_password;
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('Destination $path'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
