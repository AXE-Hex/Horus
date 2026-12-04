import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

http.Response response(http.Request request, String body, int status) =>
    http.Response(
      body,
      status,
      request: request,
      headers: {'content-type': 'application/json'},
    );

void main() {
  test(
    'TA candidate lookup requires the authenticated faculty filter',
    () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient((request) async {
          expect(request.url.pathSegments.last, 'profile_directory');
          expect(request.url.queryParameters['college_id'], 'eq.faculty-a');
          expect(
            request.url.queryParameters['role_codes'],
            'cs.{"teaching_assistant"}',
          );
          return http.Response(
            '[{"id":"assistant-1","full_name":"Faculty assistant"}]',
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      final candidates = await ProfessorRepository(
        client,
      ).getAvailableTAs(collegeId: 'faculty-a');
      expect(candidates.single.id, 'assistant-1');
      expect(candidates.single.name, 'Faculty assistant');
    },
  );

  for (final denied in [true, false]) {
    test(
      'professor public data survives optional details denial: $denied',
      () async {
        final requests = <Uri>[];
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-public-key',
          httpClient: MockClient((request) async {
            requests.add(request.url);
            final table = request.url.pathSegments.last;
            if (table == 'profiles') {
              expect(
                request.url.queryParameters['select'],
                isNot(contains('professor_details')),
              );
              expect(request.url.queryParameters['id'], 'eq.professor-1');
              return response(
                request,
                jsonEncode([
                  {
                    'id': 'professor-1',
                    'full_name': 'Professor',
                    'department_id': null,
                  },
                ]),
                200,
              );
            }
            if (table == 'professor_details') {
              // A list projection preserves SQLSTATE; maybeSingle can remap it
              // to HTTP 403 in the current SDK before the caller handles it.
              expect(request.url.queryParameters['limit'], '1');
              return denied
                  ? response(
                      request,
                      jsonEncode({
                        'code': '42501',
                        'message': 'permission denied',
                      }),
                      403,
                    )
                  : response(request, '[]', 200);
            }
            if (table == 'profile_directory') {
              expect(request.url.queryParameters['id'], 'eq.professor-1');
              return response(
                request,
                jsonEncode([
                  {
                    'id': 'professor-1',
                    'full_name': 'Professor',
                    'role_codes': ['professor', 'academic_coordinator'],
                    'created_at': '2026-01-01T00:00:00Z',
                  },
                ]),
                200,
              );
            }
            return response(request, '[]', 200);
          }),
        );
        addTearDown(client.dispose);
        final profile = await ProfessorRepository(
          client,
        ).getFullProfessorProfile('professor-1');
        expect(profile?.id, 'professor-1');
        expect(profile?.name, 'Professor');
        expect(profile?.roles, [
          UserRole.professor,
          UserRole.academicCoordinator,
        ]);
        expect(profile?.totalRatings, 0);
        expect(
          requests.map((uri) => uri.pathSegments.last),
          containsAll([
            'teaching_assistants',
            'student_groups',
            'announcements',
            'shared_files',
            'office_hours',
          ]),
        );
      },
    );
  }

  test(
    'profile denial crosses the repository as a safe typed failure',
    () async {
      final client = SupabaseClient(
        'http://localhost:54321',
        'test-public-key',
        httpClient: MockClient(
          (request) async => response(
            request,
            '{"code":"42501","message":"private profile policy diagnostics"}',
            403,
          ),
        ),
      );
      addTearDown(client.dispose);
      await expectLater(
        ProfessorRepository(client).getFullProfessorProfile('professor-1'),
        throwsA(
          isA<AppException>()
              .having((failure) => failure.kind, 'kind', AppErrorKind.forbidden)
              .having(
                (failure) => failure.cause,
                'cause',
                isA<PostgrestException>(),
              )
              .having(
                (failure) => failure.message,
                'safe message',
                isNot(contains('private profile')),
              )
              .having(
                (failure) => failure.toString(),
                'safe diagnostics',
                isNot(contains('private profile')),
              ),
        ),
      );
    },
  );

  test('other professor details failures remain errors', () async {
    final client = SupabaseClient(
      'http://localhost:54321',
      'test-public-key',
      httpClient: MockClient(
        (request) async => request.url.pathSegments.last == 'profiles'
            ? response(
                request,
                jsonEncode([
                  {
                    'id': 'professor-1',
                    'full_name': 'Professor',
                    'department_id': null,
                  },
                ]),
                200,
              )
            : response(
                request,
                jsonEncode({'code': '42703', 'message': 'invalid projection'}),
                400,
              ),
      ),
    );
    addTearDown(client.dispose);
    await expectLater(
      ProfessorRepository(client).getFullProfessorProfile('professor-1'),
      throwsA(
        isA<AppException>()
            .having((failure) => failure.kind, 'kind', AppErrorKind.unknown)
            .having(
              (failure) => failure.cause,
              'preserved SQL failure',
              isA<PostgrestException>().having(
                (cause) => cause.code,
                'SQLSTATE',
                '42703',
              ),
            )
            .having(
              (failure) => failure.message,
              'safe message',
              isNot(contains('invalid projection')),
            ),
      ),
    );
  });
}
