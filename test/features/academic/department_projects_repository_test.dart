import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'project catalog query is restricted to the selected department',
    () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/rest/v1/department_projects');
          expect(
            request.url.queryParameters['department_id'],
            'eq.department-1',
          );
          return http.Response(
            '[]',
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);

      expect(
        await AcademicRepository(client).getDepartmentProjects('department-1'),
        isEmpty,
      );
    },
  );
}
