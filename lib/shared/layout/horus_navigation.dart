import 'package:flutter/material.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/navigation/route_domain_map.dart';
import 'package:horus/core/router/route_guard.dart';
import 'horus_destination.dart';

List<HorusDestination> _authorized(
  List<HorusDestination> items,
  AuthState auth,
) => items.where((item) => canAccessRouteForState(item.route, auth)).toList();

List<HorusDestination> primaryDestinations(AuthState auth) => _authorized([
  for (final destination in primaryNavigationOrder)
    HorusDestination(
      route: destination.location,
      label: destination.labelFromTranslations(t),
      icon: destination.icon,
    ),
], auth);

/// Compact navigation uses routes, independently of stable router branch indices.
List<HorusDestination> mobileDestinations(AuthState auth) => _authorized([
  HorusDestination(
    route: '/feed',
    label: t.home.home,
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
  ),
  HorusDestination(
    route: '/university',
    label: t.navigation.workspace,
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard,
  ),
  HorusDestination(
    route: '/colleges-selection',
    label: t.home.colleges,
    icon: Icons.account_balance_outlined,
    selectedIcon: Icons.account_balance,
  ),
  HorusDestination(
    route: '/settings',
    label: t.settings.title,
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
  ),
], auth);

String mobileParentLocation(String location) =>
    switch (primaryDestinationForLocation(location)) {
      HorusPrimaryDestination.feed => '/feed',
      HorusPrimaryDestination.colleges => '/colleges-selection',
      HorusPrimaryDestination.more => '/settings',
      _ => '/university',
    };

List<HorusDestination> serviceDestinations(AuthState auth) => _authorized([
  HorusDestination(
    route: '/registration',
    label: t.registration.title,
    icon: Icons.how_to_reg_outlined,
  ),
  HorusDestination(
    route: '/schedule',
    label: t.schedule.title,
    icon: Icons.calendar_month_outlined,
  ),
  HorusDestination(
    route: '/exam-schedule',
    label: t.exam_schedule.title,
    icon: Icons.event_note_outlined,
  ),
  HorusDestination(
    route: '/transcript',
    label: t.academic.transcript_title,
    icon: Icons.receipt_long_outlined,
  ),
  HorusDestination(
    route: '/grades',
    label: t.academic.grades_title,
    icon: Icons.grade_outlined,
  ),
  HorusDestination(
    route: '/progress',
    label: t.academic.academic_progress,
    icon: Icons.trending_up_outlined,
  ),
  HorusDestination(
    route: '/invoices',
    label: t.invoices.title,
    icon: Icons.payments_outlined,
  ),
  HorusDestination(
    route: '/payment',
    label: t.payment.title,
    icon: Icons.account_balance_wallet_outlined,
  ),
  HorusDestination(
    route: '/advisor-approval',
    label: t.academic.registration_requests,
    icon: Icons.fact_check_outlined,
  ),
  HorusDestination(
    route: '/dean-assignment',
    label: t.navigation.advisor_assignments,
    icon: Icons.groups_outlined,
  ),
  HorusDestination(
    route: '/schedule-builder',
    label: t.navigation.university_scheduling,
    icon: Icons.edit_calendar_outlined,
  ),
], auth);

List<HorusDestination> accountDestinations(AuthState auth) => _authorized([
  HorusDestination(
    route: '/profile',
    label: t.navigation.view_profile,
    icon: Icons.person_outline,
  ),
  HorusDestination(
    route: '/digital-id',
    label: t.navigation.digital_id,
    icon: Icons.badge_outlined,
  ),
  HorusDestination(
    route: '/settings',
    label: t.settings.title,
    icon: Icons.settings_outlined,
  ),
  HorusDestination(
    route: '/biometrics',
    label: t.students.security,
    icon: Icons.shield_outlined,
  ),
  HorusDestination(
    route: '/sessions',
    label: t.shared.sessions_title,
    icon: Icons.devices_outlined,
  ),
  HorusDestination(
    route: '/support',
    label: t.students.support,
    icon: Icons.support_agent_outlined,
  ),
  HorusDestination(
    route: '/about',
    label: t.extracted.about,
    icon: Icons.info_outline,
  ),
], auth);

/// Existing workspace shortcuts projected into navigation, never new grants.
List<HorusDestination> dashboardDestinations(AuthState auth) {
  final primary = {
    ...primaryDestinations(auth).map((item) => item.route),
    '/schedule',
    '/settings',
    '/profile',
  };
  final seen = <String>{};
  return _authorized([
        ...serviceDestinations(auth),
        HorusDestination(
          route: '/attendance',
          label: t.attendance.title,
          icon: Icons.fact_check_outlined,
        ),
        HorusDestination(
          route: '/specialization-projects',
          label: t.academic.specialization_projects,
          icon: Icons.science_outlined,
        ),
        HorusDestination(
          route: '/action-plan',
          label: t.academic.action_plan_title,
          icon: Icons.account_tree_outlined,
        ),
        HorusDestination(
          route: '/subject-result',
          label: t.academic.subject_results_title,
          icon: Icons.analytics_outlined,
        ),
      ], auth)
      .where((item) => !primary.contains(item.route) && seen.add(item.route))
      .toList(growable: false);
}

/// Workspace shortcut cards remain available when no expanded sidebar owns them.
class DashboardNavigationScope extends InheritedWidget {
  const DashboardNavigationScope({
    super.key,
    required this.inSidebar,
    required super.child,
  });
  final bool inSidebar;
  static bool inSidebarOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<DashboardNavigationScope>()
          ?.inSidebar ??
      false;
  @override
  bool updateShouldNotify(DashboardNavigationScope oldWidget) =>
      oldWidget.inSidebar != inSidebar;
}
