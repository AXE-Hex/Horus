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

  final shellRoutes = <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => navigationShell,
      restorationScopeId: 'horus-primary-shell',
      branches: horusPrimaryBranches,
    ),
    ...authenticatedOnboardingRoutes,
    ...homeRoutes,
    ...academicRoutes,
    ...enrollmentRoutes,
    ...settingsRoutes,
    ...sharedRoutes,
    ...feedRoutes,
  ];
  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: authNotifier,
    redirect: (context, state) =>
        redirectForAuthState(state.matchedLocation, authNotifier.value),
    routes: [
      ...authRoutes,
      ...publicOnboardingRoutes,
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
