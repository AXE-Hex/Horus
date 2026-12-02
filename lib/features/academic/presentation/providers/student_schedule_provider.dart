import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';

final studentScheduleProvider = FutureProvider<List<StudentScheduleRecord>>(
  _scheduleWithDeadline,
  retry: (attempt, error) => null,
);

Future<List<StudentScheduleRecord>> _scheduleWithDeadline(Ref ref) {
  final completion = Completer<List<StudentScheduleRecord>>();
  const deadline = Duration(seconds: 20);
  final timer = Timer(
    deadline,
    () => completion.completeError(TimeoutException(null, deadline)),
  );
  ref.onDispose(timer.cancel);
  unawaited(
    _loadAuthorizedSchedule(ref).then<void>(
      (meetings) {
        timer.cancel();
        if (!completion.isCompleted) completion.complete(meetings);
      },
      onError: (Object error, StackTrace stackTrace) {
        timer.cancel();
        if (!completion.isCompleted) {
          completion.completeError(error, stackTrace);
        }
      },
    ),
  );
  return completion.future;
}

Future<List<StudentScheduleRecord>> _loadAuthorizedSchedule(Ref ref) async {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isReady) return [];
  final semester = await ref.watch(currentSemesterProvider.future);
  if (semester == null) return [];
  final repository = ref.watch(academicRepositoryProvider);
  final schedules = <StudentScheduleRecord>[];
  if (auth.hasPermission(RolePermission.enrollCourses)) {
    schedules.addAll(
      await repository.getStudentSchedule(
        studentId: auth.user!.id,
        semester: semester.code,
        semesterId: semester.id,
      ),
    );
  }
  if (auth.hasPermission(RolePermission.manageGrades) ||
      auth.hasPermission(RolePermission.manageAttendance) ||
      auth.hasPermission(RolePermission.manageSchedules)) {
    schedules.addAll(
      await repository.getTeachingStaffSchedule(
        profileId: auth.user!.id,
        semester: semester.code,
        semesterId: semester.id,
      ),
    );
  }
  return {
    for (final schedule in schedules) schedule.id: schedule,
  }.values.toList(growable: false);
}
