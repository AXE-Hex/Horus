import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_video_checkpoints.dart'
    show AcademicDraftVideoCheckpoints;
import 'package:horus/features/academic/data/repositories/academic_draft_video_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'course_file_repository_test.dart' show clientFor, response;

const chunkBytes = 6 * 1024 * 1024;
const owner = '22222222-2222-2222-2222-222222222222';
const uploadPath = '/storage/v1/upload/resumable';

class _BoundedSource extends XFile {
  _BoundedSource(super.bytes) : super.fromData(name: 'lecture.mp4');

  @override
  Stream<Uint8List> openRead([int? start, int? end]) {
    expect(start, isNotNull);
    expect(end, isNotNull);
    expect(end! - start!, lessThanOrEqualTo(chunkBytes));
    return super.openRead(start, end);
  }

  @override
  Future<Uint8List> readAsBytes() async =>
      fail('Course video upload must never read the entire file');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final scenario in [
    'pause',
    'lost acknowledgement',
    'process restart',
    'replacement restart',
  ]) {
    test('video resumes the same upload after $scenario', () async {
      final droppedResponse = scenario == 'lost acknowledgement';
      final replacement = scenario == 'replacement restart';
      final restart = scenario == 'process restart' || replacement;
      final previous = replacement
          ? '77777777-7777-4777-8777-777777777777'
          : null;
      const id = '33333333-3333-3333-3333-333333333333';
      const scope = (
        owner: owner,
        authority: 'synthetic-course-staff',
        courseId: '11111111-1111-1111-1111-111111111111',
        folderId: '44444444-4444-4444-4444-444444444444',
      );
      final bytes = Uint8List(chunkBytes + 17);
      final upload = AcademicDraftVideoUpload(
        target: (
          courseId: '11111111-1111-1111-1111-111111111111',
          folderId: '44444444-4444-4444-4444-444444444444',
          fileId: id,
          title: 'Lecture',
        ),
        file: _BoundedSource(bytes),
        byteCount: bytes.length,
        owner: owner,
        checkpointScope: scope,
        previousFileId: previous,
      );
      var reservations = 0;
      var replacements = 0;
      var verified = 0;
      final client = clientFor((request) async {
        if (request.url.path.endsWith('/prepare_course_material_replacement')) {
          expect(replacement, isTrue);
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['p_previous_file_id'], previous);
          expect(body['p_upload_id'], id);
          expect(body['p_folder_id'], scope.folderId);
          replacements++;
          return response(request, false);
        }
        if (request.url.path.endsWith('/reserve_academic_draft_upload')) {
          reservations++;
          expect(replacements, replacement ? reservations : 0);
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['p_file_id'], id);
          expect(body['p_mime_type'], 'video/mp4');
          expect(body['p_byte_count'], bytes.length);
          return response(request, false);
        }
        expect(request.url.path, '/functions/v1/academic-draft-upload');
        expect(request.headers['x-horus-upload-action'], 'finish-video');
        verified++;
        return response(request, {'id': id});
      });
      await client.auth.setInitialSession(
        jsonEncode({
          'access_token': 'synthetic-token',
          'token_type': 'bearer',
          'user': {
            'id': owner,
            'app_metadata': {},
            'user_metadata': {},
            'aud': 'authenticated',
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      var starts = 0;
      var offset = 0;
      final sentOffsets = <int>[];
      final transport = MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer synthetic-token');
        expect(request.headers['tus-resumable'], '1.0.0');
        if (request.method == 'POST') {
          starts++;
          expect(request.url.path, uploadPath);
          return http.Response(
            '',
            201,
            headers: {'location': '$uploadPath/fixture'},
          );
        }
        if (request.method == 'HEAD') {
          return http.Response('', 200, headers: {'upload-offset': '$offset'});
        }
        expect(request.method, 'PATCH');
        expect(request.url.path, '$uploadPath/fixture');
        expect(request.headers['upload-offset'], '$offset');
        sentOffsets.add(offset);
        expect(request.bodyBytes.length, offset == 0 ? chunkBytes : 17);
        offset += request.bodyBytes.length;
        if (droppedResponse && offset == chunkBytes) {
          // Storage committed the bytes but the response never arrived.
          throw http.ClientException('Synthetic connection loss');
        }
        return http.Response('', 204, headers: {'upload-offset': '$offset'});
      });
      addTearDown(transport.close);
      FlutterSecureStorage.setMockInitialValues({});
      final origin = Uri.parse('http://localhost:54321');
      AcademicDraftVideoRepository createRepository() =>
          AcademicDraftVideoRepository(
            client,
            transport,
            origin: origin,
            publicKey: 'test-public-key',
            checkpoints: restart ? AcademicDraftVideoCheckpoints(origin) : null,
          );
      final repository = createRepository();
      final paused = Completer<void>();
      await expectLater(
        repository.upload(
          upload,
          pause: paused,
          ownsScope: () => true,
          onProgress: (progress) {
            if (!droppedResponse && progress != null && progress > 0) {
              paused.complete();
            }
          },
          onFinalizing: () => fail('Pausing may not finalize'),
        ),
        droppedResponse
            ? throwsA(isA<http.ClientException>())
            : throwsA(isA<DraftVideoPaused>()),
      );
      expect(sentOffsets, [0]);
      expect(verified, 0);
      final resumedRepository = restart ? createRepository() : repository;
      var resumedUpload = upload;
      if (restart) {
        final restored = await resumedRepository.pending(scope);
        expect(restored?.target, upload.target);
        expect(restored?.previousFileId, previous);
        expect(
          await resumedRepository.pending((
            owner: 'different-account',
            authority: scope.authority,
            courseId: scope.courseId,
            folderId: scope.folderId,
          )),
          isNull,
        );
        expect(
          await resumedRepository.pending((
            owner: owner,
            authority: 'changed-grants',
            courseId: scope.courseId,
            folderId: scope.folderId,
          )),
          isNull,
        );
        AcademicDraftVideoUpload reselect(Uint8List source) =>
            AcademicDraftVideoUpload(
              target: restored!.target,
              file: _BoundedSource(source),
              byteCount: source.length,
              owner: owner,
              checkpointScope: scope,
              resume: restored,
              previousFileId: restored.previousFileId,
            );
        final different = Uint8List.fromList(bytes)..[0] = 1;
        await expectLater(
          resumedRepository.upload(
            reselect(different),
            pause: Completer<void>(),
            ownsScope: () => true,
            onProgress: (_) => fail('Changed file must not be transferred'),
            onFinalizing: () => fail('Changed file must not finalize'),
          ),
          throwsA(isA<DraftVideoSourceChanged>()),
        );
        expect(reservations, 1);
        expect(sentOffsets, [0]);
        resumedUpload = reselect(bytes);
      }
      await resumedRepository.upload(
        resumedUpload,
        pause: Completer<void>(),
        ownsScope: () => true,
        onProgress: (_) {},
        onFinalizing: () => expect(offset, bytes.length),
      );
      expect(starts, 1);
      expect(reservations, 2);
      expect(replacements, replacement ? 2 : 0);
      expect(sentOffsets, [0, chunkBytes]);
      expect(verified, 1);
      expect(await resumedRepository.pending(scope), isNull);
    });
  }

  test(
    'permanent discard sends only the exact authenticated draft action',
    () async {
      final upload = AcademicDraftVideoUpload(
        target: (
          courseId: '11111111-1111-1111-1111-111111111111',
          folderId: '44444444-4444-4444-4444-444444444444',
          fileId: '33333333-3333-3333-3333-333333333333',
          title: 'Pending video',
        ),
        file: _BoundedSource(Uint8List(1)),
        byteCount: 1,
        owner: owner,
      );
      var calls = 0;
      final client = clientFor((request) async {
        calls++;
        expect(request.method, 'POST');
        expect(request.url.path, '/functions/v1/academic-draft-upload');
        expect(request.headers['x-horus-upload-action'], 'discard-video');
        final payload = jsonDecode(
          Uri.decodeComponent(request.headers['x-horus-upload']!),
        );
        expect(payload, {
          'courseId': upload.target.courseId,
          'folderId': upload.target.folderId,
          'fileId': upload.target.fileId,
          'title': upload.target.title,
        });
        return response(request, {'id': upload.target.fileId});
      });
      final transport = MockClient(
        (_) async => fail('Discard may not transfer file bytes'),
      );
      addTearDown(transport.close);
      final repository = AcademicDraftVideoRepository(
        client,
        transport,
        origin: Uri.parse('http://localhost:54321'),
        publicKey: 'test-public-key',
      );
      Future<void> setActor(String actor) => client.auth.setInitialSession(
        jsonEncode({
          'access_token': 'synthetic-token',
          'token_type': 'bearer',
          'user': {
            'id': actor,
            'app_metadata': {},
            'user_metadata': {},
            'aud': 'authenticated',
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      await setActor(owner);
      await repository.discard(upload, ownsScope: () => true);
      expect(calls, 1);
      await setActor('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');
      expect(
        () => repository.discard(upload, ownsScope: () => true),
        throwsA(isA<DraftVideoPaused>()),
      );
      expect(calls, 1);
    },
  );
  for (final mode in ['terminated', 'expired', 'scope changed']) {
    test('restored discard handles a transfer that is $mode', () async {
      const scope = (
        owner: owner,
        authority: 'synthetic-course-staff',
        courseId: '11111111-1111-1111-1111-111111111111',
        folderId: '44444444-4444-4444-4444-444444444444',
      );
      const fileId = '33333333-3333-3333-3333-333333333333';
      final origin = Uri.parse('http://localhost:54321');
      final location = origin.resolve('$uploadPath/owned-transfer');
      final checkpoint = DraftVideoCheckpoint(
        target: (
          courseId: scope.courseId,
          folderId: scope.folderId,
          fileId: fileId,
          title: 'Pending video',
        ),
        byteCount: chunkBytes + 10,
        digest: 'a' * 64,
        location: location,
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );
      FlutterSecureStorage.setMockInitialValues({});
      final checkpoints = AcademicDraftVideoCheckpoints(origin);
      await checkpoints.save(scope, checkpoint);
      final calls = <String>[];
      var hasScope = true;
      final client = clientFor((request) async {
        expect(request.headers['x-horus-upload-action'], 'discard-video');
        calls.add('discard');
        return response(request, {'id': fileId});
      });
      await client.auth.setInitialSession(
        jsonEncode({
          'access_token': 'synthetic-token',
          'token_type': 'bearer',
          'user': {
            'id': owner,
            'aud': 'authenticated',
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      final transport = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url, location);
        expect(request.headers['authorization'], 'Bearer synthetic-token');
        expect(request.headers['tus-resumable'], '1.0.0');
        expect(request.followRedirects, isFalse);
        expect(request.bodyBytes, isEmpty);
        calls.add('terminate');
        if (mode == 'scope changed') hasScope = false;
        return http.Response('', mode == 'expired' ? 404 : 204);
      });
      addTearDown(transport.close);
      final repository = AcademicDraftVideoRepository(
        client,
        transport,
        origin: origin,
        publicKey: 'test-public-key',
        checkpoints: checkpoints,
      );
      final action = repository.discardPending(
        scope,
        checkpoint,
        ownsScope: () => hasScope,
      );
      if (mode == 'scope changed') {
        await expectLater(action, throwsA(isA<DraftVideoPaused>()));
        expect(calls, ['terminate']);
        expect((await repository.pending(scope))?.target.fileId, fileId);
      } else {
        await action;
        expect(calls, ['terminate', 'discard']);
        expect(await repository.pending(scope), isNull);
      }
    });
  }
  for (final condition in ['missing', 'already staged', 'permission denied']) {
    test('expired checkpoint recovery when the video is $condition', () async {
      const id = '33333333-3333-3333-3333-333333333333';
      final target = (
        courseId: '11111111-1111-1111-1111-111111111111',
        folderId: '44444444-4444-4444-4444-444444444444',
        fileId: id,
        title: 'Recorded lecture',
      );
      final origin = Uri.parse('http://localhost:54321');
      final bytes = Uint8List.fromList([1, 2, 3]);
      final checkpoint = DraftVideoCheckpoint(
        target: target,
        byteCount: bytes.length,
        digest: sha256.convert(bytes).toString(),
        location: origin.resolve('$uploadPath/expired-transfer'),
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );
      final actions = <String>[];
      final client = clientFor((request) async {
        if (request.url.path.endsWith('/reserve_academic_draft_upload')) {
          actions.add('reserve');
          return response(request, false);
        }
        expect(request.headers['x-horus-upload-action'], 'finish-video');
        actions.add('verify');
        if (condition == 'missing' && !actions.contains('patch new')) {
          return http.Response(
            '{"code":"upload_incomplete"}',
            409,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }
        return response(request, {'id': id});
      });
      await client.auth.setInitialSession(
        jsonEncode({
          'access_token': 'synthetic-token',
          'token_type': 'bearer',
          'user': {
            'id': owner,
            'aud': 'authenticated',
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      final transport = MockClient((request) async {
        final old = request.url == checkpoint.location;
        if (request.method == 'POST') {
          actions.add('start new');
          return http.Response(
            '',
            201,
            headers: {'location': '$uploadPath/new-transfer'},
          );
        }
        if (request.method == 'HEAD') {
          actions.add(old ? 'head old' : 'head new');
          if (old) {
            return http.Response(
              '',
              condition == 'permission denied' ? 403 : 410,
            );
          }
          return http.Response('', 200, headers: {'upload-offset': '0'});
        }
        expect(request.method, 'PATCH');
        expect(request.url.path, '$uploadPath/new-transfer');
        expect(request.bodyBytes, bytes);
        actions.add('patch new');
        return http.Response('', 204, headers: {'upload-offset': '3'});
      });
      addTearDown(transport.close);
      final repository = AcademicDraftVideoRepository(
        client,
        transport,
        origin: origin,
        publicKey: 'test-public-key',
      );
      final operation = repository.upload(
        AcademicDraftVideoUpload(
          target: target,
          file: _BoundedSource(bytes),
          byteCount: bytes.length,
          owner: owner,
          resume: checkpoint,
        ),
        pause: Completer<void>(),
        ownsScope: () => true,
        onProgress: (_) {},
        onFinalizing: () {},
      );
      if (condition == 'permission denied') {
        await expectLater(operation, throwsA(isA<http.ClientException>()));
        expect(actions, ['reserve', 'head old']);
      } else {
        await operation;
        expect(actions, [
          'reserve',
          'head old',
          'verify',
          if (condition == 'missing') ...[
            'start new',
            'head new',
            'patch new',
            'verify',
          ],
        ]);
      }
    });
  }
}
