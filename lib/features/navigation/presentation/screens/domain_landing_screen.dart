import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';

class DomainLandingScreen extends ConsumerWidget {
  const DomainLandingScreen({super.key, required this.destination});

  final HorusPrimaryDestination destination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final strings = context.t;
    final sections = switch (destination) {
      HorusPrimaryDestination.university => _universitySections(strings),
      HorusPrimaryDestination.more => _moreSections(strings),
      _ => const <_LandingSection>[],
    };

    return HorusPageScaffold(
      appBar: AppBar(title: Text(destination.label(context))),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
        children: [
          for (final section in sections) _buildSection(context, auth, section),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    AuthState auth,
    _LandingSection section,
  ) {
    final entries = section.entries
        .where((entry) => canAccessRouteForState(entry.route, auth))
        .toList(growable: false);
    if (entries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: Text(
              section.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var index = 0; index < entries.length; index++) ...[
                  if (index > 0) const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: Icon(entries[index].icon),
                    title: Text(entries[index].label),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(entries[index].route),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<_LandingSection> _universitySections(Translations strings) => [
    _LandingSection(strings.navigation.university_academic, [
      _LandingEntry(
        strings.registration.title,
        '/registration',
        Icons.how_to_reg_outlined,
      ),
      _LandingEntry(
        strings.academic.transcript_title,
        '/transcript',
        Icons.receipt_long_outlined,
      ),
      _LandingEntry(
        strings.academic.academic_progress,
        '/progress',
        Icons.trending_up_outlined,
      ),
      _LandingEntry(
        strings.schedule.title,
        '/schedule',
        Icons.calendar_month_outlined,
      ),
      _LandingEntry(
        strings.exam_schedule.title,
        '/exam-schedule',
        Icons.event_note_outlined,
      ),
      _LandingEntry(
        strings.academic.grades_title,
        '/grades',
        Icons.grade_outlined,
      ),
      _LandingEntry(
        strings.academic.action_plan_title,
        '/action-plan',
        Icons.account_tree_outlined,
      ),
      _LandingEntry(
        strings.academic.subject_results_title,
        '/subject-result',
        Icons.analytics_outlined,
      ),
    ]),
    _LandingSection(strings.navigation.university_services, [
      _LandingEntry(
        strings.home.colleges,
        '/colleges-selection',
        Icons.account_balance_outlined,
      ),
      _LandingEntry(
        strings.invoices.title,
        '/invoices',
        Icons.payments_outlined,
      ),
      _LandingEntry(
        strings.support.title,
        '/support',
        Icons.support_agent_outlined,
      ),
      _LandingEntry(
        strings.academic.specialization_projects,
        '/specialization-projects',
        Icons.science_outlined,
      ),
    ]),
    _LandingSection(strings.navigation.university_operations, [
      _LandingEntry(
        strings.extracted.manage_schedules,
        '/schedule-builder',
        Icons.calendar_month_outlined,
      ),
      _LandingEntry(
        strings.academic.registration_requests,
        '/advisor-approval',
        Icons.fact_check_outlined,
      ),
      _LandingEntry(
        strings.navigation.advisor_assignments,
        '/dean-assignment',
        Icons.groups_outlined,
      ),
    ]),
  ];

  List<_LandingSection> _moreSections(Translations strings) => [
    _LandingSection(strings.navigation.profile_identity, [
      _LandingEntry(
        strings.navigation.view_profile,
        '/profile',
        Icons.person_outline,
      ),
      _LandingEntry(
        strings.navigation.digital_id,
        '/digital-id',
        Icons.badge_outlined,
      ),
    ]),
    _LandingSection(strings.navigation.profile_settings, [
      _LandingEntry(strings.settings.title, '/settings', Icons.tune_outlined),
      _LandingEntry(
        strings.security.title,
        '/biometrics',
        Icons.security_outlined,
      ),
      _LandingEntry(
        strings.security.sessions,
        '/sessions',
        Icons.devices_outlined,
      ),
      _LandingEntry(
        strings.notifications.title,
        '/notifications',
        Icons.notifications_outlined,
      ),
    ]),
    _LandingSection(strings.navigation.profile_help, [
      _LandingEntry(
        strings.support.title,
        '/support',
        Icons.support_agent_outlined,
      ),
      _LandingEntry(
        strings.tutorials.title,
        '/tutorials',
        Icons.menu_book_outlined,
      ),
      _LandingEntry(strings.settings.about_app, '/about', Icons.info_outline),
      _LandingEntry(
        strings.settings.tiles.privacy_policy,
        '/privacy-policy',
        Icons.privacy_tip_outlined,
      ),
    ]),
  ];
}

class _LandingSection {
  const _LandingSection(this.title, this.entries);

  final String title;
  final List<_LandingEntry> entries;
}

class _LandingEntry {
  const _LandingEntry(this.label, this.route, this.icon);

  final String label;
  final String route;
  final IconData icon;
}
