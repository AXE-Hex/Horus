import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const actor = '11111111-1111-4111-8111-111111111111';
const thread = '22222222-2222-4222-8222-222222222222';
final timestamp = DateTime.utc(2026, 1, 1).toIso8601String();
Map<String, Object?> message() => {
  'id': 'message',
  'conversation_id': thread,
  'sender_id': actor,
  'content': 'Hello',
  'status': 'sent',
  'is_edited': false,
  'created_at': timestamp,
};
http.Response result(http.Request request, Object body, [int status = 200]) =>
    http.Response(
      jsonEncode(body),
      status,
      request: request,
      headers: {'content-type': 'application/json'},
    );

Future<SupabaseClient> clientFor(
  Future<http.Response> Function(http.Request) handler, {
  bool signedIn = true,
}) async {
  final client = SupabaseClient(
    'http://localhost:54321',
    'fixture-public-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient(handler),
  );
  addTearDown(client.dispose);
  if (signedIn) {
    await client.auth.recoverSession(
      jsonEncode({
        'access_token': 'fixture-access',
        'refresh_token': 'fixture-refresh',
        'token_type': 'bearer',
        'expires_in': 3600,
        'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
        'user': {
          'id': actor,
          'aud': 'authenticated',
          'app_metadata': {},
          'user_metadata': {},
          'created_at': timestamp,
        },
      }),
    );
  }
  return client;
}

void main() {
  test('signed-out inbox never queries the backend', () async {
    var reads = 0;
    final client = await clientFor((request) async {
      reads++;
      return result(request, []);
    }, signedIn: false);
    expect(await ConversationRepository(client).getConversations(), isEmpty);
    expect(reads, 0);
  });

  test(
    'message history requests only the selected thread and bounded nondeleted rows',
    () async {
      final client = await clientFor((request) async {
        expect(request.url.path, '/rest/v1/messages');
        expect(request.url.queryParameters['conversation_id'], 'eq.$thread');
        expect(request.url.queryParameters['deleted_at'], 'is.null');
        expect(request.url.queryParameters['limit'], '50');
        expect(request.url.queryParameters['created_at'], 'lt.$timestamp');
        return result(request, [message()]);
      });
      final messages = await ConversationRepository(
        client,
      ).getMessages(thread, before: DateTime.utc(2026));
      expect(messages.single.content, 'Hello');
    },
  );

  test(
    'history cursor includes same-timestamp messages with lower ids',
    () async {
      final client = await clientFor((request) async {
        expect(
          request.url.queryParameters['or'],
          '(created_at.lt.$timestamp,and(created_at.eq.$timestamp,id.lt.$thread))',
        );
        expect(
          request.url.queryParameters['order'],
          'created_at.desc.nullslast,id.desc.nullslast',
        );
        return result(request, [message()]);
      });
      final messages = await ConversationRepository(
        client,
      ).getMessages(thread, before: DateTime.utc(2026), beforeId: thread);
      expect(messages, hasLength(1));
    },
  );

  test('invalid pagination cursor is rejected without querying', () async {
    var reads = 0;
    final client = await clientFor((request) async {
      reads++;
      return result(request, []);
    });
    await expectLater(
      ConversationRepository(client).getMessages(
        thread,
        before: DateTime.utc(2026),
        beforeId: 'invalid,filter',
      ),
      throwsArgumentError,
    );
    expect(reads, 0);
  });

  test(
    'sending uses the current identity and confirmed typed database response',
    () async {
      final client = await clientFor((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/messages');
        expect(jsonDecode(request.body), {
          'conversation_id': thread,
          'sender_id': actor,
          'content': 'Hello',
        });
        return result(request, message(), 201);
      });
      final sent = await ConversationRepository(
        client,
      ).sendMessage(conversationId: thread, content: '  Hello  ');
      expect(sent.senderId, actor);
      expect(sent.conversationId, thread);
    },
  );

  test(
    'RLS refusal propagates as failure instead of simulated send success',
    () async {
      final client = await clientFor(
        (request) async =>
            result(request, {'code': '42501', 'message': 'denied'}, 403),
      );
      await expectLater(
        ConversationRepository(
          client,
        ).sendMessage(conversationId: thread, content: 'Hello'),
        throwsA(isA<PostgrestException>()),
      );
    },
  );
}
