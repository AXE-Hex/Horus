import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  for (final (group, subgroup, expected) in [
    ('I', 'I2', ['my-lecture', 'my-practical']),
    ('I', null, ['my-lecture']),
    (null, null, ['unassigned-lecture']),
  ]) {
    test(
      'legacy timetable $group / $subgroup excludes other sections and groups',
      () async {
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-public-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            final rows = switch (request.url.path) {
              '/rest/v1/student_course_registrations' => [
                {
                  'course_id': 'course-1',
                  'section_name': group,
                  'sub_section_name': subgroup,
                  'course_section_id': null,
                  'course_sub_section_id': null,
                },
              ],
              '/rest/v1/schedules' => [
                _session('my-lecture', 'I', null),
                _session('my-practical', 'I', 'I2'),
                _session('other-practical', 'I', 'I3'),
                _session('other-lecture', 'II', null),
                _session('unassigned-lecture', null, null),
              ],
              _ => throw StateError('Unexpected endpoint ${request.url.path}'),
            };
            return http.Response(
              jsonEncode(rows),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        addTearDown(client.dispose);
        final sessions = await AcademicRepository(
          client,
        ).getStudentSchedule(studentId: 'student-1', semester: 'term-1');
        expect(sessions.map((session) => session.id), expected);
      },
    );
  }
}

Map<String, Object?> _session(String id, String? group, String? subgroup) => {
  'id': id,
  'course_id': 'course-1',
  'day': 'sunday',
  'start_time': '09:00:00',
  'end_time': '10:00:00',
  'section_name': group,
  'sub_section_name': subgroup,
  'course_section_id': null,
  'course_sub_section_id': null,
  'schedule_type': subgroup == null ? 'lecture' : 'section',
  'courses': {'name_en': 'Course'},
};
