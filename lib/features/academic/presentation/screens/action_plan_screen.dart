import 'package:horus/features/academic/presentation/providers/action_plan_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/presentation/widgets/recorded_action_plan.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Shows existing recorded plan rows without implying final S2 completion or
/// GPA based progress semantics.
class ActionPlanScreen extends ConsumerWidget {
  const ActionPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final studentId = auth.user?.id;
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.academic.action_plan_title),
        leading: BackButton(onPressed: () => context.backToHorus()),
      ),
      body: auth.isLoading
          ? const HorusLoadingState()
          : !auth.isReady || studentId == null
          ? HorusEmptyState(
              icon: LucideIcons.lockKeyhole,
              title: studentId == null
                  ? t.resource_errors.unauthorized
                  : t.resource_errors.forbidden,
            )
          : ref
                .watch(actionPlanProvider(studentId))
                .when(
                  loading: () => const HorusLoadingState(),
                  error: (_, _) => HorusErrorState(
                    message: t.academic.error,
                    onRetry: () =>
                        ref.invalidate(actionPlanProvider(studentId)),
                  ),
                  data: (records) => records.isEmpty
                      ? HorusEmptyState(
                          icon: LucideIcons.route,
                          title: t.academic.no_data,
                        )
                      : RecordedActionPlan(records: records),
                ),
    );
  }
}
