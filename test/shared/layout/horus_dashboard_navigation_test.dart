import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/core/theme/theme_provider.dart';
import 'package:horus/shared/layout/horus_header_controls.dart';
import 'package:horus/shared/layout/horus_navigation.dart';
import 'package:horus/shared/layout/horus_sidebar.dart';
import 'package:horus/shared/layout/horus_destination.dart';
import '../../design_system/glass_preview_fixtures.dart';

void main() {
  test(
    'every authorized Dashboard destination has one canonical sidebar location',
    () {
      final container = ProviderContainer(
        overrides: [authControllerProvider.overrideWith(GlassPreviewAuth.new)],
      );
      addTearDown(container.dispose);
      final auth = container
          .read(authControllerProvider)
          .copyWith(
            permissionCodes: RolePermission.values.map((p) => p.code).toSet(),
          );
      final roots = [
        ...primaryDestinations(auth).map((e) => e.route),
        '/schedule',
        '/settings',
        '/profile',
      ];
      final children = dashboardDestinations(auth);
      final all = [...roots, ...children.map((e) => e.route)];
      expect(all.toSet(), hasLength(all.length));
      expect(children.map((e) => e.route), contains('/registration'));
      expect(children.map((e) => e.route), isNot(contains('/courses')));
      expect(children.map((e) => e.route), isNot(contains('/schedule')));
      expect(dashboardDestinations(const AuthState()), isEmpty);
    },
  );
  for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
    testWidgets(
      'Dashboard disclosure is separate from overview navigation $direction',
      (tester) async {
        final selected = <int>[];
        final routes = <String>[];
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Directionality(
              textDirection: direction,
              child: Scaffold(
                body: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: HorusSidebar(
                    initiallyExpanded: true,
                    showBrand: false,
                    navigationLabel: 'Navigation',
                    selectedIndex: 0,
                    onSelected: selected.add,
                    onDashboardSelected: routes.add,
                    destinations: const [
                      HorusDestination(
                        route: '/feed',
                        label: 'Home',
                        icon: Icons.home,
                      ),
                      HorusDestination(
                        route: '/university',
                        label: 'Dashboard',
                        icon: Icons.dashboard,
                      ),
                      HorusDestination(
                        route: '/courses',
                        label: 'Courses',
                        icon: Icons.book,
                      ),
                    ],
                    dashboardDestinations: const [
                      HorusDestination(
                        route: '/courses',
                        label: 'Duplicate Courses',
                        icon: Icons.book,
                      ),
                      HorusDestination(
                        route: '/registration',
                        label: 'Registration',
                        icon: Icons.school,
                      ),
                      HorusDestination(
                        route: '/registration',
                        label: 'Duplicate Registration',
                        icon: Icons.school,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        expect(
          find.byKey(const ValueKey('sidebar-/registration')),
          findsNothing,
        );
        expect(
          find.text('Dashboard'),
          findsOneWidget,
          reason:
              'Expanded group labels remain visible beside their disclosure.',
        );
        await tester.tap(find.byKey(const ValueKey('dashboard-disclosure')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('sidebar-/registration')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('sidebar-/courses')), findsOneWidget);
        expect(find.text('Duplicate Courses'), findsNothing);
        expect(find.text('Duplicate Registration'), findsNothing);
        await tester.tap(find.byKey(const ValueKey('sidebar-/registration')));
        expect(routes, ['/registration']);
        await tester.tap(find.byKey(const ValueKey('sidebar-/university')));
        expect(selected, [1]);
        await tester.tap(find.byKey(const ValueKey('dashboard-disclosure')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('sidebar-/registration')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'header theme, language and shortcuts perform real actions without a profile menu',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final routes = <String>[];
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TranslationProvider(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: HorusHeaderControls(
                  compact: false,
                  onNavigate: routes.add,
                  destinations: const [
                    HorusDestination(
                      route: '/courses',
                      label: 'Courses',
                      icon: Icons.book,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('header-appearance')));
      await tester.pumpAndSettle();
      expect(container.read(themeControllerProvider).value, ThemeMode.dark);
      await tester.tap(find.byKey(const ValueKey('header-shortcuts')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Courses'));
      await tester.pumpAndSettle();
      expect(routes, ['/courses']);
      await tester.tap(find.byKey(const ValueKey('header-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.onboarding.language.arabic));
      await tester.pumpAndSettle();
      expect(LocaleSettings.currentLocale, AppLocale.ar);
      expect(find.byTooltip(t.navigation.view_profile), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    },
  );
}
