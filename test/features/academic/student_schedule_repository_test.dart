import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'student receives parent-group and assigned subsection sessions only',
    () async {
      final requests = <Uri>[];
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient((request) async {
          requests.add(request.url);
          final data = switch (request.url.path) {
            '/rest/v1/student_course_registrations' => [
              {
                'course_id': 'course-1',
                'section_name': 'I',
                'sub_section_name': 'I2',
                'course_section_id': 'group-i',
                'course_sub_section_id': 'sub-i2',
              },
            ],
            '/rest/v1/schedules' => [
              _row('group-lecture', 'group-i', null),
              _row('my-section', 'group-i', 'sub-i2'),
              _row('other-section', 'group-i', 'sub-i3'),
              _row('other-group', 'group-ii', null),
            ],
            _ => throw StateError('Unexpected request: ${request.url.path}'),
          };
          return http.Response(
            jsonEncode(data),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);

      final result = await AcademicRepository(
        client,
      ).getStudentSchedule(studentId: 'student-1', semester: '2026-1');
      expect(result.map((record) => record.id), [
        'group-lecture',
        'my-section',
      ]);
      expect(requests.first.queryParameters['student_id'], 'eq.student-1');
      expect(requests.first.queryParameters['semester'], 'eq.2026-1');
      expect(requests.last.queryParameters['semester'], 'eq.2026-1');
    },
  );
}

Map<String, Object?> _row(String id, String group, String? subgroup) => {
  'id': id,
  'course_id': 'course-1',
  'day': 'monday',
  'start_time': '09:00:00',
  'end_time': '10:00:00',
  'schedule_type': 'lecture',
  'course_section_id': group,
  'course_sub_section_id': subgroup,
  'courses': {'name_en': 'Course'},
};
