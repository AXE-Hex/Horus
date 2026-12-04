import 'package:horus/shared/layout/horus_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/navigation/horus_primary_destination.dart';
import 'package:horus/core/navigation/route_domain_map.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_feature_banner.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/utils/directional_icons.dart';
import 'package:horus/features/university/presentation/widgets/workspace_today_summary.dart';

/// Directory, personal services and authorized operations share the University
/// domain while retaining their independent route and backend authorization.
class UniversityHomeScreen extends ConsumerWidget {
  const UniversityHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final strings = context.t;
    final sections = _sections(strings);
    final visibleSections = [
      for (final section in sections)
        section.withVisibleEntries(
          (route) => canAccessRouteForState(route, auth),
        ),
    ].where((section) => section.entries.isNotEmpty).toList(growable: false);

    final sectionsInWorkspace = visibleSections
        .where(
          (section) => section.title != strings.navigation.university_directory,
        )
        .toList(growable: false);
    if (sectionsInWorkspace.isEmpty) {
      return HorusPageScaffold(
        appBar: AppBar(title: Text(strings.navigation.workspace)),
        body: HorusEmptyState(
          icon: Icons.account_balance_outlined,
          title: strings.navigation.destination_unavailable,
        ),
      );
    }
    final showTodaySummary =
        auth.isReady &&
        auth.profile!.roles.any((role) => role.isStudent) &&
        canAccessRouteForState('/schedule', auth);
    return HorusPageScaffold(
      appBar: AppBar(title: Text(strings.navigation.workspace)),
      maxContentWidth: double.infinity,
      applyPagePadding: false,
      body: _UniversityWorkspace(
        key: const ValueKey('university-workspace'),
        sections: sectionsInWorkspace,
        showTodaySummary: showTodaySummary,
      ),
    );
  }

  List<_UniversitySection> _sections(Translations strings) =>
      [
        _UniversitySection(
          strings.navigation.university_academic,
          Icons.school_outlined,
          [
            _UniversityEntry(
              strings.navigation.courses,
              '/courses',
              Icons.menu_book_outlined,
            ),
            _UniversityEntry(
              strings.navigation.messages,
              '/conversations',
              Icons.forum_outlined,
            ),
            _UniversityEntry(
              strings.registration.title,
              '/registration',
              Icons.how_to_reg_outlined,
            ),
            _UniversityEntry(
              strings.schedule.title,
              '/schedule',
              Icons.calendar_month_outlined,
            ),
            _UniversityEntry(
              strings.exam_schedule.title,
              '/exam-schedule',
              Icons.event_note_outlined,
            ),
            _UniversityEntry(
              strings.attendance.title,
              '/attendance',
              Icons.fact_check_outlined,
            ),
            _UniversityEntry(
              strings.academic.specialization_projects,
              '/specialization-projects',
              Icons.science_outlined,
            ),
          ],
        ),
        _UniversitySection(
          strings.navigation.university_academic_records,
          Icons.analytics_outlined,
          [
            _UniversityEntry(
              strings.transcript.title,
              '/transcript',
              Icons.receipt_long_outlined,
            ),
            _UniversityEntry(
              strings.academic.grades_title,
              '/grades',
              Icons.grade_outlined,
            ),
            _UniversityEntry(
              strings.academic.academic_progress,
              '/progress',
              Icons.trending_up_outlined,
            ),
            _UniversityEntry(
              strings.academic.action_plan_title,
              '/action-plan',
              Icons.account_tree_outlined,
            ),
            _UniversityEntry(
              strings.academic.subject_results_title,
              '/subject-result',
              Icons.analytics_outlined,
            ),
          ],
        ),
        _UniversitySection(
          strings.navigation.university_finance,
          Icons.account_balance_wallet_outlined,
          [
            _UniversityEntry(
              strings.invoices.title,
              '/invoices',
              Icons.payments_outlined,
            ),
            _UniversityEntry(
              strings.payment.title,
              '/payment',
              Icons.account_balance_wallet_outlined,
            ),
          ],
        ),
        _UniversitySection(
          strings.navigation.university_directory,
          Icons.account_balance_outlined,
          [
            _UniversityEntry(
              strings.home.colleges,
              '/colleges-selection',
              Icons.account_balance_outlined,
            ),
          ],
        ),
        _UniversitySection(
          strings.navigation.university_operations,
          Icons.admin_panel_settings_outlined,
          [
            _UniversityEntry(
              strings.navigation.university_scheduling,
              '/schedule-builder',
              Icons.calendar_month_outlined,
            ),
            _UniversityEntry(
              strings.academic.registration_requests,
              '/advisor-approval',
              Icons.fact_check_outlined,
            ),
            _UniversityEntry(
              strings.navigation.advisor_assignments,
              '/dean-assignment',
              Icons.groups_outlined,
            ),
          ],
        ),
      ];
}

class _UniversitySection {
  const _UniversitySection(this.title, this.icon, this.entries);

  final String title;
  final IconData icon;
  final List<_UniversityEntry> entries;

  _UniversitySection withVisibleEntries(bool Function(String route) canOpen) =>
      _UniversitySection(
        title,
        icon,
        entries.where((entry) => canOpen(entry.route)).toList(growable: false),
      );
}

class _UniversityEntry {
  const _UniversityEntry(this.label, this.route, this.icon);

  final String label;
  final String route;
  final IconData icon;
}

class _UniversitySectionView extends StatelessWidget {
  const _UniversitySectionView({required this.section});

  final _UniversitySection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return HorusCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Icon(section.icon, color: theme.colorScheme.primary, size: 22),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      section.title,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (var index = 0; index < section.entries.length; index++) ...[
            if (index > 0) const Divider(height: 1, indent: AppSpacing.huge),
            _UniversityServiceRow(entry: section.entries[index]),
          ],
        ],
      ),
    );
  }
}

class _UniversityServiceRow extends StatelessWidget {
  const _UniversityServiceRow({required this.entry});

  final _UniversityEntry entry;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: entry.label,
    child: ListTile(
      key: ValueKey(entry.route),
      minTileHeight: AppLayout.minimumTouchTarget,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(
          entry.icon,
          color: Theme.of(context).colorScheme.onSecondaryContainer,
        ),
      ),
      title: Text(entry.label),
      trailing: Icon(directionalChevron(context, forward: true)),
      onTap: () {
        final target = primaryDestinationForLocation(entry.route);
        final shell = StatefulNavigationShell.maybeOf(context);
        if (shell != null && target?.location == entry.route) {
          shell.goBranch(target!.index);
        } else {
          context.push(entry.route);
        }
      },
    ),
  );
}

class _UniversityWorkspace extends StatelessWidget {
  const _UniversityWorkspace({
    super.key,
    required this.sections,
    required this.showTodaySummary,
  });
  final List<_UniversitySection> sections;
  final bool showTodaySummary;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final servicesInSidebar = DashboardNavigationScope.inSidebarOf(context);
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final padding = EdgeInsets.symmetric(
        horizontal: constraints.maxWidth < 600 ? 12 : 20,
        vertical: 12,
      );
      final contentWidth = constraints.maxWidth - padding.horizontal;
      final columns = AppLayout.columnsFor(
        contentWidth,
        minimumWidth: 340 * scale.clamp(1, 2),
        gap: AppSpacing.xl,
        maximumColumns: 3,
      ).clamp(1, sections.length);
      final sectionWidth =
          (contentWidth - AppSpacing.xl * (columns - 1)) / columns;
      return SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (servicesInSidebar)
              HorusFeatureBanner(
                title: t.glass_ui.my_workspace,
                subtitle: t.navigation.workspaceIntro,
              ),
            if (showTodaySummary) const WorkspaceTodaySummary(),
            if (!servicesInSidebar) ...[
              if (showTodaySummary)
                const SizedBox(height: AppSpacing.sectionSpacing),
              Wrap(
                spacing: AppSpacing.gridSpacing,
                runSpacing: AppSpacing.gridSpacing,
                children: [
                  for (final section in sections)
                    SizedBox(
                      key: section.title == t.navigation.university_operations
                          ? const ValueKey('university-operations')
                          : null,
                      width: sectionWidth,
                      child: _UniversitySectionView(section: section),
                    ),
                ],
              ),
            ],
          ],
        ),
      );
    },
  );
}
