import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/messaging/data/models/chat_presence.dart';
import 'package:horus/features/messaging/data/repositories/chat_presence_repository.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  test(
    'actual cross-device Invisible/DND presence does not leak read activity',
    () async {
      final status =
          jsonDecode(
                File(
                  const String.fromEnvironment('HORUS_LOCAL_STATUS_FILE'),
                ).readAsStringSync(),
              )
              as Map;
      final credentials =
          jsonDecode(
                File(
                  const String.fromEnvironment('HORUS_LOCAL_CREDENTIALS_FILE'),
                ).readAsStringSync(),
              )
              as Map;
      expect(status['API_URL'], 'http://127.0.0.1:57321');
      final clients = <SupabaseClient>[];
      SupabaseClient make(String key) {
        final c = SupabaseClient(
          status['API_URL'] as String,
          status[key] as String,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        clients.add(c);
        return c;
      }

      Future<SupabaseClient> login(String key) async {
        final c = make('ANON_KEY');
        await c.auth.signInWithPassword(
          email: credentials[key]['email'] as String,
          password: credentials[key]['password'] as String,
        );
        return c;
      }

      final admin = make('SERVICE_ROLE_KEY');
      final sender = await login('student');
      final recipient = await login('professor');
      final secondDevice = await login('professor');
      final peer = recipient.auth.currentUser!.id;
      final presence = ChatPresenceRepository(recipient);
      final otherPresence = ChatPresenceRepository(secondDevice);
      final observer = ChatPresenceRepository(sender);
      final before = await presence.preferences();
      final conversation = const Uuid().v4();
      final connectionA = const Uuid().v4();
      final connectionB = const Uuid().v4();
      RealtimeChannel? channel;
      final events = <PostgresChangePayload>[];
      final joined = Completer<void>();
      try {
        await admin.from('conversations').insert({
          'id': conversation,
          'created_by': sender.auth.currentUser!.id,
          'is_group': false,
        });
        await admin
            .from('conversation_members')
            .insert(
              [sender.auth.currentUser!.id, peer]
                  .map(
                    (id) => {
                      'conversation_id': conversation,
                      'user_id': id,
                      'joined_at': DateTime.now()
                          .subtract(const Duration(days: 1))
                          .toUtc()
                          .toIso8601String(),
                      'last_read_at': DateTime.now()
                          .subtract(const Duration(days: 1))
                          .toUtc()
                          .toIso8601String(),
                    },
                  )
                  .toList(),
            );
        final senderRepository = ConversationRepository(sender);
        final recipientRepository = ConversationRepository(recipient);
        final message = await senderRepository.sendMessage(
          conversationId: conversation,
          content: 'Synthetic private presence fixture',
        );
        await presence.save(
          peer,
          const ChatPresencePreferences(invisible: true, showLastSeen: true),
        );
        await presence.heartbeat(peer, connectionA, 'away');
        await otherPresence.heartbeat(peer, connectionB, 'online');
        var visible = (await observer.peers([peer]))[peer]!;
        expect(visible.availability, ChatAvailability.offline);
        expect(visible.lastSeen, isNull);
        final membershipBefore = await sender
            .from('conversation_members')
            .select('last_read_at')
            .eq('conversation_id', conversation)
            .eq('user_id', peer)
            .single();
        channel = sender
            .channel('invisible-activity:${const Uuid().v4()}')
            .onPostgresChanges(
              event: PostgresChangeEvent.update,
              schema: 'public',
              table: 'message_receipt_signals',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'conversation_id',
                value: conversation,
              ),
              callback: events.add,
            )
            .onSystemEvents((payload) {
              if (payload is Map &&
                  payload['extension'] == 'postgres_changes' &&
                  payload['status'] == 'ok' &&
                  !joined.isCompleted) {
                joined.complete();
              }
            })
            .subscribe();
        await joined.future.timeout(const Duration(seconds: 15));
        await recipientRepository.acknowledgeMessages(conversation, [
          message,
        ], read: true);
        await recipientRepository.markConversationRead(
          conversation,
          messageId: message.id,
          createdAt: message.createdAt,
        );
        final mine = await recipientRepository.messageDetails(message);
        expect(mine.readAcknowledged, isTrue);
        expect(mine.deliveryAcknowledged, isTrue);
        expect(
          (await presence.privateReadCutoffs([conversation]))[conversation],
          message.createdAt,
        );
        expect(await observer.privateReadCutoffs([conversation]), isEmpty);
        final info = await sender.rpc(
          'chat_message_receipt_info',
          params: {
            'p_id': message.id,
            'p_created_at': message.createdAt.toUtc().toIso8601String(),
          },
        );
        for (final row in info['recipients'] as List) {
          expect(row['read_at'], isNull);
          expect(row['delivered_at'], isNull);
        }
        expect(
          await sender
              .from('conversation_members')
              .select('last_read_at')
              .eq('conversation_id', conversation)
              .eq('user_id', peer)
              .single(),
          membershipBefore,
        );
        await Future<void>.delayed(const Duration(milliseconds: 700));
        expect(
          events,
          isEmpty,
          reason: 'No public member change may expose Invisible reading',
        );
        await presence.save(peer, const ChatPresencePreferences());
        visible = (await observer.peers([peer]))[peer]!;
        expect(visible.availability, ChatAvailability.online);
        await otherPresence.heartbeat(peer, connectionB, 'offline');
        visible = (await observer.peers([peer]))[peer]!;
        expect(visible.availability, ChatAvailability.away);
        await presence.heartbeat(peer, connectionA, 'online');
        await presence.save(
          peer,
          ChatPresencePreferences(
            dndEnabled: true,
            dndUntil: DateTime.now().toUtc().add(const Duration(minutes: 15)),
          ),
        );
        expect(
          (await observer.peers([peer]))[peer]!.availability,
          ChatAvailability.dnd,
        );
        expect(
          await recipient.rpc(
            'chat_interruption_allowed',
            params: {'p_conversation_id': conversation},
          ),
          isFalse,
        );
        expect(
          (await recipientRepository.getMessages(
            conversation,
          )).map((m) => m.id),
          contains(message.id),
          reason: 'DND preserves message delivery',
        );
        await presence.save(
          peer,
          ChatPresencePreferences(
            dndEnabled: true,
            dndUntil: DateTime.now().toUtc().add(const Duration(seconds: 1)),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 1300));
        expect(
          (await observer.peers([peer]))[peer]!.availability,
          ChatAvailability.online,
        );
        expect(
          await recipient.rpc(
            'chat_interruption_allowed',
            params: {'p_conversation_id': conversation},
          ),
          isTrue,
        );
      } finally {
        if (channel != null) await sender.removeChannel(channel);
        if (before != null) await presence.save(peer, before);
        await presence.heartbeat(peer, connectionA, 'offline');
        await otherPresence.heartbeat(peer, connectionB, 'offline');
        await admin.from('conversations').delete().eq('id', conversation);
        for (final client in clients) {
          if (client.auth.currentSession != null) {
            await client.auth.signOut(scope: SignOutScope.local);
          }
          await client.dispose();
        }
      }
    },
  );
}
