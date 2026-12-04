import 'package:horus/features/academic/presentation/providers/academic_summary_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/presentation/legacy_academic_view_data.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/utils/content_direction.dart';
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
    final selectedSemester = useState<String?>(null);
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.academic.academic_results),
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
              icon: LucideIcons.graduationCap,
              title: t.academic.no_data,
            );
          }
          final semesters = records
              .map((grade) => grade.semester)
              .toSet()
              .toList();
          final selected = semesters.contains(selectedSemester.value)
              ? selectedSemester.value!
              : semesters.first;
          final current = records.indexed
              .where((entry) => entry.$2.semester == selected)
              .map((entry) => legacyGradeView(entry.$2, entry.$1))
              .toList();
          final summary = AcademicSummary.fromGrades(records);
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final values = [
                      (
                        t.academic.cumulative_gpa,
                        summary.gpa?.toStringAsFixed(2) ?? '—',
                      ),
                      (
                        t.academic.credits_1,
                        summary.recordedCredits.toString(),
                      ),
                    ];
                    final textScale =
                        MediaQuery.textScalerOf(context).scale(16) / 16;
                    const gap = AppSpacing.md;
                    final columns = AppLayout.columnsFor(
                      constraints.maxWidth,
                      minimumWidth:
                          AppLayout.minimumCardWidth *
                          textScale.clamp(1.0, 2.0),
                      gap: gap,
                      maximumColumns: values.length,
                    );
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final value in values)
                          SizedBox(
                            width:
                                (constraints.maxWidth - gap * (columns - 1)) /
                                columns,
                            child: AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    value.$2,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                  ),
                                  Text(
                                    value.$1,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                sliver: SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final semester in semesters)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              key: ValueKey('grade-semester-$semester'),
                              label: Text(semester),
                              selected: selected == semester,
                              showCheckmark: false,
                              selectedColor: AppColors.gold500,
                              labelStyle: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: selected == semester
                                        ? AppColors.navy900
                                        : Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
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
              SliverList.builder(
                itemCount: current.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _GradeCard(grade: current[index]),
                ),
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

class _GradeCard extends StatelessWidget {
  const _GradeCard({required this.grade});
  final Map<String, dynamic> grade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final score = grade['score'] as double?;
    final points = grade['points'] as double?;
    final credits = grade['credits'] as int?;
    return AppCard(
      variant: AppCardVariant.academic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final identity = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(LucideIcons.bookOpen, color: theme.colorScheme.primary),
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
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              );
              final gradeLabel = grade['grade'] as String;
              final letter = Text(
                gradeLabel,
                textDirection: contentDirection(
                  gradeLabel,
                  Directionality.of(context),
                ),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              );
              if (constraints.maxWidth < 500 ||
                  MediaQuery.textScalerOf(context).scale(16) > 24) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    identity,
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: letter,
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: identity),
                  const SizedBox(width: AppSpacing.gridSpacing),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: letter,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
          Wrap(
            spacing: 32,
            runSpacing: AppSpacing.gridSpacing,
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
          if (score != null) ...[
            const SizedBox(height: AppSpacing.fieldSpacing),
            LinearProgressIndicator(
              value: (score / 100).clamp(0.0, 1.0),
              semanticsLabel: t.academic.score,
              semanticsValue: '$score%',
              minHeight: 4,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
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
