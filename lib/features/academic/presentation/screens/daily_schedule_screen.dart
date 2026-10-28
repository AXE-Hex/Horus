import 'package:horus/features/academic/presentation/providers/student_schedule_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/presentation/widgets/horus_schedule_view.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

class DailyScheduleScreen extends ConsumerWidget {
  const DailyScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(studentScheduleProvider);
    return HorusPageScaffold(
      applyPagePadding: false,
      body: schedule.when(
        skipLoadingOnReload: false,
        skipLoadingOnRefresh: false,
        loading: () => const HorusLoadingState(),
        error: (_, _) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(studentScheduleProvider),
        ),
        data: (meetings) => HorusScheduleView(
          meetings: meetings,
          onOpenCourse: (courseId) =>
              context.push('/courses/${Uri.encodeComponent(courseId)}'),
        ),
      ),
    );
  }
}
