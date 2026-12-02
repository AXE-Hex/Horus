import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/academic/data/repositories/staff_attendance_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthClientOptions, SupabaseClient;

import '../../support/supabase_session.dart';

void main() {
  const query = (courseId: 'course', date: '2026-11-22');

  for (final (name, previous, response, body, errorKind) in [
    ('creates a new row', null, 201, '{"id":"record"}', null),
    (
      'rejects a duplicate creation',
      null,
      409,
      '{"code":"23505","message":"duplicate"}',
      AppErrorKind.conflict,
    ),
    ('rejects a stale correction', 'late', 200, '[]', AppErrorKind.conflict),
  ]) {
    test(name, () async {
      var writes = 0;
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          writes++;
          expect(request.url.path, '/rest/v1/attendance');
          expect(request.url.queryParameters['select'], 'id');
          final payload = jsonDecode(request.body);
          if (previous == null) {
            expect(request.method, 'POST');
            expect(payload, {
              'student_id': 'student',
              'course_id': query.courseId,
              'date': query.date,
              'status': 'present',
              'recorded_by': 'assistant',
            });
          } else {
            expect(request.method, 'PATCH');
            expect(payload, {'status': 'present'});
            expect(request.url.queryParameters, {
              'student_id': 'eq.student',
              'course_id': 'eq.course',
              'date': 'eq.2026-11-22',
              'status': 'eq.late',
              'select': 'id',
            });
          }
          return http.Response(
            body,
            response,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      await restoreTestSession(client, 'assistant');

      final outcome = StaffAttendanceRepository(client).save(
        query: query,
        studentId: 'student',
        status: 'present',
        expectedStatus: previous,
      );
      if (errorKind == null) {
        await outcome;
      } else {
        await expectLater(
          outcome,
          throwsA(isA<AppException>().having((e) => e.kind, 'kind', errorKind)),
        );
      }
      expect(writes, 1);
    });
  }
}
