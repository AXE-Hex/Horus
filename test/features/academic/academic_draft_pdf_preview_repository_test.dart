import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'course_file_repository_test.dart' show clientFor, file, response;

final _bytes = utf8.encode('%PDF-1.7\nSynthetic fixture\n');

void main() {
  test(
    'opens only the signed project object and transfers the PDF bytes',
    () async {
      final requests = <String>[];
      final client = clientFor((request) async {
        requests.add(request.url.path);
        if (request.url.path.endsWith('resolve_academic_draft_file_blob')) {
          expect(jsonDecode(request.body), {'p_file_id': file});
          return response(request, file);
        }
        expect(jsonDecode(request.body), {'expiresIn': 60});
        return response(request, {
          'signedURL': '/object/sign/academic_drafts/$file?token=fixture',
        });
      });
      final transport = MockClient((request) async {
        expect(request.url.origin, 'http://localhost:54321');
        expect(
          request.url.path,
          '/storage/v1/object/sign/academic_drafts/$file',
        );
        expect(request.method, 'GET');
        expect(request.followRedirects, isFalse);
        expect(request.headers['authorization'], isNull);
        return http.Response.bytes(
          _bytes,
          200,
          headers: {'content-type': 'application/pdf'},
        );
      });
      addTearDown(transport.close);
      final bytes = await AcademicDraftFolderRepository(
        client,
      ).previewPdf(file, transport: transport, isCurrent: () => true);
      expect(bytes, _bytes);
      expect(requests, [
        '/rest/v1/rpc/resolve_academic_draft_file_blob',
        '/storage/v1/object/sign/academic_drafts/$file',
      ]);
    },
  );

  for (final status in [
    'wrong format',
    'oversized',
    'redirect',
    'scope changed',
  ]) {
    test('refuses a $status PDF response', () async {
      var current = true;
      final client = clientFor((request) async {
        if (request.url.path.endsWith('resolve_academic_draft_file_blob')) {
          return response(request, file);
        }
        if (status == 'scope changed') current = false;
        return response(request, {
          'signedURL': '/object/sign/academic_drafts/$file?token=fixture',
        });
      });
      final transport = MockClient((request) async {
        if (status == 'scope changed') fail('Stale identity requested bytes');
        return http.Response.bytes(
          status == 'oversized'
              ? Uint8List(
                  AcademicDraftFolderRepository.maxBufferedUploadBytes + 1,
                )
              : _bytes,
          status == 'redirect' ? 302 : 200,
          headers: {
            'content-type': status == 'wrong format'
                ? 'text/html'
                : 'application/pdf',
          },
        );
      });
      addTearDown(transport.close);
      await expectLater(
        AcademicDraftFolderRepository(
          client,
        ).previewPdf(file, transport: transport, isCurrent: () => current),
        throwsA(isA<AppException>()),
      );
    });
  }
}
