import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

// Phoenix 2.0.0 text frames used by the installed Realtime SDK.
String encodeFrame(Map<String, dynamic> frame) => jsonEncode([
  frame['join_ref'],
  frame['ref'],
  frame['topic'],
  frame['event'],
  frame['payload'],
]);

const _thread = 'b8300000-0000-4000-8000-000000000003';

class _Identity extends AuthController {
  @override
  AuthState build() => AuthState(
    user: User(
      id: 'actor',
      appMetadata: const {},
      userMetadata: const {},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
    ),
    profile: ProfileModel(
      id: 'actor',
      email: 'actor@example.invalid',
      fullName: 'Actor',
      roles: const [UserRole.regularStudent],
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    ),
    permissionCodes: const {'messaging.access'},
  );
}

Future<void> _until(bool Function() condition, String stage) async {
  final end = DateTime.now().add(const Duration(seconds: 5));
  while (!condition()) {
    if (DateTime.now().isAfter(end)) fail('Timed out waiting for $stage.');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  test(
    'message events reread protected history and dispose their scoped channel',
    () async {
      // Only the network boundaries are synthetic: SDK, providers and repository
      // are production code. This does not certify deployed Realtime delivery.
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final sockets = <WebSocket>[];
      final joins = <Map<String, dynamic>>[];
      var leaves = 0;
      var revision = 0;
      var reads = 0;
      var metadataReads = 0;
      var receiptRead = false;
      server.listen((request) async {
        final socket = await WebSocketTransformer.upgrade(request);
        sockets.add(socket);
        socket.listen((raw) {
          final wire = jsonDecode(raw as String) as List<dynamic>;
          expect(wire, hasLength(5));
          final frame = <String, dynamic>{
            'join_ref': wire[0],
            'ref': wire[1],
            'topic': wire[2],
            'event': wire[3],
            'payload': wire[4],
          };
          if (frame['event'] == 'phx_join') joins.add(frame);
          if (frame['event'] == 'phx_leave') leaves++;
          if (frame['event'] == 'phx_join' ||
              frame['event'] == 'phx_leave' ||
              frame['event'] == 'heartbeat') {
            final filters = (frame['payload'] as Map)['config'] as Map?;
            socket.add(
              encodeFrame({
                'topic': frame['topic'],
                'event': 'phx_reply',
                'ref': frame['ref'],
                'join_ref': frame['join_ref'],
                'payload': {
                  'status': 'ok',
                  'response': {
                    if (filters != null)
                      'postgres_changes': [
                        for (final filter
                            in filters['postgres_changes'] as List)
                          {...filter as Map, 'id': 7},
                      ],
                  },
                },
              }),
            );
          }
        });
      });
      final client = SupabaseClient(
        'http://127.0.0.1:${server.port}',
        'test-publishable-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/rpc/chat_message_details_batch')) {
            metadataReads++;
            return http.Response(
              jsonEncode([
                {
                  'id': 'message-$revision',
                  'details': {
                    'starred': false,
                    'can_delete_everyone': false,
                    'reactions': [],
                    'receipts_tracked': true,
                    'delivery_status': receiptRead ? 'read' : 'sent',
                  },
                },
              ]),
              200,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }
          reads++;
          expect(request.url.queryParameters['conversation_id'], 'eq.$_thread');
          return http.Response(
            jsonEncode([
              if (revision > 0)
                {
                  'id': 'message-$revision',
                  'conversation_id': _thread,
                  'sender_id': 'peer',
                  'content': 'Authoritative API record',
                  'created_at': '2026-10-29T12:00:00Z',
                  'status': 'sent',
                },
            ]),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          authControllerProvider.overrideWith(_Identity.new),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await client.dispose();
        for (final socket in sockets) {
          await socket.close();
        }
        await server.close(force: true);
      });
      final subscription = container.listen(
        messagesProvider(_thread),
        (_, _) {},
      );
      final metadataSubscription = container.listen(
        messageDetailsProvider(_thread),
        (_, _) {},
      );
      expect(await container.read(messagesProvider(_thread).future), isEmpty);
      await _until(
        () => joins.length == 2,
        'scoped history and receipt channel joins',
      );
      expect(reads, greaterThanOrEqualTo(1));
      await _until(
        () => client.getChannels().every((channel) => channel.isJoined),
        'socket acknowledgement',
      );
      expect(
        reads,
        1,
        reason:
            'A socket join is not a PostgreSQL subscription acknowledgement.',
      );
      Map<String, dynamic> joinFor(String table) => joins.singleWhere(
        (frame) =>
            (((frame['payload'] as Map)['config'] as Map)['postgres_changes']
                    as List)
                .single['table'] ==
            table,
      );
      final join = joinFor('conversations');
      final receiptJoin = joinFor('message_receipt_signals');
      void systemEvent(String status) => sockets.single.add(
        encodeFrame({
          'topic': join['topic'],
          'event': 'system',
          'join_ref': join['join_ref'],
          'ref': null,
          'payload': {'extension': 'postgres_changes', 'status': status},
        }),
      );
      systemEvent('ok');
      sockets.single.add(
        encodeFrame({
          'topic': receiptJoin['topic'],
          'event': 'system',
          'join_ref': receiptJoin['join_ref'],
          'ref': null,
          'payload': {'extension': 'postgres_changes', 'status': 'ok'},
        }),
      );
      await _until(() => reads >= 2, 'PostgreSQL subscription refresh');
      final filters =
          (join['payload'] as Map)['config']['postgres_changes'] as List;
      expect(filters.single['filter'], 'id=eq.$_thread');
      expect(filters.single['table'], 'conversations');
      final receiptFilters =
          (receiptJoin['payload'] as Map)['config']['postgres_changes'] as List;
      expect(receiptFilters.single['filter'], 'conversation_id=eq.$_thread');
      expect(receiptFilters.single['event'], 'UPDATE');
      revision = 1;
      sockets.single.add(
        encodeFrame({
          'topic': join['topic'],
          'event': 'postgres_changes',
          'join_ref': join['join_ref'],
          'ref': null,
          'payload': {
            'ids': [7],
            'data': {
              'schema': 'public',
              'table': 'conversations',
              'type': 'UPDATE',
              'commit_timestamp': '2026-10-29T12:00:00Z',
              'columns': [],
              'record': {'content': 'Never trust event content'},
              'old_record': {},
            },
          },
        }),
      );
      await _until(
        () =>
            container
                .read(messagesProvider(_thread))
                .asData
                ?.value
                .isNotEmpty ==
            true,
        'event refresh',
      );
      expect(
        container.read(messagesProvider(_thread)).requireValue.single.content,
        'Authoritative API record',
      );
      await _until(
        () =>
            container
                .read(messageDetailsProvider(_thread))
                .asData
                ?.value['message-1']
                ?.deliveryStatus
                ?.name ==
            'sent',
        'initial receipt metadata',
      );
      final historyReadsBeforeReceipt = reads;
      final metadataReadsBeforeReceipt = metadataReads;
      receiptRead = true;
      sockets.single.add(
        encodeFrame({
          'topic': receiptJoin['topic'],
          'event': 'postgres_changes',
          'join_ref': receiptJoin['join_ref'],
          'ref': null,
          'payload': {
            'ids': [7],
            'data': {
              'schema': 'public',
              'table': 'message_receipt_signals',
              'type': 'UPDATE',
              'commit_timestamp': '2026-11-01T00:00:00Z',
              'columns': [],
              'record': {'revision': 2},
              'old_record': {},
            },
          },
        }),
      );
      await _until(
        () =>
            container
                .read(messageDetailsProvider(_thread))
                .asData
                ?.value['message-1']
                ?.deliveryStatus
                ?.name ==
            'read',
        'protected receipt metadata refresh',
      );
      expect(metadataReads, greaterThan(metadataReadsBeforeReceipt));
      expect(
        reads,
        historyReadsBeforeReceipt,
        reason:
            'Receipt notifications must not reload history or discard older pages.',
      );
      systemEvent('error');
      await _until(
        () => container.read(messageChangesProvider(_thread)).hasError,
        'CDC error state',
      );
      final beforeReconnect = reads;
      systemEvent('ok');
      await _until(
        () => reads > beforeReconnect,
        'protected reread after CDC reconnect',
      );
      metadataSubscription.close();
      subscription.close();
      await _until(
        () => leaves > 0 && client.getChannels().isEmpty,
        'channel disposal',
      );
      expect(
        joins,
        hasLength(2),
        reason: 'Refreshing history must not resubscribe in a loop.',
      );
    },
  );
}
