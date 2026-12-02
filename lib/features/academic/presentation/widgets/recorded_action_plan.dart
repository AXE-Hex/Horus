import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/shared/utils/content_direction.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class RecordedActionPlan extends StatelessWidget {
  const RecordedActionPlan({super.key, required this.records, this.onEditNote});

  final List<ActionPlanItemRecord> records;
  final ValueChanged<ActionPlanItemRecord>? onEditNote;

  @override
  Widget build(BuildContext context) {
    final passed = records
        .where((record) => record.status == ActionPlanStatus.passed)
        .length;
    final progress = passed / records.length;
    return ListView.builder(
      itemCount: records.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 16),
            child: _LegacyProgressSummary(
              percentage: (progress * 100).toInt(),
              progress: progress,
            ),
          );
        }
        return Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 10),
          child: _ActionPlanRow(
            record: records[index - 1],
            onEditNote: onEditNote,
          ),
        );
      },
    );
  }
}

class _LegacyProgressSummary extends StatelessWidget {
  const _LegacyProgressSummary({
    required this.percentage,
    required this.progress,
  });

  final int percentage;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      variant: AppCardVariant.academic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  t.academic.overall_progress,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text('$percentage%', style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            semanticsLabel: t.academic.overall_progress,
          ),
        ],
      ),
    );
  }
}

class _ActionPlanRow extends StatelessWidget {
  const _ActionPlanRow({required this.record, this.onEditNote});

  final ActionPlanItemRecord record;
  final ValueChanged<ActionPlanItemRecord>? onEditNote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title =
        (t.$meta.locale.languageCode == 'ar'
            ? record.courseNameAr ?? record.courseName
            : record.courseName ?? record.courseNameAr) ??
        record.notes ??
        t.academic.foundational_skills;
    final yearLabel = switch (record.year) {
      1 => t.academic.year_1,
      2 => t.academic.year_2,
      3 => t.academic.year_3,
      4 => t.academic.year_4,
      _ => '${t.enrollment.academic_year} ${record.year}',
    };
    final status = switch (record.status) {
      ActionPlanStatus.planned => t.action_plan.status.planned,
      ActionPlanStatus.enrolled => t.action_plan.status.enrolled,
      ActionPlanStatus.passed => t.action_plan.status.passed,
      ActionPlanStatus.failed => t.action_plan.status.failed,
      ActionPlanStatus.withdrawn => t.action_plan.status.withdrawn,
      ActionPlanStatus.unknown => t.action_plan.status.unknown,
    };
    final statusIcon = switch (record.status) {
      ActionPlanStatus.passed => LucideIcons.circleCheck,
      ActionPlanStatus.enrolled => LucideIcons.circlePlay,
      _ => LucideIcons.circle,
    };
    final statusColor = switch (record.status) {
      ActionPlanStatus.passed => theme.colorScheme.tertiary,
      ActionPlanStatus.enrolled => theme.colorScheme.primary,
      _ => theme.colorScheme.onSurfaceVariant,
    };
    return AppCard(
      variant: AppCardVariant.academic,
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '$yearLabel · ${record.semester}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(status, style: theme.textTheme.labelMedium),
                if (record.notes case final note? when note != title) ...[
                  const SizedBox(height: 4),
                  Text(
                    note,
                    textDirection: contentDirection(
                      note,
                      Directionality.of(context),
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          if (record.gradeLetter != null) ...[
            const SizedBox(width: 12),
            Text(
              record.gradeLetter!,
              textDirection: contentDirection(
                record.gradeLetter!,
                Directionality.of(context),
              ),
              style: theme.textTheme.titleMedium,
            ),
          ],
          if (onEditNote != null && record.advisorNoteRevision != null)
            IconButton(
              tooltip: t.enrollment.edit_plan_note,
              icon: const Icon(LucideIcons.pencil),
              onPressed: () => onEditNote!(record),
            ),
        ],
      ),
    );
  }
}
