import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/navigation/horus_router_shell.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/navigation/route_domain_map.dart';
import 'package:horus/core/router/route_guard.dart';

import 'package:horus/core/router/routes/auth_routes.dart';
import 'package:horus/core/router/routes/onboarding_routes.dart';
import 'package:horus/core/router/routes/home_routes.dart';
import 'package:horus/core/router/routes/academic_routes.dart';
import 'package:horus/core/router/routes/enrollment_routes.dart';
import 'package:horus/core/router/routes/settings_routes.dart';
import 'package:horus/core/router/routes/shared_routes.dart';
import 'package:horus/core/router/routes/feed_routes.dart';
import 'package:horus/core/router/routes/primary_routes.dart';

const _profileMoreRoutePaths = {
  '/about',
  '/biometrics',
  '/change-password',
  '/digital-id',
  '/notifications',
  '/my-access',
  '/privacy-policy',
  '/professor-profile',
  '/profile',
  '/sessions',
  '/settings',
  '/support',
  '/tutorials',
};

List<RouteBase> _routesForPaths(List<RouteBase> source, Set<String> paths) => [
  for (final route in source)
    if (route is GoRoute && paths.contains(route.path)) route,
];

List<RouteBase> _routesOutsidePaths(
  List<RouteBase> source,
  Set<String> paths,
) => [
  for (final route in source)
    if (route is! GoRoute || !paths.contains(route.path)) route,
];

final routerProvider = Provider<GoRouter>((ref) {
  final identity = ref.watch(
    authControllerProvider.select((auth) => auth.user?.id),
  );
  final primaryBranches = createHorusPrimaryBranches();
  final authNotifier = ValueNotifier<AuthState>(
    ref.read(authControllerProvider),
  );

  String? lastReadyIdentity = authNotifier.value.isReady ? identity : null;
  final roleRedirect = RoleChangeRedirect()..observe(authNotifier.value);
  ref.listen<AuthState>(authControllerProvider, (_, next) {
    if (next.isReady) lastReadyIdentity = next.user?.id;
    roleRedirect.observe(next);
    authNotifier.value = next;
  });

  ref.onDispose(authNotifier.dispose);

  const publicOnboardingPaths = {
    '/',
    '/language-selection',
    '/ui-style-selection',
    '/theme-selection',
    '/splash',
    '/welcome',
    '/transition',
  };
  final publicOnboardingRoutes = onboardingRoutes
      .where(
        (route) =>
            route is GoRoute && publicOnboardingPaths.contains(route.path),
      )
      .toList(growable: false);
  final authenticatedOnboardingRoutes = onboardingRoutes
      .where(
        (route) =>
            route is! GoRoute ||
            (!publicOnboardingPaths.contains(route.path) &&
                route.path != '/colleges-selection'),
      )
      .toList(growable: false);

  final profileMoreRoutes = <RouteBase>[
    ..._routesForPaths(settingsRoutes, _profileMoreRoutePaths),
    ..._routesForPaths(sharedRoutes, _profileMoreRoutePaths),
    ..._routesForPaths(homeRoutes, _profileMoreRoutePaths),
    ..._routesForPaths(academicRoutes, _profileMoreRoutePaths),
  ];

  final featureRoutes = <RouteBase>[
    ...authenticatedOnboardingRoutes,
    ..._routesOutsidePaths(homeRoutes, _profileMoreRoutePaths),
    ..._routesOutsidePaths(academicRoutes, _profileMoreRoutePaths),
    ...enrollmentRoutes,
    ..._routesOutsidePaths(settingsRoutes, _profileMoreRoutePaths),
    ..._routesOutsidePaths(sharedRoutes, _profileMoreRoutePaths),
    ...feedRoutes,
  ];
  final shellRoutes = <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => navigationShell,
      restorationScopeId: 'horus-primary-${identity ?? 'anonymous'}',
      branches: [
        for (final destination in HorusPrimaryDestination.values)
          StatefulShellBranch(
            navigatorKey: primaryBranches[destination.index].navigatorKey,
            restorationScopeId:
                primaryBranches[destination.index].restorationScopeId,
            routes: [
              ...primaryBranches[destination.index].routes,
              ...featureRoutes.whereType<GoRoute>().where(
                (route) =>
                    primaryDestinationForLocation(route.path) == destination,
              ),
              if (destination == HorusPrimaryDestination.more)
                ShellRoute(
                  builder: (context, state, child) => child,
                  routes: profileMoreRoutes,
                ),
            ],
          ),
      ],
    ),
    ...featureRoutes.whereType<GoRoute>().where(
      (route) => primaryDestinationForLocation(route.path) == null,
    ),
  ];
  final signedInSettingsCompatibilityRoutes = onboardingRoutes.where(
    (route) =>
        route is GoRoute &&
        const {'/language-selection', '/theme-selection'}.contains(route.path),
  );
  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final auth = authNotifier.value;
      // Revalidation still clears all grants. Retain only the known route;
      // the shell's opaque gate hides/blocks its content until authorization returns.
      if (auth.isLoading &&
          auth.user?.id == lastReadyIdentity &&
          lastReadyIdentity != null &&
          !publicRoutes.contains(state.uri.path) &&
          requiredCapabilitiesForRoute(state.uri.path) != null) {
        return null;
      }
      final destination = roleRedirect.takeDestination(auth);
      if (destination != null && destination != state.uri.toString()) {
        return destination;
      }
      return redirectForAuthState(state.uri.toString(), auth);
    },
    routes: [
      ...authRoutes,
      ShellRoute(
        builder: (context, state, child) =>
            _SettingsOnboardingCompatibilityShell(
              location: state.uri.path,
              child: child,
            ),
        routes: signedInSettingsCompatibilityRoutes.toList(growable: false),
      ),
      ...publicOnboardingRoutes.where(
        (route) =>
            route is! GoRoute ||
            !const {
              '/language-selection',
              '/theme-selection',
            }.contains(route.path),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            HorusRouterShell(location: state.uri.path, child: child),
        routes: shellRoutes,
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _SettingsOnboardingCompatibilityShell extends ConsumerWidget {
  const _SettingsOnboardingCompatibilityShell({
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(authControllerProvider).isReady) return child;
    return HorusRouterShell(location: location, child: child);
  }
}
