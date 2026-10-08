import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/academic/presentation/legacy_academic_view_data.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Read-only presentation of the currently recorded grade rows.
/// Final transcript and GPA semantics remain part of S2.
class TranscriptScreen extends HookConsumerWidget {
  const TranscriptScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(studentGradesProvider);

    return HorusPageScaffold(
      maxContentWidth: 960,
      applyPagePadding: false,
      body: recordsAsync.when(
        loading: () => const HorusLoadingState(),
        error: (error, stackTrace) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(studentGradesProvider),
        ),
        data: (records) {
          final semesters = records.map((record) => record.semester).toSet();
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                leading: IconButton(
                  tooltip: t.shared.back,
                  onPressed: () => context.backToHorus(),
                  icon: const Icon(LucideIcons.arrowLeft),
                ),
                title: Text(t.academic.academic_journey),
              ),
              if (records.isEmpty)
                SliverFillRemaining(
                  child: HorusEmptyState(
                    icon: LucideIcons.fileText,
                    title: t.academic.no_data,
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 8),
                  sliver: SliverToBoxAdapter(
                    child: AppCard(
                      variant: AppCardVariant.academic,
                      child: Wrap(
                        spacing: 32,
                        runSpacing: 16,
                        children: [
                          _SummaryValue(
                            label: t.academic.cumulative_gpa,
                            value:
                                AcademicSummary.fromGrades(
                                  records,
                                ).gpa?.toStringAsFixed(2) ??
                                '—',
                          ),
                          _SummaryValue(
                            label: t.academic.credits_1,
                            value: AcademicSummary.fromGrades(
                              records,
                            ).recordedCredits.toString(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                for (final semester in semesters)
                  _SemesterSection(
                    semester: semester,
                    summary: AcademicSummary.fromGrades(
                      records
                          .where((record) => record.semester == semester)
                          .toList(),
                    ),
                    grades: [
                      for (final (index, record) in records.indexed)
                        if (record.semester == semester)
                          legacyGradeView(record, index),
                    ],
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.textTheme.headlineSmall),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SemesterSection extends StatelessWidget {
  const _SemesterSection({
    required this.semester,
    required this.summary,
    required this.grades,
  });

  final String semester;
  final AcademicSummary summary;
  final List<Map<String, dynamic>> grades;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverPadding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 0),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 12),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 20,
                runSpacing: 8,
                children: [
                  Text(semester, style: theme.textTheme.titleLarge),
                  _SemesterMeta(
                    label: t.academic.gpa,
                    value: summary.gpa?.toStringAsFixed(2) ?? '—',
                  ),
                  _SemesterMeta(
                    label: t.academic.credits_1,
                    value: summary.recordedCredits.toString(),
                  ),
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: grades.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 10),
              child: _TranscriptCourseRow(grade: grades[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SemesterMeta extends StatelessWidget {
  const _SemesterMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: theme.textTheme.labelLarge),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _TranscriptCourseRow extends StatelessWidget {
  const _TranscriptCourseRow({required this.grade});

  final Map<String, dynamic> grade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = grade['name'] as String? ?? '—';
    final code = grade['code'] as String? ?? '—';
    final credits = grade['credits'] as int?;
    return AppCard(
      variant: AppCardVariant.standard,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(name, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                grade['grade'] as String? ?? '—',
                style: theme.textTheme.titleMedium,
              ),
              if (credits != null)
                Text(
                  '$credits ${t.academic.credits_1}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
