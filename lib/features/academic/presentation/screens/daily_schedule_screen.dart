import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/academic/presentation/widgets/horus_schedule_view.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

class DailyScheduleScreen extends ConsumerWidget {
  const DailyScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(studentScheduleProvider);
    final canManage = ref.watch(authControllerProvider).hasPermission(RolePermission.manageSchedules);
    return HorusPageScaffold(
      applyPagePadding: false,
      appBar: AppBar(title: Text(t.schedule.title), actions: [
        if (canManage) IconButton(
          tooltip: t.navigation.university_scheduling,
          onPressed: () => context.push('/schedule-builder'),
          icon: const Icon(Icons.edit_calendar_outlined),
        ),
      ]),
      body: schedule.when(
        loading: () => const HorusLoadingState(),
        error: (_, _) => HorusErrorState(message: t.academic.error,
          onRetry: () => ref.invalidate(studentScheduleProvider)),
        data: (meetings) => HorusScheduleView(
          meetings: meetings,
          onOpenCourse: (courseId) => context.push('/courses/${Uri.encodeComponent(courseId)}'),
        ),
      ),
    );
  }
}
