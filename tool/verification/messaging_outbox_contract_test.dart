import 'local_messaging_database.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:horus/features/messaging/data/models/chat_pending_message.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class _DropFirstAcknowledgement extends http.BaseClient {
  final _delegate = http.Client();
  bool _drop = true;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _delegate.send(request);
    if (_drop &&
        request.url.path.endsWith('/rpc/send_chat_message_once') &&
        response.statusCode == 200) {
      _drop = false;
      await response.stream.drain<void>();
      throw http.ClientException(
        'Synthetic acknowledgement loss after server commit',
      );
    }
    return response;
  }

  @override
  void close() => _delegate.close();
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  test(
    'real local outbox serializes concurrent sends and reconciles a lost acknowledgement',
    () async {
      final config =
          jsonDecode(
                await File(
                  const String.fromEnvironment('HORUS_LOCAL_STATUS_FILE'),
                ).readAsString(),
              )
              as Map;
      final credentials =
          jsonDecode(
                await File(
                  const String.fromEnvironment('HORUS_LOCAL_CREDENTIALS_FILE'),
                ).readAsString(),
              )
              as Map;
      if (config['API_URL'] != 'http://127.0.0.1:57321') {
        throw StateError('Dedicated local regression stack required');
      }
      final clients = <SupabaseClient>[];
      SupabaseClient create(String key, {http.Client? transport}) {
        final client = SupabaseClient(
          config['API_URL'] as String,
          key,
          httpClient: transport,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        clients.add(client);
        return client;
      }

      final admin = create(config['SERVICE_ROLE_KEY'] as String);
      final actor = create(config['ANON_KEY'] as String);
      final outsider = create(config['ANON_KEY'] as String);
      final lossy = create(
        config['ANON_KEY'] as String,
        transport: _DropFirstAcknowledgement(),
      );
      final conversation = const Uuid().v4();
      final operations = [
        const Uuid().v4(),
        const Uuid().v4(),
        const Uuid().v4(),
      ];
      String? owner;
      addTearDown(() async {
        if (owner != null) {
          await admin
              .from('conversations')
              .delete()
              .eq('id', conversation)
              .eq('created_by', owner);
          if (!RegExp(r'^[0-9a-f-]{36}$').hasMatch(owner!)) {
            throw StateError('Invalid local fixture owner');
          }
          final cleanup = await Process.run('docker', [
            'exec',
            localMessagingDatabaseContainer,
            'psql',
            '-U',
            'postgres',
            '-d',
            'postgres',
            '-v',
            'ON_ERROR_STOP=1',
            '-c',
            "DELETE FROM private.chat_send_operations WHERE sender_id='$owner' AND operation_id IN (${operations.map((id) => "'$id'").join(',')})",
          ]);
          if (cleanup.exitCode != 0) {
            throw StateError('Local operation cleanup failed');
          }
        }
        for (final client in clients.reversed) {
          await client.dispose();
        }
      });
      await actor.auth.signInWithPassword(
        email: credentials['student']['email'] as String,
        password: credentials['student']['password'] as String,
      );
      owner = actor.auth.currentUser!.id;
      await outsider.auth.signInWithPassword(
        email: credentials['unrelated']['email'] as String,
        password: credentials['unrelated']['password'] as String,
      );
      await lossy.auth.recoverSession(
        jsonEncode(actor.auth.currentSession!.toJson()),
      );
      await admin.from('conversations').insert({
        'id': conversation,
        'created_by': owner,
      });
      await admin.from('conversation_members').insert({
        'conversation_id': conversation,
        'user_id': owner,
      });
      final repository = ConversationRepository(actor);
      expect(await repository.supportsOutbox(), isTrue);
      ChatPendingMessage pending(
        String operation,
        String content, {
        String? sender,
      }) => ChatPendingMessage(
        operationId: operation,
        senderId: sender ?? owner!,
        conversationId: conversation,
        content: content,
        queuedAt: DateTime.now().toUtc(),
      );
      final first = pending(operations[0], 'One explicit user send');
      final concurrent = await Future.wait(
        List.generate(10, (_) => repository.sendQueuedMessage(first)),
      );
      expect(concurrent.map((message) => message.id).toSet(), hasLength(1));
      expect(
        await actor
            .from('messages')
            .select('id')
            .eq('conversation_id', conversation),
        hasLength(1),
      );
      final ambiguous = pending(operations[1], 'Acknowledgement may be lost');
      await expectLater(
        ConversationRepository(lossy).sendQueuedMessage(ambiguous),
        throwsA(isA<http.ClientException>()),
      );
      final recovered = await repository.sendQueuedMessage(ambiguous);
      expect(recovered.content, ambiguous.content);
      expect(
        await actor
            .from('messages')
            .select('id')
            .eq('conversation_id', conversation),
        hasLength(2),
      );
      await expectLater(
        repository.sendQueuedMessage(
          pending(operations[0], 'Changed operation payload'),
        ),
        throwsA(
          isA<PostgrestException>().having(
            (e) => e.code,
            'payload mismatch',
            '22023',
          ),
        ),
      );
      await expectLater(
        ConversationRepository(outsider).sendQueuedMessage(
          pending(
            operations[2],
            'Unauthorized send',
            sender: outsider.auth.currentUser!.id,
          ),
        ),
        throwsA(
          isA<PostgrestException>().having(
            (e) => e.code,
            'nonmember denied',
            '42501',
          ),
        ),
      );
      await admin
          .from('conversation_members')
          .delete()
          .eq('conversation_id', conversation)
          .eq('user_id', owner);
      await expectLater(
        repository.sendQueuedMessage(first),
        throwsA(
          isA<PostgrestException>().having(
            (e) => e.code,
            'revoked member denied',
            '42501',
          ),
        ),
      );
    },
  );
}
