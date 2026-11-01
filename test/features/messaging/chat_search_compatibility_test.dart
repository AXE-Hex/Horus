import 'package:horus/features/shared/data/models/shared_records.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';

void main() {
  for (final code in ['PGRST202', '42883']) {
    test(
      'missing search RPC $code uses scoped literal, paginated RLS reads',
      () async {
        final requests = <http.Request>[];
        final client = SupabaseClient(
          'http://localhost:54321',
          'public-test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            requests.add(request);
            if (request.url.path.contains('/rpc/')) {
              return http.Response(
                jsonEncode({'code': code, 'message': 'Search RPC absent'}),
                404,
                request: request,
              );
            }
            return http.Response(
              jsonEncode([
                {
                  'id': 'old-message',
                  'conversation_id': 'authorized-thread',
                  'sender_id': 'peer',
                  'content': r'Older hi 100%_\ record',
                  'status': 'sent',
                  'created_at': '2025-01-01T10:00:00Z',
                },
              ]),
              200,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }),
        );
        addTearDown(client.dispose);
        final messages = await ConversationRepository(
          client,
        ).searchMessages('authorized-thread', r'  hi 100%_\  ', offset: 30);
        expect(messages.single.content, contains('Older hi'));
        final filters = requests.last.url.queryParameters;
        expect(filters['conversation_id'], 'eq.authorized-thread');
        expect(filters['deleted_at'], 'is.null');
        expect(filters['content'], r'ilike.%hi 100\%\_\\%');
        expect(filters['offset'], '30');
        expect(filters['limit'], '30');
        expect(filters['order'], 'created_at.desc.nullslast,id.desc.nullslast');
      },
    );
  }
  for (final (code, status) in [('42501', 403), ('XX000', 500)]) {
    test(
      'search $code propagates failure and never bypasses the RPC denial',
      () async {
        var reads = 0;
        final client = SupabaseClient(
          'http://localhost:54321',
          'public-test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            if (!request.url.path.contains('/rpc/')) reads++;
            return http.Response(
              jsonEncode({'code': code, 'message': 'Unavailable'}),
              status,
              request: request,
            );
          }),
        );
        addTearDown(client.dispose);
        await expectLater(
          ConversationRepository(client).searchMessages('thread', 'hi'),
          throwsA(
            isA<PostgrestException>().having(
              (e) => e.code,
              'server code',
              code,
            ),
          ),
        );
        expect(reads, 0);
      },
    );
  }
  for (final visible in [true, false]) {
    test(
      'older-schema message actions require an authorized record reread: $visible',
      () async {
        final requests = <http.Request>[];
        final client = SupabaseClient(
          'http://localhost:54321',
          'public-test-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            requests.add(request);
            if (request.url.path.contains('/rpc/')) {
              return http.Response(
                jsonEncode({
                  'code': 'PGRST202',
                  'message': 'Metadata RPC absent',
                }),
                404,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
            return http.Response(
              jsonEncode([
                if (visible)
                  {
                    'id': 'message',
                    'conversation_id': 'thread',
                    'sender_id': 'peer',
                    'content': 'Protected reply',
                    'created_at': '2026-11-01T01:00:00Z',
                    'status': 'sent',
                  },
              ]),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        addTearDown(client.dispose);
        final message = MessageRecord(
          id: 'message',
          conversationId: 'thread',
          senderId: 'peer',
          content: 'Protected reply',
          status: MessageStatus.sent,
          isEdited: false,
          createdAt: DateTime.utc(2026, 11, 1, 1),
        );
        final result = ConversationRepository(client).messageDetails(message);
        if (visible) {
          final details = await result;
          expect(details.actionsAvailable, isFalse);
          expect(details.receiptInfoAvailable, isFalse);
          expect(details.canDeleteEveryone, isFalse);
        } else {
          await expectLater(result, throwsStateError);
        }
        expect(
          requests.last.url.queryParameters['conversation_id'],
          'eq.thread',
        );
        expect(requests.last.url.queryParameters['id'], 'eq.message');
        expect(
          requests.last.url.queryParameters['created_at'],
          startsWith('eq.2026-11-01'),
        );
      },
    );
  }
}
