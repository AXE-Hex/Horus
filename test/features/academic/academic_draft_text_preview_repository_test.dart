import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/domain/academic_draft_text_format.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'course_file_repository_test.dart' show clientFor, file, response;

AcademicDraftFolderRepository _repository() => AcademicDraftFolderRepository(
  clientFor((request) async {
    if (request.url.path.endsWith('resolve_academic_draft_file_blob')) {
      expect(jsonDecode(request.body), {'p_file_id': file});
      return response(request, file);
    }
    expect(jsonDecode(request.body), {'expiresIn': 60});
    return response(request, {
      'signedURL': '/object/sign/academic_drafts/$file?token=fixture',
    });
  }),
);

void main() {
  test('recognizes only supported draft text extensions', () {
    expect(
      AcademicDraftTextFormat.fromName('outline.TXT'),
      AcademicDraftTextFormat.plain,
    );
    expect(
      AcademicDraftTextFormat.fromName('records.CsV'),
      AcademicDraftTextFormat.csv,
    );
    expect(
      AcademicDraftTextFormat.fromName('readme.Markdown'),
      AcademicDraftTextFormat.markdown,
    );
    expect(
      AcademicDraftTextFormat.fromName('readme.md'),
      AcademicDraftTextFormat.markdown,
    );
    expect(AcademicDraftTextFormat.fromName('readme.md.pdf'), isNull);
    expect(AcademicDraftTextFormat.fromMime('text/html'), isNull);
  });

  test('downloads the authorized object with the matching extension', () async {
    final url = await _repository().downloadTextUrl(
      file,
      AcademicDraftTextFormat.csv,
    );
    expect(url.queryParameters, {'token': 'fixture', 'download': '$file.csv'});
  });

  test(
    'renders markup literally and truncates only between code points',
    () async {
      const first = '<img src="external.example">\nالعربية 資料';
      final beyondPreview = '\uFEFF$first${'🙂' * 8192}';
      final transport = MockClient((request) async {
        expect(
          request.url.path,
          '/storage/v1/object/sign/academic_drafts/$file',
        );
        expect(request.headers.containsKey('Authorization'), isFalse);
        expect(request.followRedirects, isFalse);
        return http.Response.bytes(
          utf8.encode(beyondPreview),
          200,
          headers: {'content-type': 'text/markdown; charset=UTF-8'},
        );
      });
      addTearDown(transport.close);
      final preview = await _repository().previewText(
        file,
        format: AcademicDraftTextFormat.markdown,
        transport: transport,
        isCurrent: () => true,
      );
      expect(preview.text, startsWith(first));
      expect(preview.text.runes.length, 8192);
      expect(preview.text, endsWith('🙂'));
      expect(preview.truncated, isTrue);
    },
  );

  for (final challenge in ['wrong MIME', 'oversized', 'identity switched']) {
    test('refuses text preview when $challenge', () async {
      final transport = MockClient((_) async {
        if (challenge == 'identity switched') {
          fail('Stale identity fetched private bytes');
        }
        return http.Response.bytes(
          challenge == 'oversized'
              ? Uint8List(AcademicDraftTextFormat.maxBytes + 1)
              : utf8.encode('Synthetic text'),
          200,
          headers: {
            'content-type': challenge == 'wrong MIME'
                ? 'text/html'
                : 'text/plain',
          },
        );
      });
      addTearDown(transport.close);
      await expectLater(
        _repository().previewText(
          file,
          format: AcademicDraftTextFormat.plain,
          transport: transport,
          isCurrent: () => challenge != 'identity switched',
        ),
        throwsA(isA<AppException>()),
      );
    });
  }
}
