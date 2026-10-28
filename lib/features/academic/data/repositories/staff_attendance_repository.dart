import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef StaffAttendanceQuery = ({String courseId, String date});

class StaffAttendanceStudent {
  const StaffAttendanceStudent({
    required this.studentId,
    required this.name,
    this.status,
  });

  final String studentId;
  final String name;
  final String? status;
}

final staffAttendanceRepositoryProvider = Provider<StaffAttendanceRepository>(
  (ref) => StaffAttendanceRepository(ref.watch(supabaseClientProvider)),
);

final staffCourseAttendanceProvider = FutureProvider.autoDispose
    .family<List<StaffAttendanceStudent>, StaffAttendanceQuery>((ref, query) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.hasPermission(RolePermission.manageAttendance)) {
        return const <StaffAttendanceStudent>[];
      }
      return ref.watch(staffAttendanceRepositoryProvider).load(query);
    });

/// Every read/write is independently constrained by course-assignment RLS.
/// Never send privileged keys or trust the displayed roster for authorization.
class StaffAttendanceRepository {
  const StaffAttendanceRepository(this._client);

  final SupabaseClient _client;

  Future<List<StaffAttendanceStudent>> load(StaffAttendanceQuery query) async {
    final ids = <String>{};
    // Explicit pagination prevents dropping students in large course rosters.
    for (var offset = 0; ; offset += 100) {
      final rows = await _client
          .from('enrollments')
          .select('student_id')
          .eq('course_id', query.courseId)
          .eq('status', 'approved')
          .range(offset, offset + 99);
      ids.addAll(rows.map((row) => row['student_id'] as String));
      if (rows.length < 100) break;
    }
    if (ids.isEmpty) return const [];

    final names = <String, String>{};
    final statuses = <String, String>{};
    final sortedIds = ids.toList()..sort();
    for (var offset = 0; offset < sortedIds.length; offset += 80) {
      final batch = sortedIds.skip(offset).take(80).toList();
      final profiles = await _client
          .from('profile_directory')
          .select('id,full_name')
          .inFilter('id', batch);
      for (final profile in profiles) {
        names[profile['id'] as String] = profile['full_name'] as String? ?? '';
      }
      final attendance = await _client
          .from('attendance')
          .select('student_id,status')
          .eq('course_id', query.courseId)
          .eq('date', query.date)
          .inFilter('student_id', batch);
      for (final record in attendance) {
        statuses[record['student_id'] as String] = record['status'] as String;
      }
    }
    return [
      for (final id in sortedIds)
        StaffAttendanceStudent(
          studentId: id,
          name: names[id]?.trim().isNotEmpty == true ? names[id]! : id,
          status: statuses[id],
        ),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> save({
    required StaffAttendanceQuery query,
    required String studentId,
    required String status,
  }) async {
    if (!const {'present', 'absent', 'late', 'excused'}.contains(status)) {
      throw ArgumentError.value(status, 'status');
    }
    final actor = _client.auth.currentUser?.id;
    if (actor == null) throw StateError('Authenticated teacher required');
    await _client.from('attendance').upsert({
      'student_id': studentId,
      'course_id': query.courseId,
      'date': query.date,
      'status': status,
      'recorded_by': actor,
    }, onConflict: 'student_id,course_id,date');
  }
}
