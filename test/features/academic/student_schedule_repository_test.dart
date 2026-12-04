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
              {
                ..._row('my-section', 'group-i', 'sub-i2'),
                'schedule_type': 'tutorial',
                'is_supervision': true,
              },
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
      expect(result.first.isSupervision, isFalse);
      expect(result.last.isSupervision, isTrue);
      expect(result.last.scheduleType.name, 'tutorial');
      expect(
        requests.last.queryParameters['select'],
        contains('is_supervision'),
      );
      expect(requests.first.queryParameters['student_id'], 'eq.student-1');
      expect(requests.first.queryParameters['semester'], 'eq.2026-1');
      expect(requests.last.queryParameters['semester'], 'eq.2026-1');
    },
  );
  test(
    'staff schedule retries legacy schemas without changing its scope',
    () async {
      final queries = <Map<String, String>>[];
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient((request) async {
          queries.add(request.url.queryParameters);
          final asksForSupervision = queries.last['select']!.contains(
            'is_supervision',
          );
          return http.Response(
            jsonEncode(
              asksForSupervision
                  ? {
                      'code': '42703',
                      'message':
                          'column schedules.is_supervision does not exist',
                    }
                  : [_row('legacy-slot', 'group-i', null)],
            ),
            asksForSupervision ? 400 : 200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      final result = await AcademicRepository(
        client,
      ).getTeachingStaffSchedule(profileId: 'staff-1', semester: '2026-1');
      expect(result.single.isSupervision, isFalse);
      expect(queries, hasLength(2));
      final expectedLegacyQuery = Map.of(queries.first);
      expect(
        expectedLegacyQuery['or'],
        '(professor_id.eq.staff-1,teaching_assistant_id.eq.staff-1)',
      );
      expect(expectedLegacyQuery['semester'], 'eq.2026-1');
      expectedLegacyQuery.update(
        'select',
        (value) => value.replaceFirst('is_supervision,', ''),
      );
      expect(queries.last, expectedLegacyQuery);
    },
  );

  test(
    'staff schedule never retries a permission error as a legacy read',
    () async {
      var calls = 0;
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient((request) async {
          calls++;
          return http.Response(
            '{"code":"42501","message":"permission denied for schedules.is_supervision"}',
            403,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      await expectLater(
        AcademicRepository(
          client,
        ).getTeachingStaffSchedule(profileId: 'staff-1', semester: '2026-1'),
        throwsA(
          isA<PostgrestException>().having(
            (error) => error.code,
            'code',
            '42501',
          ),
        ),
      );
      expect(calls, 1);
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
