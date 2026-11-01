import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// Only the missing RPC is simulated. Auth, table queries, RLS and records are real.
class _OlderSearchSchema extends http.BaseClient {
  final _delegate = http.Client();
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (request.url.path.endsWith('/rpc/search_chat_messages')) {
      return Future.value(
        http.StreamedResponse(
          Stream.value(
            utf8.encode(
              jsonEncode({
                'code': 'PGRST202',
                'message': 'Search RPC absent in older schema',
              }),
            ),
          ),
          404,
          request: request,
          headers: {'content-type': 'application/json'},
        ),
      );
    }
    return _delegate.send(request);
  }

  @override
  void close() => _delegate.close();
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  test(
    'older-schema search finds paginated history and enforces real local RLS',
    () async {
      final config =
          jsonDecode(
                await File(
                  const String.fromEnvironment('HORUS_LOCAL_STATUS_FILE'),
                ).readAsString(),
              )
              as Map;
      final fixtures =
          jsonDecode(
                await File(
                  const String.fromEnvironment('HORUS_LOCAL_CREDENTIALS_FILE'),
                ).readAsString(),
              )
              as Map;
      if (config['API_URL'] != 'http://127.0.0.1:57321') {
        throw StateError('Dedicated local regression stack required');
      }
      final url = config['API_URL'] as String;
      final clients = <SupabaseClient>[];
      SupabaseClient client(
        String key, {
        Future<String?> Function()? accessToken,
        http.Client? httpClient,
      }) {
        final c = SupabaseClient(
          url,
          key,
          accessToken: accessToken,
          httpClient: httpClient,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        clients.add(c);
        return c;
      }

      final admin = client(config['SERVICE_ROLE_KEY'] as String);
      Future<SupabaseClient> login(String role) async {
        final c = client(config['ANON_KEY'] as String);
        await c.auth.signInWithPassword(
          email: fixtures[role]['email'] as String,
          password: fixtures[role]['password'] as String,
        );
        return c;
      }

      final student = await login('student');
      final professor = await login('professor');
      final outsider = await login('unrelated');
      final id = const Uuid().v4();
      final other = const Uuid().v4();
      addTearDown(() async {
        for (final conversation in [id, other]) {
          await admin
              .from('conversations')
              .delete()
              .eq('id', conversation)
              .eq('created_by', student.auth.currentUser!.id);
        }
        for (final c in clients.reversed) {
          await c.dispose();
        }
      });
      await admin.from('conversations').insert([
        for (final conversation in [id, other])
          {'id': conversation, 'created_by': student.auth.currentUser!.id},
      ]);
      final now = DateTime.now().toUtc();
      await admin.from('conversation_members').insert([
        for (final conversation in [id, other])
          for (final c in [student, professor])
            {
              'conversation_id': conversation,
              'user_id': c.auth.currentUser!.id,
              'joined_at': now
                  .subtract(const Duration(hours: 2))
                  .toIso8601String(),
            },
      ]);
      await admin.from('messages').insert([
        for (var n = 0; n < 65; n++)
          {
            'conversation_id': id,
            'sender_id': student.auth.currentUser!.id,
            'content': n < 35
                ? 'Older hi match $n'
                : 'Latest routine update $n',
            'created_at': now
                .subtract(Duration(minutes: 100 - n))
                .toIso8601String(),
          },
        {
          'conversation_id': id,
          'sender_id': student.auth.currentUser!.id,
          'content': r'Literal 100%_\ marker',
          'created_at': now.toIso8601String(),
        },
        {
          'conversation_id': other,
          'sender_id': student.auth.currentUser!.id,
          'content': 'hi private different conversation',
          'created_at': now.toIso8601String(),
        },
      ]);
      ConversationRepository compatibility(SupabaseClient identity) =>
          ConversationRepository(
            client(
              config['ANON_KEY'] as String,
              accessToken: () async =>
                  identity.auth.currentSession?.accessToken,
              httpClient: _OlderSearchSchema(),
            ),
          );
      final repository = compatibility(student);
      final first = await repository.searchMessages(id, 'hi');
      final second = await repository.searchMessages(id, 'hi', offset: 30);
      expect(first, hasLength(30));
      expect(second, hasLength(5));
      expect({
        ...first.map((m) => m.id),
        ...second.map((m) => m.id),
      }, hasLength(35));
      expect(
        [...first, ...second].every((m) => m.conversationId == id),
        isTrue,
      );
      expect(
        (await repository.searchMessages(id, r'%_\')).single.content,
        contains('100'),
      );
      expect(await compatibility(outsider).searchMessages(id, 'hi'), isEmpty);
      await admin
          .from('conversation_members')
          .delete()
          .eq('conversation_id', id)
          .eq('user_id', professor.auth.currentUser!.id);
      expect(await compatibility(professor).searchMessages(id, 'hi'), isEmpty);
    },
  );
}
