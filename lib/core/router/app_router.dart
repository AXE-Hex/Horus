import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/navigation/horus_router_shell.dart';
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
import 'package:horus/features/settings/presentation/widgets/profile_more_workspace_shell.dart';

const _profileMoreRoutePaths = {
  '/about',
  '/biometrics',
  '/change-password',
  '/digital-id',
  '/notifications',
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
  final authNotifier = ValueNotifier<AuthState>(
    ref.read(authControllerProvider),
  );

  ref.listen<AuthState>(authControllerProvider, (_, next) {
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
            route is! GoRoute || !publicOnboardingPaths.contains(route.path),
      )
      .toList(growable: false);

  final profileMoreRoutes = <RouteBase>[
    ..._routesForPaths(settingsRoutes, _profileMoreRoutePaths),
    ..._routesForPaths(sharedRoutes, _profileMoreRoutePaths),
    ..._routesForPaths(homeRoutes, _profileMoreRoutePaths),
    ..._routesForPaths(academicRoutes, _profileMoreRoutePaths),
  ];

  final shellRoutes = <RouteBase>[
    StatefulShellRoute.indexedStack(
      pageBuilder: (context, state, navigationShell) => MaterialPage<void>(
        restorationId: 'horus-primary-shell-page',
        child: navigationShell,
      ),
      restorationScopeId: 'horus-primary-shell',
      branches: horusPrimaryBranches,
    ),
    ...authenticatedOnboardingRoutes,
    ShellRoute(
      restorationScopeId: 'horus-profile-more-shell',
      pageBuilder: (context, state, child) => MaterialPage<void>(
        restorationId: 'horus-profile-more-page',
        child: ProfileMoreWorkspaceShell(
          location: state.uri.path,
          child: child,
        ),
      ),
      routes: profileMoreRoutes,
    ),
    ..._routesOutsidePaths(homeRoutes, _profileMoreRoutePaths),
    ..._routesOutsidePaths(academicRoutes, _profileMoreRoutePaths),
    ...enrollmentRoutes,
    ..._routesOutsidePaths(settingsRoutes, _profileMoreRoutePaths),
    ..._routesOutsidePaths(sharedRoutes, _profileMoreRoutePaths),
    ...feedRoutes,
  ];
  final signedInSettingsCompatibilityRoutes = onboardingRoutes.where(
    (route) =>
        route is GoRoute &&
        const {'/language-selection', '/theme-selection'}.contains(route.path),
  );
  final router = GoRouter(
    restorationScopeId: 'horus-router',
    initialLocation: '/splash',
    refreshListenable: authNotifier,
    redirect: (context, state) =>
        redirectForAuthState(state.matchedLocation, authNotifier.value),
    routes: [
      ...authRoutes,
      ShellRoute(
        restorationScopeId: 'horus-settings-onboarding-shell',
        pageBuilder: (context, state, child) => MaterialPage<void>(
          restorationId: 'horus-settings-onboarding-page',
          child: _SettingsOnboardingCompatibilityShell(
            location: state.uri.path,
            child: child,
          ),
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
        restorationScopeId: 'horus-authenticated-shell',
        pageBuilder: (context, state, child) => MaterialPage<void>(
          restorationId: 'horus-authenticated-shell-page',
          child: HorusRouterShell(location: state.uri.path, child: child),
        ),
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
