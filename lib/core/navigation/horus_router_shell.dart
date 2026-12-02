import 'package:horus/features/messaging/presentation/widgets/chat_presence_activity.dart';
import 'package:horus/features/messaging/presentation/providers/chat_outbox_provider.dart';
import 'package:horus/shared/layout/horus_sidebar_account.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/navigation/route_domain_map.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';
import 'package:horus/shared/layout/horus_top_bar.dart';
import 'package:horus/shared/layout/horus_navigation.dart';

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
    ref.watch(chatOutboxProvider);
    // Keep a compact conversation focused on its messages and composer.
    // Router redirects and provider/backend authorization remain unchanged.
    final window = MediaQuery.sizeOf(context);
    final compactChat =
        window.width < 600 || (window.width < 900 && window.height < 500);
    if (compactChat && RegExp(r'^/conversations/[^/]+$').hasMatch(location)) {
      return _AuthorizationBoundary(pending: auth.isLoading, child: child);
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

    return _AuthorizationBoundary(
      pending: auth.isLoading,
      child: HorusAppShell.primary(
        key: ValueKey(auth.user?.id),
        workspace: child,
        visiblePrimaryDestinations: [
          for (final destination in primaryNavigationOrder)
            if (destination != HorusPrimaryDestination.messages ||
                auth.hasPermission(RolePermission.accessMessaging))
              destination,
        ],
        dashboardDestinations: dashboardDestinations(auth),
        currentRoute: location,
        onDashboardSelected: (route) {
          if (canAccessRouteForState(route, ref.read(authControllerProvider))) {
            context.push(route);
          }
        },
        profileBuilder: (expanded) => HorusSidebarAccount(
          expanded: expanded,
          selected: location == '/profile',
          onNavigate: (route) {
            if (canAccessRouteForState(
              route,
              ref.read(authControllerProvider),
            )) {
              context.go(route);
            }
          },
        ),
        compactDestinations: mobileDestinations(auth),
        compactSelectedRoute: mobileParentLocation(location),
        onCompactDestinationSelected: (route) {
          if (!canAccessRouteForState(
            route,
            ref.read(authControllerProvider),
          )) {
            return;
          }
          final target = primaryDestinationForLocation(route);
          if (shell != null && target != null && target.location == route) {
            shell.goBranch(
              target.index,
              initialLocation: mobileParentLocation(location) == route,
            );
          } else {
            context.go(route);
          }
        },
        utilityDestinations: [
          ...serviceDestinations(
            auth,
          ).where((item) => item.route == '/schedule'),
          ...accountDestinations(
            auth,
          ).where((item) => item.route == '/settings'),
          ...accountDestinations(
            auth,
          ).where((item) => item.route == '/profile'),
        ],
        utilitySelectedRoute: switch (location) {
          '/digital-id' => '/profile',
          '/sessions' ||
          '/biometrics' ||
          '/change-password' ||
          '/support' ||
          '/about' ||
          '/privacy-policy' => '/settings',
          _ => location,
        },
        onUtilitySelected: (route) {
          if (canAccessRouteForState(route, ref.read(authControllerProvider))) {
            context.go(route);
          }
        },
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(
            MediaQuery.sizeOf(context).width >= 900 ? 88 : 56,
          ),
          child: HorusTopBar(
            section: selected.label(context),
            showCreateAction: location != '/feed',
            onNavigate: (route) {
              if (route.isEmpty) return;
              final target = primaryDestinationForLocation(route);
              if (target != null && route == target.location && shell != null) {
                shell.goBranch(
                  target.index,
                  initialLocation: selected == target,
                );
              } else if (target != selected) {
                context.go(route);
              } else {
                context.push(route);
              }
            },
          ),
        ),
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
      ),
    );
  }
}

/// Never expose cached protected content or allow keyboard actions during refresh.
class _AuthorizationBoundary extends StatelessWidget {
  const _AuthorizationBoundary({required this.pending, required this.child});
  final bool pending;
  final Widget child;
  @override
  Widget build(BuildContext context) => ChatPresenceActivity(
    child: Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: pending,
          child: Offstage(offstage: pending, child: child),
        ),
        if (pending)
          Positioned.fill(
            child: Material(
              key: const ValueKey('horus-authorization-pending'),
              color: Theme.of(context).colorScheme.surface,
              child: Center(
                child: Semantics(
                  label: t.shared.loading,
                  child: const CircularProgressIndicator(),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
