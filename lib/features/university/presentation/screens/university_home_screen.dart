import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_section_header.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';

/// Service-first entry to University workflows. Route guards and backend
/// authorization continue to control each destination independently.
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

    return HorusPageScaffold(
      appBar: AppBar(title: Text(strings.navigation.university)),
      maxContentWidth: AppLayout.pageWidth,
      applyPagePadding: false,
      body: visibleSections.isEmpty
          ? HorusEmptyState(
              icon: Icons.account_balance_outlined,
              title: strings.navigation.destination_unavailable,
            )
          : LayoutBuilder(
              builder: (context, constraints) => ListView.separated(
                padding: AppSpacing.pagePaddingFor(constraints.maxWidth),
                itemCount: visibleSections.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.lg),
                itemBuilder: (context, index) =>
                    _UniversitySectionView(section: visibleSections[index]),
              ),
            ),
    );
  }

  List<_UniversitySection> _sections(Translations strings) => [
    _UniversitySection(strings.navigation.university_academic, [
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
        strings.academic.specialization_projects,
        '/specialization-projects',
        Icons.science_outlined,
      ),
    ]),
    _UniversitySection(strings.navigation.university_academic_records, [
      _UniversityEntry(
        strings.academic.transcript_title,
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
    ]),
    _UniversitySection(strings.navigation.university_finance, [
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
    ]),
    _UniversitySection(strings.navigation.university_directory, [
      _UniversityEntry(
        strings.home.colleges,
        '/colleges-selection',
        Icons.account_balance_outlined,
      ),
    ]),
    _UniversitySection(strings.navigation.university_operations, [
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
    ]),
  ];
}

class _UniversitySection {
  const _UniversitySection(this.title, this.entries);

  final String title;
  final List<_UniversityEntry> entries;

  _UniversitySection withVisibleEntries(bool Function(String route) canOpen) =>
      _UniversitySection(
        title,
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HorusSectionHeader(title: section.title),
      const SizedBox(height: AppSpacing.sm),
      HorusCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var index = 0; index < section.entries.length; index++) ...[
              if (index > 0) const Divider(height: 1, indent: AppSpacing.huge),
              _UniversityServiceRow(entry: section.entries[index]),
            ],
          ],
        ),
      ),
    ],
  );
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
      leading: Icon(entry.icon),
      title: Text(entry.label),
      trailing: Icon(
        Directionality.of(context) == TextDirection.rtl
            ? Icons.chevron_left
            : Icons.chevron_right,
      ),
      onTap: () => context.push(entry.route),
    ),
  );
}
