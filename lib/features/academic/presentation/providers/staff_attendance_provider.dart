import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/academic/data/repositories/staff_attendance_repository.dart';

final staffCourseAttendanceProvider = FutureProvider.autoDispose
    .family<List<StaffAttendanceStudent>, StaffAttendanceQuery>((ref, query) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.manageAttendance)) {
        return const <StaffAttendanceStudent>[];
      }
      return ref.watch(staffAttendanceRepositoryProvider).load(query);
    });

final staffAttendanceSessionsProvider = FutureProvider.autoDispose
    .family<List<StaffAttendanceSession>, StaffAttendanceQuery>((ref, query) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.manageAttendance)) {
        return const <StaffAttendanceSession>[];
      }
      return ref.watch(staffAttendanceRepositoryProvider).loadSessions(query);
    });

final staffAttendanceSessionDetailsProvider = FutureProvider.autoDispose
    .family<StaffAttendanceSessionDetails?, StaffAttendanceDetailsQuery>((
      ref,
      query,
    ) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.manageAttendance)) return null;
      return ref
          .watch(staffAttendanceRepositoryProvider)
          .loadSessionDetails(query);
    }, retry: (attempt, error) => null);

final staffAttendanceSessionRosterProvider = FutureProvider.autoDispose
    .family<List<StaffAttendanceStudent>, StaffAttendanceSessionQuery>((
      ref,
      query,
    ) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.manageAttendance)) {
        return const <StaffAttendanceStudent>[];
      }
      return ref.watch(staffAttendanceRepositoryProvider).loadSession(query);
    });
