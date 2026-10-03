import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

final actionPlanProvider =
    FutureProvider.family<List<ActionPlanItemRecord>, String>((ref, studentId) {
      return ref.read(academicRepositoryProvider).getActionPlan(studentId);
    });

/// Shows existing recorded plan rows without implying final S2 completion or
/// GPA based progress semantics.
class ActionPlanScreen extends ConsumerWidget {
  const ActionPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentId = ref.watch(authControllerProvider).user?.id;
    if (studentId == null) {
      return HorusPageScaffold(
        body: HorusEmptyState(
          icon: LucideIcons.lockKeyhole,
          title: t.academic.error,
        ),
      );
    }

    final planAsync = ref.watch(actionPlanProvider(studentId));
    return HorusPageScaffold(
      maxContentWidth: 960,
      applyPagePadding: false,
      body: planAsync.when(
        loading: () => const HorusLoadingState(),
        error: (error, stackTrace) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(actionPlanProvider(studentId)),
        ),
        data: (records) {
          final totalTasks = records.length;
          final completedTasks = records
              .where((record) => record.status == ActionPlanStatus.passed)
              .length;
          final overallProgress = totalTasks > 0
              ? completedTasks / totalTasks
              : 0.0;
          final progressPercentage = (overallProgress * 100).toInt();
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                leading: IconButton(
                  tooltip: t.shared.back,
                  onPressed: () => context.backToHorus(),
                  icon: const Icon(LucideIcons.arrowLeft),
                ),
                title: Text(t.academic.action_plan),
              ),
              if (records.isEmpty)
                SliverFillRemaining(
                  child: HorusEmptyState(
                    icon: LucideIcons.route,
                    title: t.academic.no_data,
                    subtitle: t.shared.coming_soon,
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      24,
                      24,
                      24,
                      8,
                    ),
                    child: _LegacyProgressSummary(
                      percentage: progressPercentage,
                      progress: overallProgress,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 32),
                  sliver: SliverList.builder(
                    itemCount: records.length,
                    itemBuilder: (context, index) {
                      final record = records[index];
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: 10),
                        child: _ActionPlanRow(record: record),
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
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
  const _ActionPlanRow({required this.record});

  final ActionPlanItemRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title =
        record.courseName ?? record.notes ?? t.academic.foundational_skills;
    final yearLabel = switch (record.year) {
      1 => t.academic.year_1,
      2 => t.academic.year_2,
      3 => t.academic.year_3,
      4 => t.academic.year_4,
      _ => '${t.enrollment.academic_year} ${record.year}',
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
                Text(yearLabel, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '$title · ${record.semester}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(record.year.toString(), style: theme.textTheme.labelLarge),
          if (record.gradeLetter != null) ...[
            const SizedBox(width: 12),
            Text(record.gradeLetter!, style: theme.textTheme.titleMedium),
          ],
        ],
      ),
    );
  }
}
