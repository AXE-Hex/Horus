import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/router/route_guard.dart';

/// Only current, payload-free app destinations can be notification actions.
String? permittedNotificationAction(String? value, AuthState auth) {
  const destinations = {
    '/feed',
    '/conversations',
    '/courses',
    '/university',
    '/more',
    '/profile',
    '/settings',
    '/sessions',
    '/notifications',
    '/support',
    '/grades',
    '/transcript',
    '/progress',
    '/attendance',
    '/schedule',
    '/exam-schedule',
    '/registration',
    '/advisor-approval',
    '/dean-assignment',
    '/payment',
    '/invoices',
    '/digital-id',
    '/forums',
  };
  final path = value?.trim();
  if (path == null || !destinations.contains(path) || !auth.isReady) {
    return null;
  }
  return canAccessRouteForState(path, auth) ? path : null;
}
