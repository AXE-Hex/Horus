import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/presentation/providers/academic_summary_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/features/academic/presentation/legacy_academic_view_data.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/utils/content_direction.dart';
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
    final selectedSemester = useState<String?>(null);
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.transcript.title),
        leading: BackButton(onPressed: () => context.backToHorus()),
      ),
      body: recordsAsync.when(
        loading: () => const HorusLoadingState(),
        error: (_, _) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(studentGradesProvider),
        ),
        data: (records) {
          if (records.isEmpty) {
            return HorusEmptyState(
              icon: LucideIcons.fileText,
              title: t.academic.no_data,
            );
          }
          final semesters = records.map((record) => record.semester).toSet();
          final selected = semesters.contains(selectedSemester.value)
              ? selectedSemester.value
              : null;
          final summary = AcademicSummary.fromGrades(records);
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: AppCard(
                  child: Wrap(
                    spacing: 40,
                    runSpacing: 16,
                    children: [
                      _SummaryValue(
                        label: t.academic.cumulative_gpa,
                        value: summary.gpa?.toStringAsFixed(2) ?? '—',
                      ),
                      _SummaryValue(
                        label: t.academic.credits_1,
                        value: summary.recordedCredits.toString(),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                sliver: SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final semester in [null, ...semesters])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              key: ValueKey('transcript-semester-$semester'),
                              label: Text(semester ?? t.academic.all),
                              selected: selected == semester,
                              showCheckmark: false,
                              selectedColor: AppColors.gold500,
                              labelStyle: TextStyle(
                                color: selected == semester
                                    ? AppColors.navy900
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                              onSelected: (_) =>
                                  selectedSemester.value = semester,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              for (final semester in semesters)
                if (selected == null || selected == semester)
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
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.sectionSpacing),
              ),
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
      width: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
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
      padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 16),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 12),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 20,
                runSpacing: AppSpacing.itemSpacing,
                children: [
                  Text(semester, style: theme.textTheme.titleMedium),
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
    final gradeLabel = grade['grade'] as String? ?? '—';
    final credits = grade['credits'] as int?;
    return AppCard(
      variant: AppCardVariant.standard,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final identity = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                LucideIcons.bookOpen,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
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
            ],
          );
          final recorded = Wrap(
            spacing: 16,
            runSpacing: AppSpacing.itemSpacing,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                gradeLabel,
                textDirection: contentDirection(
                  gradeLabel,
                  Directionality.of(context),
                ),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              if (credits != null)
                Text(
                  '$credits ${t.academic.credits_1}',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          );
          if (constraints.maxWidth < 500 ||
              MediaQuery.textScalerOf(context).scale(16) > 24) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [identity, const SizedBox(height: 12), recorded],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: identity),
              const SizedBox(width: 20),
              recorded,
            ],
          );
        },
      ),
    );
  }
}
