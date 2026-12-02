import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/academic/data/repositories/course_file_repository.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const course = '11111111-1111-1111-1111-111111111111';
const owner = '22222222-2222-2222-2222-222222222222';
const file = '33333333-3333-3333-3333-333333333333';
const path = '$course/$owner/$file/lecture.pdf';

Map<String, Object?> record({String objectPath = path}) => {
  'id': file,
  'uploader_id': owner,
  'course_id': course,
  'title': 'Lecture',
  'file_path': objectPath,
  'file_type': 'pdf',
  'file_size': 4,
  'download_count': 0,
  'is_public': true,
  'created_at': '2026-10-04T00:00:00Z',
};

http.Response response(http.Request request, Object body, [int status = 200]) =>
    http.Response(
      jsonEncode(body),
      status,
      request: request,
      headers: {'content-type': 'application/json'},
    );

SupabaseClient clientFor(Future<http.Response> Function(http.Request) handler) {
  final client = SupabaseClient(
    'http://localhost:54321',
    'test-public-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient(handler),
  );
  addTearDown(client.dispose);
  return client;
}

Future<void> _uploadSession(SupabaseClient client, String user, String token) =>
    client.auth.setInitialSession(
      jsonEncode({
        'access_token': token,
        'token_type': 'bearer',
        'user': {
          'id': user,
          'app_metadata': {},
          'user_metadata': {},
          'aud': 'authenticated',
          'created_at': '2026-01-01T00:00:00Z',
        },
      }),
    );

void main() {
  const otherOwner = '44444444-4444-4444-4444-444444444444';
  for (final transition in ['sameOwnerRefresh', 'accountSwitch', 'logout']) {
    test('upload continuation respects $transition after storage', () async {
      final storageStarted = Completer<void>();
      final releaseStorage = Completer<void>();
      var metadataWrites = 0;
      var deletes = 0;
      final client = clientFor((request) async {
        if (request.url.path.endsWith('/logout')) {
          return http.Response('', 204, request: request);
        }
        if (request.method == 'DELETE') {
          deletes++;
          return response(request, []);
        }
        if (request.url.path.endsWith('/shared_files')) {
          metadataWrites++;
          return response(request, {
            ...record(),
            ...jsonDecode(request.body) as Map<String, dynamic>,
          });
        }
        storageStarted.complete();
        await releaseStorage.future;
        return response(request, {'Key': request.url.path});
      });
      await _uploadSession(client, owner, 'initial-token');
      final operation = ProfessorRepository(client).uploadSharedFile(
        professorId: owner,
        courseId: course,
        title: 'Lecture',
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        fileName: 'lecture.pdf',
      );
      await storageStarted.future;
      if (transition == 'logout') {
        await client.auth.signOut(scope: SignOutScope.local);
      } else {
        await _uploadSession(
          client,
          transition == 'accountSwitch' ? otherOwner : owner,
          'new-token',
        );
      }
      releaseStorage.complete();
      if (transition == 'sameOwnerRefresh') {
        final saved = await operation;
        expect(saved.uploaderId, owner);
        expect(metadataWrites, 1);
      } else {
        Object? failure;
        try {
          await operation;
        } catch (error) {
          failure = error;
        }
        expect(
          metadataWrites,
          0,
          reason:
              'Do not submit the old account metadata with a different or absent session',
        );
        expect(
          failure,
          isA<SecurityException>().having(
            (error) => error.kind,
            'kind',
            AppErrorKind.forbidden,
          ),
        );
      }
      expect(deletes, 0);
      expect(
        client.auth.currentUser?.id,
        transition == 'logout'
            ? null
            : transition == 'accountSwitch'
            ? otherOwner
            : owner,
      );
    });
  }
  for (final denied in [false, true]) {
    test(
      'upload completion never uses a changed owner for compensation: denied=$denied',
      () async {
        final metadataStarted = Completer<void>();
        final metadataReply = Completer<http.Response>();
        http.Request? pending;
        var deletes = 0;
        final client = clientFor((request) async {
          if (request.method == 'DELETE') {
            deletes++;
            return response(request, []);
          }
          if (request.url.path.endsWith('/shared_files')) {
            pending = request;
            metadataStarted.complete();
            return metadataReply.future;
          }
          return response(request, {'Key': request.url.path});
        });
        await _uploadSession(client, owner, 'initial-token');
        final operation = ProfessorRepository(client).uploadSharedFile(
          professorId: owner,
          courseId: course,
          title: 'Lecture',
          bytes: Uint8List.fromList([1, 2, 3, 4]),
          fileName: 'lecture.pdf',
        );
        await metadataStarted.future;
        await _uploadSession(client, otherOwner, 'other-token');
        metadataReply.complete(
          denied
              ? response(pending!, {
                  'code': '42501',
                  'message': 'Fixture denial',
                }, 403)
              : response(pending!, {
                  ...record(),
                  ...jsonDecode(pending!.body) as Map<String, dynamic>,
                }),
        );
        Object? failure;
        try {
          await operation;
        } catch (error) {
          failure = error;
        }
        expect(
          deletes,
          0,
          reason:
              'Never compensate an old upload using another account credentials',
        );
        if (denied) {
          expect(
            failure,
            isA<PostgrestException>().having(
              (error) => error.code,
              'code',
              '42501',
            ),
          );
        } else {
          expect(
            failure,
            isA<SecurityException>().having(
              (error) => error.kind,
              'kind',
              AppErrorKind.forbidden,
            ),
          );
        }
        expect(client.auth.currentUser?.id, otherOwner);
      },
    );
  }

  test(
    'signs only reauthorized course metadata and requests attachment download',
    () async {
      final requests = <http.Request>[];
      final client = clientFor((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/shared_files')) {
          expect(request.url.queryParameters['id'], 'eq.$file');
          expect(request.url.queryParameters['course_id'], 'eq.$course');
          expect(request.url.queryParameters['deleted_at'], 'is.null');
          return response(request, record());
        }
        expect(request.url.path, '/storage/v1/object/sign/course_files/$path');
        expect(jsonDecode(request.body)['expiresIn'], 60);
        return response(request, {
          'signedURL': '/object/sign/course_files/$path?token=test',
        });
      });
      final url = await CourseFileRepository(
        client,
      ).accessUrl(courseId: course, fileId: file, download: true);
      expect(url.queryParameters['download'], 'lecture.pdf');
      expect(url.queryParameters['token'], 'test');
      expect(requests.length, 2);
    },
  );

  for (final absent in [true, false]) {
    test(
      'denied or mismatched metadata never reaches storage: absent=$absent',
      () async {
        var calls = 0;
        final client = clientFor((request) async {
          calls++;
          expect(request.url.path.endsWith('/shared_files'), isTrue);
          return response(
            request,
            absent ? [] : record(objectPath: 'other/course.pdf'),
          );
        });
        await expectLater(
          CourseFileRepository(
            client,
          ).accessUrl(courseId: course, fileId: file),
          throwsA(isA<SecurityException>()),
        );
        expect(calls, 1);
      },
    );
  }

  test(
    'storage denial stays forbidden and a fresh retry can succeed',
    () async {
      var deny = true;
      final client = clientFor((request) async {
        if (request.url.path.endsWith('/shared_files')) {
          return response(request, record());
        }
        return deny
            ? response(request, {
                'statusCode': '403',
                'error': 'Forbidden',
                'message': 'private policy detail',
              }, 403)
            : response(request, {
                'signedURL': '/object/sign/course_files/$path?token=new',
              });
      });
      final repository = CourseFileRepository(client);
      await expectLater(
        repository.accessUrl(courseId: course, fileId: file),
        throwsA(
          isA<AppException>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.forbidden,
          ),
        ),
      );
      deny = false;
      final url = await repository.accessUrl(courseId: course, fileId: file);
      expect(url.queryParameters['token'], 'new');
    },
  );

  for (final denyMetadata in [false, true]) {
    test(
      'upload sends bytes then confirms metadata or cleans orphan: denied=$denyMetadata',
      () async {
        final steps = <String>[];
        Map<String, dynamic>? metadata;
        final client = clientFor((request) async {
          steps.add('${request.method} ${request.url.path}');
          if (request.url.path.endsWith('/shared_files')) {
            metadata = jsonDecode(request.body) as Map<String, dynamic>;
            expect(metadata!['course_id'], course);
            expect(metadata!['uploader_id'], owner);
            expect(metadata!['file_size'], 4);
            expect(metadata!['file_path'], startsWith('$course/$owner/'));
            return denyMetadata
                ? response(request, {'code': '42501', 'message': 'denied'}, 403)
                : response(request, {...record(), ...metadata!});
          }
          if (request.method == 'DELETE') return response(request, []);
          expect(request.body, contains(String.fromCharCodes([1, 2, 3, 4])));
          expect(
            request.body.toLowerCase(),
            contains('content-type: application/pdf'),
          );
          expect(
            request.headers['content-type'],
            startsWith('multipart/form-data'),
          );
          expect(request.headers['x-upsert'], 'false');
          return response(request, {'Key': request.url.path});
        });
        await client.auth.setInitialSession(
          jsonEncode({
            'access_token': 'test-token',
            'token_type': 'bearer',
            'user': {
              'id': owner,
              'app_metadata': {},
              'user_metadata': {},
              'aud': 'authenticated',
              'created_at': '2026-10-04T00:00:00Z',
            },
          }),
        );
        final result = ProfessorRepository(client).uploadSharedFile(
          professorId: owner,
          courseId: course,
          title: ' Lecture ',
          bytes: Uint8List.fromList([1, 2, 3, 4]),
          fileName: 'lecture.pdf',
        );
        if (denyMetadata) {
          await expectLater(result, throwsA(isA<PostgrestException>()));
          expect(steps.last, 'DELETE /storage/v1/object/course_files');
        } else {
          final saved = await result;
          expect(saved.id, metadata!['id']);
          expect(saved.title, 'Lecture');
          expect(steps.length, 2);
        }
      },
    );
  }

  test(
    'uncertain metadata response does not delete a possibly committed file',
    () async {
      final methods = <String>[];
      final client = clientFor((request) async {
        methods.add(request.method);
        if (request.url.path.endsWith('/shared_files')) {
          throw http.ClientException(
            'Connection lost after submitting metadata',
          );
        }
        return response(request, {'Key': request.url.path});
      });
      await client.auth.setInitialSession(
        jsonEncode({
          'access_token': 'test-token',
          'token_type': 'bearer',
          'user': {
            'id': owner,
            'app_metadata': {},
            'user_metadata': {},
            'aud': 'authenticated',
            'created_at': '2026-10-04T00:00:00Z',
          },
        }),
      );
      await expectLater(
        ProfessorRepository(client).uploadSharedFile(
          professorId: owner,
          courseId: course,
          title: 'Lecture',
          bytes: Uint8List.fromList([1]),
          fileName: 'lecture.pdf',
        ),
        throwsA(isA<http.ClientException>()),
      );
      expect(methods, ['POST', 'POST']);
    },
  );

  // Incident: an SDK PostgrestException does not prove the INSERT was rejected.
  for (final scenario in [
    (code: '500', status: 500, cleanup: false),
    (code: '08006', status: 503, cleanup: false),
    (code: '40003', status: 500, cleanup: false),
    (code: 'PGRST116', status: 406, cleanup: false),
    (code: '23505', status: 409, cleanup: false),
    (code: 'UNKNOWN', status: 400, cleanup: false),
    (code: '23502', status: 400, cleanup: true),
    (code: '23503', status: 409, cleanup: true),
    (code: '23514', status: 400, cleanup: true),
    (code: '22P02', status: 400, cleanup: true),
    (code: '22001', status: 400, cleanup: true),
  ]) {
    test('metadata ${scenario.code} preserves safe compensation', () async {
      final methods = <String>[];
      final client = clientFor((request) async {
        methods.add(request.method);
        if (request.url.path.endsWith('/shared_files')) {
          return response(request, {
            'code': scenario.code,
            'message': 'Fixture metadata failure',
          }, scenario.status);
        }
        if (request.method == 'DELETE') return response(request, []);
        return response(request, {'Key': request.url.path});
      });
      await _uploadSession(client, owner, 'test-token');
      await expectLater(
        ProfessorRepository(client).uploadSharedFile(
          professorId: owner,
          courseId: course,
          title: 'Lecture',
          bytes: Uint8List.fromList([1]),
          fileName: 'lecture.pdf',
        ),
        throwsA(
          isA<PostgrestException>().having(
            (error) => error.code,
            'original error code',
            scenario.code,
          ),
        ),
      );
      expect(
        methods,
        scenario.cleanup ? ['POST', 'POST', 'DELETE'] : ['POST', 'POST'],
        reason: 'Delete only after a definite non-conflicting SQL rejection',
      );
    });
  }

  test('upload ownership mismatch is rejected before any request', () async {
    final client = clientFor(
      (_) async => throw StateError('Unexpected request'),
    );
    await expectLater(
      ProfessorRepository(client).uploadSharedFile(
        professorId: owner,
        courseId: course,
        title: 'Lecture',
        bytes: Uint8List.fromList([1]),
        fileName: 'lecture.pdf',
      ),
      throwsArgumentError,
    );
  });
}
