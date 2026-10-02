import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_section_header.dart';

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

    final body = destination == HorusPrimaryDestination.more
        ? _buildMore(context, auth, sections, strings)
        : ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
            children: [
              for (final section in sections)
                _buildSection(context, auth, section),
            ],
          );

    return HorusPageScaffold(
      appBar: AppBar(title: Text(destination.label(context))),
      maxContentWidth: destination == HorusPrimaryDestination.more
          ? AppLayout.largePageWidth
          : AppLayout.pageWidth,
      body: body,
    );
  }

  Widget _buildMore(
    BuildContext context,
    AuthState auth,
    List<_LandingSection> sections,
    Translations strings,
  ) {
    final profile = auth.profile;
    final avatarUrl = profile?.avatarUrl;
    final identity = HorusCard(
      variant: AppCardVariant.academic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 32,
            foregroundImage: avatarUrl == null || avatarUrl.isEmpty
                ? null
                : NetworkImage(avatarUrl),
            child: avatarUrl == null || avatarUrl.isEmpty
                ? const Icon(Icons.person_outline, size: 30)
                : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            profile?.fullName.trim().isNotEmpty == true
                ? profile!.fullName
                : strings.extracted.user,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            auth.role.displayName(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (canAccessRouteForState('/profile', auth))
            TextButton.icon(
              onPressed: () => context.push('/profile'),
              icon: const Icon(Icons.person_outline),
              label: Text(strings.navigation.view_profile),
            ),
          if (canAccessRouteForState('/digital-id', auth))
            OutlinedButton.icon(
              onPressed: () => context.push('/digital-id'),
              icon: const Icon(Icons.badge_outlined),
              label: Text(strings.navigation.digital_id),
            ),
        ],
      ),
    );

    final navigation = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in sections) _buildSection(context, auth, section),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final children = compact
            ? [identity, const SizedBox(height: AppSpacing.xl), navigation]
            : [
                SizedBox(width: 300, child: identity),
                const SizedBox(width: AppSpacing.xl),
                Expanded(child: navigation),
              ];
        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxxl,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.largePageWidth,
            ),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
          ),
        );
      },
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
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HorusSectionHeader(title: section.title),
          const SizedBox(height: AppSpacing.sm),
          HorusCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var index = 0; index < entries.length; index++) ...[
                  if (index > 0)
                    const Divider(height: 1, indent: AppSpacing.huge),
                  ListTile(
                    leading: Icon(entries[index].icon),
                    title: Text(entries[index].label),
                    trailing: Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? Icons.chevron_left
                          : Icons.chevron_right,
                    ),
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
        strings.settings.change_password,
        '/change-password',
        Icons.key_outlined,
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
