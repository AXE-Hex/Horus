import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/features/feed/data/repositories/post_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const firstFeedUser = '11111111-1111-1111-1111-111111111111';
const secondFeedUser = '22222222-2222-2222-2222-222222222222';

class FeedTestBackend {
  bool grantMessaging = false;
  bool grantRead = true;
  bool holdFirstPage = false;
  String? holdPageOwner;
  Completer<void>? pageGate;
  Completer<void>? mutationGate;
  bool failMutation = false;
  String? gatedMutationPost;
  final requests = <http.Request>[];

  Future<http.Response> respond(http.Request request) async {
    requests.add(request);
    final actor =
        (request.headers['authorization'] ?? '').contains(secondFeedUser)
        ? secondFeedUser
        : firstFeedUser;
    final path = request.url.path;
    if (path.endsWith('/rpc/chat_outbox_supported')) {
      return http.Response(
        'false',
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }

    Object body;
    var status = 200;
    if (path.endsWith('/profiles')) {
      final id = request.url.queryParameters['id']!.substring(3);
      body = {
        'id': id,
        'full_name': 'Fixture $id',
        'college_id': 'college-$id',
        'department_id': 'department-$id',
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-01T00:00:00Z',
      };
    } else if (path.endsWith('/get_my_profile_private')) {
      body = [
        {'email': '$actor@horus.edu.eg', 'is_active': true, 'is_banned': false},
      ];
    } else if (path.endsWith('/can_access_messaging')) {
      body = grantMessaging;
    } else if (path.endsWith('/user_roles')) {
      body = [
        {
          'role_id': 'student-role',
          'expires_at': null,
          'role_definitions': {
            'id': 'student-role',
            'code': 'student',
            'priority': 1,
          },
        },
      ];
    } else if (path.endsWith('/role_permissions')) {
      body = [
        if (grantRead)
          {
            'role_id': 'student-role',
            'permissions': {'id': 'profile-read', 'code': 'profiles.read'},
          },
      ];
    } else if (path.endsWith('/posts') && request.method == 'GET') {
      final offset = int.parse(request.url.queryParameters['offset'] ?? '0');
      if ((offset > 0 || holdFirstPage) &&
          actor == holdPageOwner &&
          pageGate != null) {
        await pageGate!.future;
      }
      body = List.generate(
        offset == 0 ? 20 : 1,
        (i) => post(actor, offset + i),
      );
    } else if (path.endsWith('/post_comments') && request.method == 'GET') {
      body = [
        {
          'id': 'comment-$actor',
          'post_id':
              request.url.queryParameters['post_id']?.replaceFirst('eq.', '') ??
              'shared-post',
          'author_id': actor,
          'content': 'Comment $actor',
          'created_at': '2026-01-01T00:00:00Z',
          'updated_at': '2026-01-01T00:00:00Z',
        },
      ];
    } else if (path.endsWith('/post_likes') ||
        (path.endsWith('/posts') && request.method == 'DELETE')) {
      final postId = request.method == 'POST'
          ? (jsonDecode(request.body) as Map)['post_id']
          : request.url.queryParameters['id']?.replaceFirst('eq.', '');
      final gated = gatedMutationPost == null || gatedMutationPost == postId;
      if (gated && mutationGate != null) await mutationGate!.future;
      status = failMutation && gated ? 403 : 200;
      body = failMutation && gated
          ? {'code': '42501', 'message': 'Denied'}
          : <Object>[];
    } else {
      throw StateError('Unexpected fixture endpoint ${request.method} $path');
    }
    return http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
      request: request,
    );
  }

  static Map<String, Object> post(String actor, int index) => {
    'id': 'post-$actor-$index',
    'author_id': actor,
    'content': 'Post $actor $index',
    'media_urls': <String>[],
    'type': 'text',
    'created_at': '2026-01-01T00:00:00Z',
    'updated_at': '2026-01-01T00:00:00Z',
    'post_likes': <Object>[],
  };

  SupabaseClient createClient() => SupabaseClient(
    'http://127.0.0.1:1',
    'fixture-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient(respond),
    realtimeClientOptions: RealtimeClientOptions(
      transport: (_, _) => throw StateError('Synthetic realtime unavailable'),
    ),
  );
}

Future<void> recoverFeedUser(SupabaseClient client, String id) async {
  await client.auth.recoverSession(
    jsonEncode({
      'access_token': 'fixture-$id',
      'refresh_token': 'refresh-$id',
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'user': {
        'id': id,
        'email': '$id@horus.edu.eg',
        'aud': 'authenticated',
        'app_metadata': <String, Object>{},
        'user_metadata': <String, Object>{},
        'created_at': '2026-01-01T00:00:00Z',
      },
    }),
  );
}

Future<void> waitForFeedIdentity(ProviderContainer container, String id) async {
  for (var i = 0; i < 100; i++) {
    final auth = container.read(authControllerProvider);
    if (auth.isReady && auth.user?.id == id) return;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  throw StateError('Fixture identity did not become ready');
}

Future<ProviderContainer> feedTestContainer(
  SupabaseClient client, {
  PostRepository? repository,
}) async {
  final container = ProviderContainer(
    overrides: [
      supabaseClientProvider.overrideWithValue(client),
      if (repository != null)
        postRepositoryProvider.overrideWithValue(repository),
    ],
  );
  await recoverFeedUser(client, firstFeedUser);
  await waitForFeedIdentity(container, firstFeedUser);
  return container;
}
