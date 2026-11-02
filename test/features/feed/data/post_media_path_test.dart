import 'dart:typed_data';

import 'package:http/http.dart' as http;
import '../support/feed_test_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/feed/data/repositories/post_repository.dart';

class _UploadBackend extends FeedTestBackend {
  http.Request? upload;

  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.contains('/storage/v1/object/post_media/')) {
      upload = request;
      return http.Response(
        '{"Key":"post_media/fixture"}',
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }
    return super.respond(request);
  }
}

void main() {
  test(
    'post media object path binds upload to user and normalized extension',
    () {
      final path = postMediaObjectPath(
        userId: 'authenticated-user',
        timestamp: DateTime.fromMillisecondsSinceEpoch(123456),
        extension: '.PNG',
      );

      expect(path, 'authenticated-user/123456.png');
      expect(path.split('/').first, 'authenticated-user');
      expect(
        postMediaObjectPath(
          userId: 'authenticated-user',
          timestamp: DateTime.fromMillisecondsSinceEpoch(123456),
          extension: '',
        ),
        'authenticated-user/123456',
      );
    },
  );
  test(
    'binary upload uses the signed-in user path and selected media type',
    () async {
      final backend = _UploadBackend();
      final client = backend.createClient();
      try {
        await recoverFeedUser(client, firstFeedUser);
        final path = await PostRepository(client).uploadMediaBytes(
          Uint8List.fromList([1, 2, 3]),
          fileName: 'photo.PNG',
          contentType: 'image/png',
        );
        expect(path, startsWith('$firstFeedUser/'));
        expect(path, endsWith('.png'));
        expect(backend.upload?.url.path, endsWith('/post_media/$path'));
        expect(backend.upload?.body, contains('image/png'));
      } finally {
        await client.dispose();
      }
    },
  );
  test(
    'binary upload infers a supported image type when the picker omits it',
    () async {
      final backend = _UploadBackend();
      final client = backend.createClient();
      try {
        await recoverFeedUser(client, firstFeedUser);
        await PostRepository(client).uploadMediaBytes(
          Uint8List.fromList([1, 2, 3]),
          fileName: 'photo.PNG',
        );
        expect(backend.upload?.body, contains('image/png'));
      } finally {
        await client.dispose();
      }
    },
  );
}
