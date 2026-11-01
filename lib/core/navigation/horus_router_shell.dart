import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/navigation/route_domain_map.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';

/// Router-aware application shell shared by primary branches and legacy routes.
class HorusRouterShell extends ConsumerWidget {
  const HorusRouterShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    // Do not build protected route content from a stale/partial identity while
    // preserving the current navigation location for state restoration.
    if (auth.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final shell = child is StatefulNavigationShell
        ? child as StatefulNavigationShell
        : null;
    final routeDestination = primaryDestinationForLocation(location);
    final selected =
        routeDestination ??
        (shell == null
            ? HorusPrimaryDestination.feed
            : HorusPrimaryDestination.values[shell.currentIndex]);

    return HorusAppShell.primary(
      workspace: child,
      selectedDestination: selected,
      navigationLabel: context.t.navigation.app_navigation,
      onPrimaryDestinationSelected: (destination) {
        if (destination == selected) {
          if (shell != null) {
            shell.goBranch(destination.index, initialLocation: true);
          } else {
            context.go(destination.location);
          }
          return;
        }

        if (!canAccessRouteForState(destination.location, auth)) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(
              content: Text(context.t.navigation.destination_unavailable),
            ),
          );
          return;
        }
        if (shell != null) {
          shell.goBranch(destination.index);
        } else {
          context.go(destination.location);
        }
      },
    );
  }
}
