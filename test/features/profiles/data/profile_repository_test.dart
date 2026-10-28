import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/profiles/data/repositories/profile_repository.dart';
import 'package:horus/features/profiles/domain/profile_changes.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../support/supabase_session.dart';

const _changes = ProfileChanges(
  fullName: 'Test User',
  phone: '123',
  bio: 'Bio',
);

SupabaseClient _client(Future<http.Response> Function(http.Request) handler) {
  final client = SupabaseClient(
    'http://localhost:54321',
    'test-public-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient(handler),
  );
  addTearDown(client.dispose);
  return client;
}

void main() {
  test('profile update preserves RPC payload and initiating session', () async {
    final pending = Completer<http.Response>();
    final requests = <http.Request>[];
    final client = _client((request) {
      requests.add(request);
      return pending.future;
    });
    await restoreTestSession(client, 'first');
    final saving = ProfileRepository(
      client,
    ).updateOwnProfile('first', _changes);
    await Future<void>.delayed(Duration.zero);
    await restoreTestSession(client, 'second');
    pending.complete(http.Response('', 204, request: requests.single));
    await saving;
    expect(requests.single.url.path, '/rest/v1/rpc/update_my_profile');
    expect(requests.single.headers['Authorization'], 'Bearer first-token');
    expect(jsonDecode(requests.single.body), {
      'p_full_name': 'Test User',
      'p_phone': '123',
      'p_bio': 'Bio',
    });
  });

  for (final userId in [null, 'another']) {
    test('missing or mismatched session never writes: $userId', () async {
      var writes = 0;
      final client = _client((request) async {
        writes++;
        return http.Response('null', 200);
      });
      if (userId != null) await restoreTestSession(client, userId);
      final repository = ProfileRepository(client);
      await expectLater(
        repository.updateOwnProfile('owner', _changes),
        throwsA(isA<SecurityException>()),
      );
      await expectLater(
        repository.uploadAvatar(
          'owner',
          bytes: Uint8List(1),
          fileName: 'avatar.png',
        ),
        throwsA(isA<SecurityException>()),
      );
      expect(writes, 0);
    });
  }

  test('avatar upload is owner-scoped and pins its authorization', () async {
    final requests = <http.Request>[];
    final client = _client((request) async {
      requests.add(request);
      return http.Response(
        '{"Key":"avatars/owner/image.png"}',
        200,
        request: request,
      );
    });
    await restoreTestSession(client, 'owner');
    final url = await ProfileRepository(client).uploadAvatar(
      'owner',
      bytes: Uint8List.fromList([1, 2, 3]),
      fileName: 'avatar.png',
    );
    expect(
      requests.single.url.path,
      startsWith('/storage/v1/object/avatars/owner/'),
    );
    expect(requests.single.url.path, endsWith('.png'));
    expect(requests.single.headers['Authorization'], 'Bearer owner-token');
    expect(url, contains('/storage/v1/object/public/avatars/owner/'));
  });

  test(
    'backend denial is propagated rather than reported as success',
    () async {
      final client = _client(
        (request) async => http.Response(
          '{"code":"42501","message":"forbidden"}',
          403,
          request: request,
          headers: {'content-type': 'application/json'},
        ),
      );
      await restoreTestSession(client, 'owner');
      await expectLater(
        ProfileRepository(client).updateOwnProfile('owner', _changes),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
        ),
      );
    },
  );
}
