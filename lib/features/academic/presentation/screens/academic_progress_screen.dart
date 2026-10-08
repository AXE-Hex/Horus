import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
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
    final theme = Theme.of(context);

    return HorusPageScaffold(
      maxContentWidth: 960,
      applyPagePadding: false,
      body: summaryAsync.when(
        loading: () => const HorusLoadingState(),
        error: (error, stackTrace) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(academicSummaryProvider),
        ),
        data: (summary) => CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              leading: IconButton(
                tooltip: t.shared.back,
                onPressed: () => context.backToHorus(),
                icon: const Icon(LucideIcons.arrowLeft),
              ),
              title: Text(t.academic.academic_progress),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 0),
              sliver: SliverToBoxAdapter(
                child: AppCard(
                  variant: AppCardVariant.academic,
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.graduationCap,
                        color: theme.colorScheme.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              summary.recordedCredits.toString(),
                              style: theme.textTheme.headlineMedium,
                            ),
                            Text(
                              t.academic.completed,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 32),
              sliver: SliverList.list(
                children: [
                  _RequirementRow(title: t.academic.university_requirements),
                  _RequirementRow(title: t.academic.faculty_requirements),
                  _RequirementRow(title: t.academic.major_requirements),
                  _RequirementRow(title: t.academic.electives),
                ],
              ),
            ),
          ],
        ),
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
        child: Row(
          children: [
            Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
            Text(
              '— / —',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
