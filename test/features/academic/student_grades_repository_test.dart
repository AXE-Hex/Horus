import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('student grade queries always request published rows only', () async {
    final queries = <Map<String, String>>[];
    final client = SupabaseClient(
      'http://127.0.0.1:54321',
      'synthetic-client-key',
      httpClient: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/rest/v1/grades');
        queries.add(request.url.queryParameters);
        return http.Response(
          '[]',
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    addTearDown(client.dispose);
    final repository = AcademicRepository(client);

    await repository.getStudentGrades('synthetic-student');
    await repository.getStudentGrades('synthetic-student', semester: '2026-1');

    expect(queries, hasLength(2));
    for (final query in queries) {
      expect(query['student_id'], 'eq.synthetic-student');
      expect(query['is_published'], 'eq.true');
    }
    expect(queries.first.containsKey('semester'), isFalse);
    expect(queries.last['semester'], 'eq.2026-1');
  });
}
