import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'department mapping preserves academic query scope including inactive rows',
    () async {
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'http://localhost:56321',
        'test-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          expect(request.url.queryParameters.containsKey('is_active'), isFalse);
          return http.Response(
            jsonEncode([
              for (final active in [true, false])
                {
                  'id': active ? 'current' : 'inactive',
                  'college_id': 'college',
                  'name_en': 'Department',
                  'name_ar': 'Department',
                  'created_at': '2026-01-01T00:00:00Z',
                  'is_active': active,
                },
            ]),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      final departments = await AcademicRepository(
        client,
      ).getDepartments(collegeId: 'college');
      final query = requests.single.url.queryParameters;
      expect(requests.single.url.path, '/rest/v1/departments');
      expect(query['college_id'], 'eq.college');
      expect(query['order'], 'name_en.asc.nullslast');
      expect(query.containsKey('is_active'), isFalse);
      expect(departments.map((department) => department.id), [
        'current',
        'inactive',
      ]);
      expect(
        departments.every((department) => department.collegeId == 'college'),
        isTrue,
      );
    },
  );

  test(
    'schedule uses the canonical term and retains parent and subsection labels',
    () async {
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'http://localhost:56321',
        'test-key',
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response(
            jsonEncode([
              {
                'id': 'meeting',
                'course_id': 'course',
                'day': 'monday',
                'start_time': '09:00:00',
                'end_time': '10:30:00',
                'schedule_type': 'section',
                'room': 'Room',
                'building': 'Building',
                'section_name': 'I',
                'sub_section_name': 'I2',
              },
            ]),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      const termId = 'e1000000-0000-4000-8000-000000000001';
      final repository = AcademicRepository(client);
      final meetings = await repository.getSchedule(
        semester: 'DEV-2026-FALL',
        semesterId: termId,
        courseId: 'course',
      );
      final query = requests.single.url.queryParameters;
      expect(requests.single.url.path, '/rest/v1/schedules');
      expect(query['course_id'], 'eq.course');
      expect(query['semester'], isNull);
      expect(
        query['or'],
        '(semester_id.eq.$termId,and(semester_id.is.null,semester.eq."DEV-2026-FALL"))',
      );
      expect(query['order'], 'start_time.asc.nullslast');
      final meeting = meetings.single;
      expect(meeting.day, ScheduleDay.monday);
      expect((meeting.startTime, meeting.endTime), ('09:00:00', '10:30:00'));
      expect((meeting.sectionName, meeting.subSectionName), ('I', 'I2'));
      expect((meeting.room, meeting.building), ('Room', 'Building'));

      await repository.getSchedule(semester: 'TERM', courseId: 'course');
      final legacyQuery = requests.last.url.queryParameters;
      expect(legacyQuery['semester'], 'eq.TERM');
      expect(legacyQuery['course_id'], 'eq.course');
      expect(legacyQuery['order'], 'start_time.asc.nullslast');
      expect(legacyQuery['or'], isNull);
    },
  );

  test('malformed academic rows fail at the repository boundary', () async {
    final client = SupabaseClient(
      'http://localhost:56321',
      'test-key',
      httpClient: MockClient(
        (request) async => http.Response(
          '[{"id":null}]',
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );
    addTearDown(client.dispose);
    final repository = AcademicRepository(client);
    await expectLater(repository.getDepartments(), throwsFormatException);
    await expectLater(
      repository.getSchedule(semester: 'TERM'),
      throwsFormatException,
    );
  });
}
