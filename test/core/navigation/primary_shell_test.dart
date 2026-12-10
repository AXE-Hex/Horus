import 'dart:ui' show SemanticsAction;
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
import 'package:horus/shared/layout/horus_sidebar.dart';
import 'package:horus/features/university/presentation/screens/university_home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class _FixtureAuth extends AuthController {
  _FixtureAuth(this.fixture);
  final AuthState fixture;

  @override
  AuthState build() => fixture;

  void replace(AuthState next) => state = next;
}

AuthState _auth({
  String userId = 'arch1-test-user',
  UserRole role = UserRole.student,
  Set<RolePermission> additionalPermissions = const {},
}) {
  final user = User(
    id: userId,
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
      RolePermission.accessMessaging.code,
      RolePermission.enrollCourses.code,
      RolePermission.editOwnProfile.code,
      RolePermission.viewGrades.code,
      ...additionalPermissions.map((permission) => permission.code),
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
                  builder: (context, state) => const UniversityHomeScreen(),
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
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/colleges-selection',
                  builder: (context, state) =>
                      const Scaffold(body: Text('Colleges directory')),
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
          path: '/advisor-approval',
          builder: (context, state) =>
              const Scaffold(body: Text('Registration review destination')),
        ),
        GoRoute(
          path: '/dean-assignment',
          builder: (context, state) =>
              const Scaffold(body: Text('Advisor assignment destination')),
        ),
        GoRoute(
          path: '/schedule-builder',
          builder: (context, state) =>
              const Scaffold(body: Text('Schedule builder destination')),
        ),
        GoRoute(
          path: '/dashboard',
          redirect: (context, state) => '/university',
        ),
        GoRoute(path: '/control', redirect: (context, state) => '/university'),
        GoRoute(
          path: '/professor-dashboard',
          redirect: (context, state) => '/courses',
        ),
      ],
    ),
  ],
);

final _testRouterProvider = Provider.autoDispose.family<GoRouter, String>((
  ref,
  location,
) {
  ref.watch(authControllerProvider.select((auth) => auth.user?.id));
  final router = _router(location);
  ref.onDispose(router.dispose);
  return router;
});

Future<void> _pumpShell(
  WidgetTester tester, {
  String location = '/feed',
  double width = 400,
  double height = 900,
  double textScale = 1,
  double bottomInset = 0,
  double keyboardInset = 0,
  UserRole role = UserRole.student,
  AppLocale locale = AppLocale.en,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  LocaleSettings.setLocale(locale);
  await tester.pumpWidget(
    TranslationProvider(
      child: ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FixtureAuth(_auth(role: role)),
          ),
        ],
        child: Consumer(
          builder: (context, ref, child) => MaterialApp.router(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            routerConfig: ref.watch(_testRouterProvider(location)),
            builder: (context, child) => Directionality(
              textDirection: locale == AppLocale.ar
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(textScale),
                  padding: EdgeInsets.only(bottom: bottomInset),
                  viewPadding: EdgeInsets.only(bottom: bottomInset),
                  viewInsets: EdgeInsets.only(bottom: keyboardInset),
                ),
                child: child!,
              ),
            ),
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
        (jsonDecode(
                  File(
                    'test/fixtures/navigation/audited_routes.json',
                  ).readAsStringSync(),
                )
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

  test('folder deep links stay in the Courses branch', () {
    expect(
      primaryDestinationForLocation(
        '/courses/course-1/materials/folders/folder-1',
      ),
      HorusPrimaryDestination.courses,
    );
    expect(
      primaryDestinationForLocation('/courses/course-1/posts/folders/folder-1'),
      isNull,
    );
  });

  test('application router retains the professor legacy URL mapping', () {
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
    expect(
      primaryDestinationForLocation('/professor-dashboard'),
      HorusPrimaryDestination.courses,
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

  for (final width in [390.0, 768.0]) {
    testWidgets(
      'Dashboard has one content heading and shows services at $width',
      (tester) async {
        await _pumpShell(tester, location: '/university', width: width);
        final dashboard = find.byType(UniversityHomeScreen);
        expect(
          find.descendant(
            of: dashboard,
            matching: find.text(t.navigation.workspace),
          ),
          findsOneWidget,
        );
        expect(find.text(t.navigation.university_academic), findsOneWidget);
        expect(
          find.text(t.navigation.university_academic_records),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('University root shows grouped permitted services in shell', (
    tester,
  ) async {
    await _pumpShell(tester, location: '/university');

    final navigation = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(
      navigation.selectedIndex,
      primaryNavigationOrder.indexOf(HorusPrimaryDestination.university),
    );
    expect(find.byKey(const ValueKey('university-directory')), findsNothing);
    expect(find.byKey(const ValueKey('university-workspace')), findsOneWidget);
    await _ensureWorkspaceSection(tester, 'university-workspace');
    expect(find.text('Academic'), findsOneWidget);
    expect(find.text('Academic records'), findsOneWidget);
    expect(find.text('Course Registration'), findsOneWidget);
    expect(find.text('Academic Transcript'), findsOneWidget);
    expect(find.text('Operations'), findsNothing);
    expect(find.text('Support'), findsNothing);
    expect(
      find.widgetWithText(NavigationDestination, 'Dashboard'),
      findsOneWidget,
    );

    await tester.tap(find.text('Course Registration'));
    await tester.pumpAndSettle();
    expect(find.text('Registration'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      primaryNavigationOrder.indexOf(HorusPrimaryDestination.university),
    );
  });

  testWidgets('University operations follow route capability grants', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    LocaleSettings.setLocale(AppLocale.en);
    final router = _router('/university');
    addTearDown(router.dispose);
    final auth = _auth(
      role: UserRole.dean,
      additionalPermissions: {
        RolePermission.manageSchedules,
        RolePermission.approveEnrollments,
        RolePermission.assignAdvisors,
      },
    );
    await tester.pumpWidget(
      TranslationProvider(
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => _FixtureAuth(auth)),
          ],
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsNothing);
    if (find.byType(HorusSidebar).evaluate().isNotEmpty) {
      // Desktop shortcuts now have one canonical place inside Dashboard.
      await tester.tap(find.byKey(const ValueKey('dashboard-disclosure')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('sidebar-/schedule-builder')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('sidebar-/advisor-approval')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('sidebar-/dean-assignment')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('university-operations')), findsNothing);
    } else {
      await _ensureWorkspaceSection(tester, 'university-operations');
      expect(find.text('Operations'), findsOneWidget);
    }
    await tester.ensureVisible(find.text('Timetable editor'));
    expect(find.text('Timetable editor'), findsOneWidget);
    await tester.ensureVisible(find.text('Registration Requests'));
    expect(find.text('Registration Requests'), findsOneWidget);
    await tester.ensureVisible(find.text('Academic advisor assignments'));
    expect(find.text('Academic advisor assignments'), findsOneWidget);

    await tester.ensureVisible(find.text('Registration Requests'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registration Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Registration review destination'), findsOneWidget);
    expect(
      primaryDestinationForLocation(
        router.routeInformationProvider.value.uri.path,
      ),
      HorusPrimaryDestination.university,
    );

    router.pop();
    await tester.pumpAndSettle();
    if (find.byType(HorusSidebar).evaluate().isNotEmpty) {
      expect(
        find.byKey(const ValueKey('sidebar-/dean-assignment')),
        findsOneWidget,
      );
    } else {
      expect(find.text('Operations'), findsOneWidget);
    }
    await tester.ensureVisible(find.text('Academic advisor assignments'));
    await tester.tap(find.text('Academic advisor assignments'));
    await tester.pumpAndSettle();
    expect(find.text('Advisor assignment destination'), findsOneWidget);
    expect(
      primaryDestinationForLocation(
        router.routeInformationProvider.value.uri.path,
      ),
      HorusPrimaryDestination.university,
    );
  });

  for (final widthCase in <(double, Type?)>[
    (400, NavigationBar),
    (800, NavigationRail),
    (1200, null),
  ]) {
    testWidgets('University hierarchy fits ${widthCase.$1}px in shell', (
      tester,
    ) async {
      await _pumpShell(tester, location: '/university', width: widthCase.$1);
      await _ensureWorkspaceSection(tester, 'university-workspace');
      if (widthCase.$2 != null) {
        expect(find.text('Academic records'), findsOneWidget);
        expect(find.byType(widthCase.$2!), findsOneWidget);
      } else {
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(NavigationRail), findsNothing);
        expect(find.byType(HorusSidebar), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('dashboard-disclosure')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const ValueKey('sidebar-/transcript')),
        );
        expect(
          find.byKey(const ValueKey('sidebar-/transcript')),
          findsOneWidget,
        );
        expect(find.text('Academic records'), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('University root follows Arabic RTL layout', (tester) async {
    await _pumpShell(tester, location: '/university', locale: AppLocale.ar);
    await _ensureWorkspaceSection(tester, 'university-workspace');
    expect(find.text('الشؤون الأكاديمية'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(UniversityHomeScreen))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('University root builds in $mode', (tester) async {
      await _pumpShell(tester, location: '/university', themeMode: mode);
      await _ensureWorkspaceSection(tester, 'university-workspace');
      expect(find.text('Academic'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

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

  for (final width in [768.0, 1280.0]) {
    testWidgets('Dashboard navigation has a named tap action at $width', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await _pumpShell(tester, width: width, height: 1024);
        final dashboard = width == 768
            ? find.descendant(
                of: find.byType(NavigationRail),
                matching: find.byIcon(HorusPrimaryDestination.university.icon),
              )
            : find.byKey(const ValueKey('sidebar-/university'));
        expect(dashboard, findsOneWidget);
        final control = tester.getSemantics(dashboard);
        expect(control.label, contains(t.navigation.workspace));
        expect(
          control.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
        );
        control.owner!.performAction(control.id, SemanticsAction.tap);
        await tester.pumpAndSettle();
        expect(find.byType(UniversityHomeScreen), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    });
  }

  for (final widthCase in <(double, Type)>[
    (400, NavigationBar),
    (800, NavigationRail),
  ]) {
    testWidgets(
      '${widthCase.$2} shell preserves its approved adaptive destinations',
      (tester) async {
        await _pumpShell(tester, width: widthCase.$1);
        expect(find.byType(widthCase.$2), findsOneWidget);
        if (widthCase.$2 == NavigationBar) {
          expect(
            tester
                .widget<NavigationBar>(find.byType(NavigationBar))
                .destinations,
            hasLength(4),
          );
        } else {
          expect(
            tester
                .widget<NavigationRail>(find.byType(NavigationRail))
                .destinations,
            hasLength(6),
          );
        }
        final context = tester.element(find.byType(widthCase.$2));
        expect(primaryNavigationOrder.map((item) => item.label(context)), [
          'Home',
          'Dashboard',
          'Courses',
          'Colleges',
          'Messages',
        ]);
      },
    );
  }

  testWidgets(
    'all four approved destinations open their existing routes',
    (tester) async {
      await _pumpShell(tester);
      for (final route in [
        '/university',
        '/colleges-selection',
        '/settings',
        '/feed',
      ]) {
        await tester.tap(find.byKey(ValueKey('mobile-nav-$route')));
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(HorusRouterShell));
        expect(
          GoRouter.of(context).routeInformationProvider.value.uri.path,
          route,
        );
        final navigation = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(
          navigation.destinations.map(
            (item) => (item as NavigationDestination).key,
          ),
          [
            const ValueKey('mobile-nav-/feed'),
            const ValueKey('mobile-nav-/university'),
            const ValueKey('mobile-nav-/colleges-selection'),
            const ValueKey('mobile-nav-/settings'),
          ],
        );
      }
    },
  );

  testWidgets(
    'permission loss and logout immediately remove mobile destinations',
    (tester) async {
      await _pumpShell(tester);
      final context = tester.element(find.byType(HorusRouterShell));
      final controller =
          ProviderScope.containerOf(
                context,
              ).read(authControllerProvider.notifier)
              as _FixtureAuth;
      controller.replace(
        _auth(
          userId: 'second-account',
          role: UserRole.professor,
        ).copyWith(permissionCodes: {}),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mobile-nav-/feed')), findsNothing);
      expect(
        find.byKey(const ValueKey('mobile-nav-/colleges-selection')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('mobile-nav-/settings')), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byTooltip(t.extracted.log_out), findsOneWidget);
      await tester.tap(find.text(t.navigation.workspace).hitTestable());
      await tester.pumpAndSettle();
      expect(
        GoRouter.of(
          tester.element(find.byType(HorusRouterShell)),
        ).routeInformationProvider.value.uri.path,
        '/university',
      );
      controller.replace(AuthState());
      await tester.pumpAndSettle();
      expect(find.byType(NavigationDestination), findsNothing);
      expect(find.byTooltip(t.extracted.log_out), findsNothing);
    },
  );

  for (final sample in [
    (280.0, 650.0, 2.0, AppLocale.ar, ThemeMode.dark),
    (320.0, 740.0, 1.0, AppLocale.en, ThemeMode.light),
    (390.0, 844.0, 3.0, AppLocale.en, ThemeMode.dark),
    (844.0, 390.0, 1.5, AppLocale.ar, ThemeMode.light),
  ]) {
    testWidgets(
      'four fixed mobile items fit ${sample.$1}x${sample.$2} at scale ${sample.$3}',
      (tester) async {
        await _pumpShell(
          tester,
          width: sample.$1,
          height: sample.$2,
          textScale: sample.$3,
          locale: sample.$4,
          themeMode: sample.$5,
          bottomInset: 24,
        );
        final bar = find.byType(NavigationBar);
        expect(bar, findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(tester.widget<NavigationBar>(bar).destinations, hasLength(4));
        expect(
          find.descendant(
            of: bar,
            matching: find.byType(SingleChildScrollView),
          ),
          findsNothing,
        );
        final bounds = tester.getRect(bar);
        expect(bounds.left, greaterThanOrEqualTo(0));
        expect(bounds.right, lessThanOrEqualTo(sample.$1));
        expect(bounds.bottom, lessThanOrEqualTo(sample.$2 - 24));
        for (final label
            in find
                .descendant(of: bar, matching: find.byType(Text))
                .evaluate()) {
          final rect = tester.getRect(find.byWidget(label.widget));
          expect(rect.top, greaterThanOrEqualTo(bounds.top));
          expect(rect.bottom, lessThanOrEqualTo(bounds.bottom));
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'keyboard appearance leaves the form area free of bottom navigation',
    (tester) async {
      await _pumpShell(tester, keyboardInset: 300);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'selected workspace button returns a hidden destination to its root',
    (tester) async {
      await _pumpShell(tester, location: '/conversations');
      await tester.tap(find.byKey(const ValueKey('mobile-nav-/university')));
      await tester.pumpAndSettle();
      expect(
        GoRouter.of(
          tester.element(find.byType(HorusRouterShell)),
        ).routeInformationProvider.value.uri.path,
        '/university',
      );
    },
  );

  testWidgets(
    'account switching discards the previous branch interaction state',
    (tester) async {
      await _pumpShell(tester);
      await tester.tap(find.text('Increment'));
      await tester.pumpAndSettle();
      expect(find.text('Count 1'), findsOneWidget);
      final context = tester.element(find.byType(HorusRouterShell));
      final controller =
          ProviderScope.containerOf(
                context,
              ).read(authControllerProvider.notifier)
              as _FixtureAuth;
      controller.replace(
        _auth(userId: 'second-account', role: UserRole.teachingAssistant),
      );
      await tester.pumpAndSettle();
      expect(find.text('Count 0'), findsOneWidget);
      expect(find.text('Count 1'), findsNothing);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
        hasLength(4),
      );
    },
  );

  testWidgets('expanded shell uses persistent application sidebar', (
    tester,
  ) async {
    await _pumpShell(tester, width: 1200);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(HorusSidebar), findsOneWidget);
    await tester.tap(find.byTooltip(t.navigation.collapse));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.navigation.expand));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsWidgets);
  });

  testWidgets('switching primary branches preserves the Feed branch state', (
    tester,
  ) async {
    await _pumpShell(tester);
    await tester.tap(find.text('Increment'));
    await tester.pumpAndSettle();
    expect(find.text('Count 1'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mobile-nav-/university')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('university-workspace')), findsOneWidget);

    await tester.ensureVisible(find.byType(NavigationDestination).at(0));
    await tester.tap(find.byType(NavigationDestination).at(0));
    await tester.pumpAndSettle();
    expect(find.text('Count 1'), findsOneWidget);
  });

  for (final entry in <(String, int)>[
    ('/feed', 0),
    ('/conversations/abc', 1),
    ('/courses', 1),
    ('/registration', 1),
    ('/digital-id', 3),
    ('/settings', 3),
  ]) {
    testWidgets('${entry.$1} selects primary domain ${entry.$2}', (
      tester,
    ) async {
      await _pumpShell(tester, location: entry.$1);
      if (entry.$1 == '/conversations/abc') {
        // Compact threads intentionally hide global navigation, while their
        // underlying Messages branch must remain selected.
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.text('Conversation abc'), findsOneWidget);
        expect(
          tester
              .widget<StatefulNavigationShell>(
                find.byType(StatefulNavigationShell),
              )
              .currentIndex,
          entry.$2,
        );
        return;
      }
      final navigationBar = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );
      expect(navigationBar.selectedIndex, entry.$2);
    });
  }

  testWidgets(
    'equal effective permissions expose the same four mobile destinations',
    (tester) async {
      for (final role in [
        UserRole.student,
        UserRole.professor,
        UserRole.dean,
      ]) {
        await _pumpShell(tester, role: role);
        expect(
          tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
          hasLength(4),
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('primary labels are unique and selection is synchronized', (
    tester,
  ) async {
    await _pumpShell(tester);
    final navigation = tester.widget<NavigationBar>(find.byType(NavigationBar));
    final context = tester.element(find.byType(NavigationBar));
    final labels = primaryNavigationOrder.map(
      (destination) => destination.label(context),
    );
    expect(labels.toSet(), hasLength(5));
    expect(navigation.selectedIndex, HorusPrimaryDestination.feed.index);
  });

  testWidgets(
    'primary navigation uses the approved Dashboard destination label',
    (tester) async {
      await _pumpShell(tester);
      expect(
        find.widgetWithText(NavigationDestination, 'Dashboard'),
        findsOneWidget,
      );
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
        hasLength(4),
      );
    },
  );

  testWidgets('Arabic RTL shell keeps the four approved destination labels', (
    tester,
  ) async {
    await _pumpShell(tester, locale: AppLocale.ar);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
      hasLength(4),
    );
    expect(find.text('الرئيسية'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byType(NavigationBar))),
      TextDirection.rtl,
    );
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('$mode shell builds with four navigation actions', (
      tester,
    ) async {
      await _pumpShell(tester, themeMode: mode);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
        hasLength(4),
      );
    });
  }

  testWidgets('legacy student dashboard URL opens the University domain', (
    tester,
  ) async {
    await _pumpShell(tester, location: '/dashboard');
    await _ensureWorkspaceSection(tester, 'university-workspace');
    expect(find.text('Academic'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      primaryNavigationOrder.indexOf(HorusPrimaryDestination.university),
    );
  });

  testWidgets('legacy control URL opens the existing Dashboard route', (
    tester,
  ) async {
    await _pumpShell(tester, location: '/control');
    await _ensureWorkspaceSection(tester, 'university-workspace');
    expect(find.text('Academic'), findsOneWidget);
    expect(
      find.widgetWithText(NavigationDestination, 'Dashboard'),
      findsOneWidget,
    );
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      primaryNavigationOrder.indexOf(HorusPrimaryDestination.university),
    );
  });

  testWidgets('legacy professor dashboard URL opens Courses', (tester) async {
    await _pumpShell(tester, location: '/professor-dashboard');
    expect(find.text('Courses workspace'), findsOneWidget);
  });
}

Future<void> _ensureWorkspaceSection(WidgetTester tester, String key) async {
  final section = find.byKey(ValueKey(key));
  expect(section, findsOneWidget);
  await tester.ensureVisible(section);
  await tester.pumpAndSettle();
}
