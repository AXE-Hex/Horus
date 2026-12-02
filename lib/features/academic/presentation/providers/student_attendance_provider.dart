import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';

const attendancePageSize = 50;

typedef AttendanceQuery = ({int page, String? courseId});

final studentAttendanceProvider = FutureProvider.autoDispose
    .family<List<AttendanceRecord>, AttendanceQuery>((ref, query) {
      final user = ref.watch(authControllerProvider).user;
      if (user == null) return const [];
      return ref
          .watch(academicRepositoryProvider)
          .getStudentAttendanceRecords(
            user.id,
            courseId: query.courseId,
            offset: query.page * attendancePageSize,
            limit: attendancePageSize,
          );
    });

final studentSessionAttendanceProvider = FutureProvider.autoDispose
    .family<List<AttendanceSessionRecord>, AttendanceQuery>((ref, query) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady || !auth.hasPermission(RolePermission.viewAttendance)) {
        return const [];
      }
      return ref
          .watch(academicRepositoryProvider)
          .getMyAttendanceSessionRecords(
            courseId: query.courseId,
            pageOffset: query.page * attendancePageSize,
            pageSize: attendancePageSize,
          );
    });
