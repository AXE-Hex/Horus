import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';

final studentScheduleProvider = FutureProvider<List<StudentScheduleRecord>>((
  ref,
) async {
  final auth = ref.watch(authControllerProvider);
  if (auth.user == null) return [];
  final semester = await ref.watch(currentSemesterProvider.future);
  if (semester == null) return [];
  final repository = ref.watch(academicRepositoryProvider);
  final schedules = <StudentScheduleRecord>[];
  if (auth.hasPermission(RolePermission.enrollCourses)) {
    schedules.addAll(
      await repository.getStudentSchedule(
        studentId: auth.user!.id,
        semester: semester.code,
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
      ),
    );
  }
  return {
    for (final schedule in schedules) schedule.id: schedule,
  }.values.toList(growable: false);
});
