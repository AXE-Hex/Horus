import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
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

class GradesScreen extends HookConsumerWidget {
  const GradesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(studentGradesProvider);
    final selectedSemester = useState(0);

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
          if (records.isEmpty) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  title: Text(t.academic.academic_results),
                ),
                SliverFillRemaining(
                  child: HorusEmptyState(
                    icon: LucideIcons.graduationCap,
                    title: t.academic.no_data,
                  ),
                ),
              ],
            );
          }

          final semesters = records
              .map((grade) => grade.semester)
              .toSet()
              .toList();
          if (selectedSemester.value >= semesters.length) {
            selectedSemester.value = 0;
          }
          final current = records.indexed
              .where(
                (entry) =>
                    entry.$2.semester == semesters[selectedSemester.value],
              )
              .map((entry) => legacyGradeView(entry.$2, entry.$1))
              .toList();
          final summary = AcademicSummary.fromGrades(records);
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                leading: IconButton(
                  tooltip: t.shared.back,
                  onPressed: () => context.backToHorus(),
                  icon: const Icon(LucideIcons.arrowLeft),
                ),
                title: Text(t.academic.academic_results),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 0),
                sliver: SliverToBoxAdapter(
                  child: AppCard(
                    variant: AppCardVariant.academic,
                    child: Wrap(
                      spacing: 32,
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
                        _SummaryValue(label: t.academic.rank, value: '—'),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 24, 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (index, semester) in semesters.indexed)
                        ChoiceChip(
                          label: Text(semester),
                          selected: selectedSemester.value == index,
                          onSelected: (_) => selectedSemester.value = index,
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 32),
                sliver: SliverList.builder(
                  itemCount: current.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _GradeCard(grade: current[index]),
                  ),
                ),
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
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.textTheme.headlineSmall),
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

class _GradeCard extends StatelessWidget {
  const _GradeCard({required this.grade});

  final Map<String, dynamic> grade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = grade['color'] as Color;
    final score = grade['score'] as double?;
    final points = grade['points'] as double?;
    final credits = grade['credits'] as int?;
    final progress = score == null ? null : (score / 100).clamp(0.0, 1.0);

    return AppCard(
      variant: AppCardVariant.academic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(grade['icon'] as IconData, color: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      grade['name'] as String,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      grade['code'] as String,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                grade['grade'] as String,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                score == null ? '—' : '$score%',
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _GradeDetail(
                label: t.academic.points,
                value: points?.toStringAsFixed(1) ?? '—',
              ),
              _GradeDetail(
                label: t.academic.credits,
                value: credits?.toString() ?? '—',
              ),
              _GradeDetail(
                label: t.academic.score,
                value: score == null ? '—' : '$score/100',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GradeDetail extends StatelessWidget {
  const _GradeDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        Text(value, style: theme.textTheme.titleSmall),
      ],
    );
  }
}
