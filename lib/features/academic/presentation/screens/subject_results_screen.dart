import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/legacy_academic_view_data.dart';
import 'package:horus/features/academic/presentation/providers/student_grades_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Recorded results only; component maxima and final S2 semantics are not inferred.
class SubjectResultsScreen extends ConsumerStatefulWidget {
  const SubjectResultsScreen({super.key});

  @override
  ConsumerState<SubjectResultsScreen> createState() =>
      _SubjectResultsScreenState();
}

class _SubjectResultsScreenState extends ConsumerState<SubjectResultsScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) => HorusPageScaffold(
    appBar: AppBar(
      title: Text(t.academic.results_analysis),
      leading: BackButton(onPressed: () => context.backToHorus()),
    ),
    body: ref
        .watch(studentGradesProvider)
        .when(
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
            final selected = records.firstWhere(
              (record) => record.id == _selectedId,
              orElse: () => records.first,
            );
            return ListView(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final record in records)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            key: ValueKey('subject-${record.id}'),
                            label: Text(
                              '${record.course?.code ?? record.courseId} · ${record.semester}',
                            ),
                            selected: selected.id == record.id,
                            showCheckmark: false,
                            selectedColor: AppColors.gold500,
                            labelStyle: TextStyle(
                              color: selected.id == record.id
                                  ? AppColors.navy900
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedId = record.id),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
                _RecordedSubjectDetail(record: selected),
              ],
            );
          },
        ),
  );
}

class _RecordedSubjectDetail extends StatelessWidget {
  const _RecordedSubjectDetail({required this.record});
  final GradeRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final view = legacyGradeView(record, 0);
    final summary = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.bookOpen, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(view['name'] as String, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '${view['code']} · ${record.semester}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          Wrap(
            spacing: 28,
            runSpacing: 16,
            children: [
              _RecordedValue(
                label: t.extracted.grade,
                value: record.gradeLetter ?? '—',
              ),
              _RecordedValue(
                label: t.academic.points,
                value: record.gpaPoints?.toString() ?? '—',
              ),
              _RecordedValue(
                label: t.academic.credits_1,
                value: record.course?.creditHours?.toString() ?? '—',
              ),
              _RecordedValue(
                label: t.extracted.total,
                value: record.total == null ? '—' : '${record.total}%',
              ),
            ],
          ),
          if (record.total case final total?) ...[
            const SizedBox(height: AppSpacing.sectionSpacing),
            LinearProgressIndicator(
              value: (total / 100).clamp(0, 1),
              minHeight: 4,
              color: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.surfaceContainerHigh,
              semanticsLabel: t.extracted.total,
              semanticsValue: '$total%',
            ),
          ],
        ],
      ),
    );
    final breakdown = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.academic.performance_distribution,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        for (final component in [
          (t.academic.coursework, record.coursework),
          (t.academic.midterm_exam, record.midterm),
          (t.academic.practical_project, record.practical),
          (t.academic.final_exam, record.finalExam),
        ]) ...[
          AppCard(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 20,
              runSpacing: AppSpacing.itemSpacing,
              children: [
                Text(component.$1, style: theme.textTheme.titleMedium),
                Text(
                  component.$2?.toString() ?? '—',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= 1000 &&
              MediaQuery.textScalerOf(context).scale(16) <= 24
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: summary),
                const SizedBox(width: 20),
                Expanded(child: breakdown),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                summary,
                const SizedBox(height: AppSpacing.sectionSpacing),
                breakdown,
              ],
            ),
    );
  }
}

class _RecordedValue extends StatelessWidget {
  const _RecordedValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      Text(label, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}
