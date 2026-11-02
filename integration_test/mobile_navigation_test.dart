import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/app/horus_app.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/app_router.dart';
import 'package:horus/core/theme/theme_provider.dart';
import 'package:horus/shared/layout/horus_navigation.dart';
import 'package:integration_test/integration_test.dart';

import 'support/horus_harness.dart';

ProviderContainer _container(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(HorusApp)),
  listen: false,
);

Future<void> _waitUntil(WidgetTester tester, bool Function() ready) async {
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (!ready() && DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  expect(
    ready(),
    isTrue,
    reason: 'The real application did not reach the expected navigation state.',
  );
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  testWidgets('physical phone navigation with real isolated role accounts', (
    tester,
  ) async {
    final client = localSupabaseTestClient();
    expect(
      Uri.parse(const String.fromEnvironment('HORUS_TEST_SUPABASE_URL')).port,
      56321,
    );
    final harness = HorusIntegrationHarness(tester);
    await harness.boot(client: client);
    try {
      for (final fixture in [
        (
          UserRole.student,
          const String.fromEnvironment('HORUS_TEST_STUDENT_EMAIL'),
          const String.fromEnvironment('HORUS_TEST_STUDENT_PASSWORD'),
        ),
        (
          UserRole.professor,
          const String.fromEnvironment('HORUS_TEST_PROFESSOR_EMAIL'),
          const String.fromEnvironment('HORUS_TEST_PROFESSOR_PASSWORD'),
        ),
        (
          UserRole.teachingAssistant,
          const String.fromEnvironment('HORUS_TEST_TA_EMAIL'),
          const String.fromEnvironment('HORUS_TEST_TA_PASSWORD'),
        ),
      ]) {
        expect(fixture.$2, isNotEmpty);
        expect(fixture.$3, isNotEmpty);
        await harness.signIn(fixture.$2, fixture.$3);
        await _waitUntil(tester, () => harness.authState.isReady);
        expect(harness.authState.profile!.roles, contains(fixture.$1));
        final expected = mobileDestinations(
          harness.authState,
        ).map((item) => item.route).toList();
        expect(expected, [
          '/feed',
          '/university',
          '/colleges-selection',
          '/settings',
        ]);
        await _waitUntil(
          tester,
          () => find.byType(NavigationBar).evaluate().length == 1,
        );
        final container = _container(tester);
        final router = container.read(routerProvider);
        await LocaleSettings.setLocale(AppLocale.en);
        await container
            .read(themeControllerProvider.notifier)
            .setTheme(ThemeMode.light);
        await tester.pumpAndSettle();
        if (fixture.$1 == UserRole.student) {
          await binding.convertFlutterSurfaceToImage();
          await tester.pump();
        }
        for (final route in expected) {
          await tester.tap(find.byKey(ValueKey('mobile-nav-$route')));
          await tester.pumpAndSettle();
          expect(harness.currentRoute, route);
          expect(find.byType(NavigationBar), findsOneWidget);
          final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
          expect(bar.destinations, hasLength(4));
          expect(bar.selectedIndex, expected.indexOf(route));
          expect(
            find.descendant(
              of: find.byType(NavigationBar),
              matching: find.byType(SingleChildScrollView),
            ),
            findsNothing,
          );
          expect(tester.takeException(), isNull);
        }
        if (fixture.$1 == UserRole.student) {
          router.go('/university');
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text(t.navigation.courses));
          await tester.tap(find.text(t.navigation.courses));
          await tester.pumpAndSettle();
          expect(harness.currentRoute, '/courses');
          expect(
            tester
                .widget<NavigationBar>(find.byType(NavigationBar))
                .selectedIndex,
            1,
          );
          await binding.takeScreenshot('student-courses-en-light');
          router.go('/university');
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text(t.navigation.messages));
          await tester.tap(find.text(t.navigation.messages));
          await tester.pumpAndSettle();
          expect(harness.currentRoute, '/conversations');
          router.go('/university');
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text(t.schedule.title));
          await tester.tap(find.text(t.schedule.title));
          await tester.pumpAndSettle();
          expect(harness.currentRoute, '/schedule');
          router.go('/settings');
          await tester.pumpAndSettle();
          await tester.tap(find.text(t.extracted.account));
          await tester.pumpAndSettle();
          await tester.tap(find.text(t.extracted.edit_profile));
          await tester.pumpAndSettle();
          expect(harness.currentRoute, '/profile');
          router.pop();
          await tester.pumpAndSettle();
          expect(harness.currentRoute, '/settings');
        }
        await LocaleSettings.setLocale(AppLocale.ar);
        await container
            .read(themeControllerProvider.notifier)
            .setTheme(ThemeMode.dark);
        router.go('/university');
        await tester.pumpAndSettle();
        expect(
          Directionality.of(tester.element(find.byType(NavigationBar))),
          TextDirection.rtl,
        );
        expect(tester.takeException(), isNull);
        await binding.takeScreenshot(
          '${fixture.$1.name.toLowerCase()}-workspace-ar-dark',
        );
        await harness.logout();
        await _waitUntil(
          tester,
          () =>
              !harness.authState.isAuthenticated &&
              find.byType(NavigationBar).evaluate().isEmpty,
        );
      }
    } finally {
      await harness.dispose();
      await client.dispose();
    }
  });
}
