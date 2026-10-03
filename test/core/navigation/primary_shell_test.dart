import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/navigation/horus_router_shell.dart';
import 'package:horus/core/navigation/route_domain_map.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/router/app_router.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.fixture);
  final AuthState fixture;

  @override
  AuthState build() => fixture;
}

AuthState _auth({UserRole role = UserRole.student}) {
  final user = User(
    id: 'arch1-test-user',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );
  return AuthState(
    user: user,
    profile: ProfileModel(
      id: user.id,
      email: 'arch1@example.invalid',
      fullName: 'ARCH-1 Test',
      roles: [role],
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: {
      RolePermission.viewProfile.code,
      RolePermission.accessForums.code,
      RolePermission.enrollCourses.code,
      RolePermission.editOwnProfile.code,
      RolePermission.viewGrades.code,
    },
  );
}

GoRouter _router(String initialLocation) => GoRouter(
  initialLocation: initialLocation,
  redirect: (context, state) => state.matchedLocation == '/splash'
      ? resolveInitialDestination(_auth())
      : null,
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const Scaffold(body: Text('Splash')),
    ),
    ShellRoute(
      builder: (context, state, child) =>
          HorusRouterShell(location: state.uri.path, child: child),
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/feed',
                  builder: (context, state) => const _CounterRoot('Feed'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/conversations',
                  builder: (context, state) => const _CounterRoot('Messages'),
                  routes: [
                    GoRoute(
                      path: ':conversationId',
                      builder: (context, state) => Scaffold(
                        body: Text(
                          'Conversation ${state.pathParameters['conversationId']}',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/courses',
                  builder: (context, state) =>
                      const Scaffold(body: Text('Courses workspace')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/university',
                  builder: (context, state) =>
                      const Scaffold(body: Text('University services')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/more',
                  builder: (context, state) =>
                      const Scaffold(body: Text('Profile and more')),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/registration',
          builder: (context, state) =>
              const Scaffold(body: Text('Registration')),
        ),
        GoRoute(
          path: '/digital-id',
          builder: (context, state) => const Scaffold(body: Text('Digital ID')),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const Scaffold(body: Text('Settings')),
        ),
        GoRoute(
          path: '/dashboard',
          builder: (context, state) =>
              const Scaffold(body: Text('Legacy dashboard')),
        ),
      ],
    ),
  ],
);

Future<void> _pumpShell(
  WidgetTester tester, {
  String location = '/feed',
  double width = 400,
  UserRole role = UserRole.student,
  AppLocale locale = AppLocale.en,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  LocaleSettings.setLocale(locale);
  final router = _router(location);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FixtureAuth(_auth(role: role)),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          routerConfig: router,
          builder: (context, child) => Directionality(
            textDirection: locale == AppLocale.ar
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _CounterRoot extends StatefulWidget {
  const _CounterRoot(this.label);
  final String label;

  @override
  State<_CounterRoot> createState() => _CounterRootState();
}

class _CounterRootState extends State<_CounterRoot> {
  var count = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.label),
          Text('Count $count'),
          FilledButton(
            onPressed: () => setState(() => count++),
            child: const Text('Increment'),
          ),
        ],
      ),
    ),
  );
}

void main() {
  test('central route-domain table includes every audited route', () {
    final routes =
        (jsonDecode(File('docs/evidence/ui_a0/routes.json').readAsStringSync())
                as List<dynamic>)
            .cast<Map<String, dynamic>>();
    expect(routes, hasLength(59));
    for (final route in routes) {
      expect(
        currentRouteDomains,
        contains(route['route']),
        reason: 'Missing route-domain entry for ${route['route']}',
      );
    }
  });

  test('application router constructs its stateful primary route tree', () {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(() => _FixtureAuth(_auth())),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);

    expect(router.routeInformationProvider.value.uri.path, '/splash');
    router.go('/professor-dashboard', extra: const <String, Object?>{});
    expect(
      router.routeInformationProvider.value.uri.path,
      '/professor-dashboard',
    );
  });

  test('default authenticated product destination is Feed when admitted', () {
    expect(resolveInitialDestination(_auth()), '/feed');
  });

  testWidgets('signed-in startup opens the Feed shell branch', (tester) async {
    await _pumpShell(tester, location: '/splash');
    expect(find.text('Feed'), findsWidgets);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      HorusPrimaryDestination.feed.index,
    );
  });

  test('legacy current paths resolve to their approved primary domain', () {
    expect(
      primaryDestinationForLocation('/feed'),
      HorusPrimaryDestination.feed,
    );
    expect(
      primaryDestinationForLocation('/conversations/abc'),
      HorusPrimaryDestination.messages,
    );
    expect(
      primaryDestinationForLocation('/courses'),
      HorusPrimaryDestination.courses,
    );
    expect(
      primaryDestinationForLocation('/courses/abc-123'),
      HorusPrimaryDestination.courses,
    );
    expect(
      primaryDestinationForLocation('/courses/abc-123/materials'),
      HorusPrimaryDestination.courses,
    );
    expect(
      primaryDestinationForLocation('/registration'),
      HorusPrimaryDestination.university,
    );
    expect(
      primaryDestinationForLocation('/digital-id'),
      HorusPrimaryDestination.more,
    );
    expect(
      primaryDestinationForLocation('/settings'),
      HorusPrimaryDestination.more,
    );
    expect(primaryDestinationForLocation('/login'), isNull);
  });

  test('nested course routes keep the current course route capability', () {
    expect(
      requiredCapabilitiesForRoute('/courses/course-123'),
      routeCapabilities['/courses'],
    );
    expect(
      requiredCapabilitiesForRoute('/courses/course-123/people'),
      routeCapabilities['/courses'],
    );
    expect(
      canAccessRoute('/courses/course-123/materials', {'courses.enroll'}),
      isTrue,
    );
    expect(
      canAccessRoute('/courses/course-123/materials', {'profiles.read'}),
      isFalse,
    );
  });

  for (final widthCase in <(double, Type)>[
    (400, NavigationBar),
    (800, NavigationRail),
  ]) {
    testWidgets('${widthCase.$2} shell presents five stable domains', (
      tester,
    ) async {
      await _pumpShell(tester, width: widthCase.$1);
      expect(find.byType(widthCase.$2), findsOneWidget);
      if (widthCase.$2 == NavigationBar) {
        expect(
          tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
          hasLength(5),
        );
      } else {
        expect(
          tester
              .widget<NavigationRail>(find.byType(NavigationRail))
              .destinations,
          hasLength(5),
        );
      }
      expect(find.text('Feed'), findsWidgets);
      expect(find.text('Messages'), findsWidgets);
      expect(find.text('Courses'), findsWidgets);
      expect(find.text('University'), findsWidgets);
      expect(find.text('More'), findsWidgets);
    });
  }

  testWidgets('expanded shell uses persistent application sidebar', (
    tester,
  ) async {
    await _pumpShell(tester, width: 1200);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Primary navigation'), findsOneWidget);
    expect(find.text('University'), findsOneWidget);
  });

  testWidgets('switching primary branches preserves the Feed branch state', (
    tester,
  ) async {
    await _pumpShell(tester);
    await tester.tap(find.text('Increment'));
    await tester.pumpAndSettle();
    expect(find.text('Count 1'), findsOneWidget);

    await tester.tap(find.text('Messages').first);
    await tester.pumpAndSettle();
    expect(find.text('Messages'), findsWidgets);

    await tester.tap(find.text('Feed').first);
    await tester.pumpAndSettle();
    expect(find.text('Count 1'), findsOneWidget);
  });

  for (final entry in <(String, int)>[
    ('/feed', 0),
    ('/conversations/abc', 1),
    ('/courses', 2),
    ('/registration', 3),
    ('/digital-id', 4),
    ('/settings', 4),
  ]) {
    testWidgets('${entry.$1} selects primary domain ${entry.$2}', (
      tester,
    ) async {
      await _pumpShell(tester, location: entry.$1);
      final navigationBar = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );
      expect(navigationBar.selectedIndex, entry.$2);
    });
  }

  testWidgets('all roles use the same shell destinations', (tester) async {
    for (final role in [UserRole.student, UserRole.professor, UserRole.dean]) {
      await _pumpShell(tester, role: role);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
        hasLength(5),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('primary labels are unique and selection is synchronized', (
    tester,
  ) async {
    await _pumpShell(tester);
    final navigation = tester.widget<NavigationBar>(find.byType(NavigationBar));
    final context = tester.element(find.byType(NavigationBar));
    final labels = HorusPrimaryDestination.values.map(
      (destination) => destination.label(context),
    );
    expect(labels.toSet(), hasLength(5));
    expect(navigation.selectedIndex, HorusPrimaryDestination.feed.index);
  });

  testWidgets('Arabic RTL shell keeps all five destination labels', (
    tester,
  ) async {
    await _pumpShell(tester, locale: AppLocale.ar);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
      hasLength(5),
    );
    expect(find.text('المنشورات'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byType(NavigationBar))),
      TextDirection.rtl,
    );
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('$mode shell builds with five navigation actions', (
      tester,
    ) async {
      await _pumpShell(tester, themeMode: mode);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
        hasLength(5),
      );
    });
  }

  testWidgets('retained legacy dashboard route remains renderable', (
    tester,
  ) async {
    await _pumpShell(tester, location: '/dashboard');
    expect(find.text('Legacy dashboard'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      HorusPrimaryDestination.university.index,
    );
  });
}
