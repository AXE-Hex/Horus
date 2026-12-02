import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/presentation/providers/academic_summary_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AcademicProgressScreen extends ConsumerWidget {
  const AcademicProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(academicSummaryProvider);
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.academic.academic_progress),
        leading: BackButton(onPressed: () => context.backToHorus()),
      ),
      body: summaryAsync.when(
        loading: () => const HorusLoadingState(),
        error: (_, _) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(academicSummaryProvider),
        ),
        data: (summary) => ListView(
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    LucideIcons.graduationCap,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: AppSpacing.fieldSpacing),
                  Wrap(
                    spacing: 40,
                    runSpacing: 20,
                    children: [
                      _ProgressValue(
                        label: t.academic.credits_1,
                        value: summary.recordedCredits.toString(),
                      ),
                      _ProgressValue(
                        label: t.academic.cumulative_gpa,
                        value: summary.gpa?.toStringAsFixed(2) ?? '—',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionSpacing),
            _RequirementRow(title: t.academic.university_requirements),
            _RequirementRow(title: t.academic.faculty_requirements),
            _RequirementRow(title: t.academic.major_requirements),
            _RequirementRow(title: t.academic.electives),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _ProgressValue extends StatelessWidget {
  const _ProgressValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        variant: AppCardVariant.standard,
        child: LayoutBuilder(
          builder: (context, constraints) => Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 20,
            runSpacing: 10,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: Text(title, style: theme.textTheme.titleSmall),
              ),
              Text(
                '— / —',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
