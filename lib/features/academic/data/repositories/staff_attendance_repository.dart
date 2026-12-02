import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef StaffAttendanceQuery = ({String courseId, String date});
typedef StaffAttendanceSessionQuery = ({String scheduleId, String date});
typedef StaffAttendanceDetailsQuery = ({String courseId, String scheduleId});
typedef StaffAttendanceSessionDetails = ({
  String? room,
  String? building,
  String? professorId,
});

class StaffAttendanceSession {
  const StaffAttendanceSession({
    required this.id,
    required this.type,
    required this.section,
    required this.subsection,
    required this.startTime,
    required this.endTime,
    required this.canMark,
  });

  factory StaffAttendanceSession.fromRow(Map<String, dynamic> row) =>
      StaffAttendanceSession(
        id: row['schedule_id'] as String,
        type: row['schedule_type'] as String,
        section: row['section_name'] as String,
        subsection: row['sub_section_name'] as String?,
        startTime: row['start_time'] as String,
        endTime: row['end_time'] as String,
        canMark: row['can_mark'] as bool,
      );

  final String id;
  final String type;
  final String section;
  final String? subsection;
  final String startTime;
  final String endTime;
  final bool canMark;
}

class StaffAttendanceStudent {
  const StaffAttendanceStudent({
    required this.studentId,
    required this.name,
    this.status,
    this.nameAr,
    this.revision = 0,
  });

  final String studentId;
  final String name;
  final String? status;
  final String? nameAr;
  final int revision;
}

final staffAttendanceRepositoryProvider = Provider<StaffAttendanceRepository>(
  (ref) => StaffAttendanceRepository(ref.watch(supabaseClientProvider)),
);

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
          .order('student_id')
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

  Future<List<StaffAttendanceSession>> loadSessions(
    StaffAttendanceQuery query,
  ) async {
    try {
      final rows = await _client.rpc<List<dynamic>>(
        'list_staff_attendance_sessions',
        params: {
          'p_course_id': query.courseId,
          'p_occurrence_date': query.date,
        },
      );
      return rows
          .cast<Map<String, dynamic>>()
          .map(StaffAttendanceSession.fromRow)
          .toList(growable: false);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<StaffAttendanceSessionDetails?> loadSessionDetails(
    StaffAttendanceDetailsQuery query,
  ) async {
    try {
      final row = await _client
          .from('schedules')
          .select('room,building,professor_id')
          .eq('course_id', query.courseId)
          .eq('id', query.scheduleId)
          .maybeSingle();
      if (row == null) return null;
      final slot = DbRow(row, context: 'schedules');
      return (
        room: slot.optionalString('room')?.trim(),
        building: slot.optionalString('building')?.trim(),
        professorId: slot.optionalString('professor_id'),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<StaffAttendanceStudent>> loadSession(
    StaffAttendanceSessionQuery query,
  ) async {
    const pageSize = 100;
    final roster = <StaffAttendanceStudent>[];
    try {
      for (String? cursor; ;) {
        final rows = await _client.rpc<List<dynamic>>(
          'list_staff_attendance_session_marks',
          params: {
            'p_schedule_id': query.scheduleId,
            'p_occurrence_date': query.date,
            'p_after_student_id': ?cursor,
          },
        );
        for (final row in rows.cast<Map<String, dynamic>>()) {
          roster.add(
            StaffAttendanceStudent(
              studentId: row['student_id'] as String,
              name: row['full_name'] as String,
              nameAr: row['full_name_ar'] as String?,
              status: row['status'] as String?,
              revision: row['revision'] as int,
            ),
          );
        }
        if (rows.length < pageSize) break;
        cursor = roster.last.studentId;
      }
      return roster..sort((a, b) => a.name.compareTo(b.name));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> saveSession({
    required StaffAttendanceSessionQuery query,
    required StaffAttendanceStudent student,
    required String status,
  }) async {
    try {
      await _client.rpc<List<dynamic>>(
        'save_staff_attendance_session_mark',
        params: {
          'p_schedule_id': query.scheduleId,
          'p_occurrence_date': query.date,
          'p_student_id': student.studentId,
          'p_expected_revision': student.revision,
          'p_status': status,
        },
      );
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'PT409') {
        Error.throwWithStackTrace(
          MappedAppException(
            kind: AppErrorKind.conflict,
            code: error.message,
            message: null,
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> save({
    required StaffAttendanceQuery query,
    required String studentId,
    required String? expectedStatus,
    required String status,
  }) async {
    if (!const {'present', 'absent', 'late', 'excused'}.contains(status)) {
      throw ArgumentError.value(status, 'status');
    }
    final actor = _client.auth.currentUser?.id;
    if (actor == null) {
      throw const MappedAppException(
        kind: AppErrorKind.unauthorized,
        code: 'ATTENDANCE_SIGN_IN_REQUIRED',
        message: null,
      );
    }

    try {
      if (expectedStatus == null) {
        await _client
            .from('attendance')
            .insert({
              'student_id': studentId,
              'course_id': query.courseId,
              'date': query.date,
              'status': status,
              'recorded_by': actor,
            })
            .select('id')
            .single();
        return;
      }

      final changed = await _client
          .from('attendance')
          .update({'status': status})
          .eq('student_id', studentId)
          .eq('course_id', query.courseId)
          .eq('date', query.date)
          .eq('status', expectedStatus)
          .select('id');
      if (changed.isEmpty) {
        throw const MappedAppException(
          kind: AppErrorKind.conflict,
          code: 'ATTENDANCE_CHANGED',
          message: null,
        );
      }
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }
}
