import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:horus/features/messaging/data/models/chat_attachment.dart';
import 'package:horus/features/messaging/data/repositories/chat_media_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class _LostChunkAcknowledgement extends http.BaseClient {
  final _delegate = http.Client();
  bool drop = true;
  final offsets = <int>[];
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.method == 'PATCH') {
      offsets.add(int.parse(request.headers['upload-offset']!));
    }
    final response = await _delegate.send(request);
    if (drop && request.method == 'PATCH' && response.statusCode == 204) {
      drop = false;
      await response.stream.drain<void>();
      throw http.ClientException(
        'Synthetic response loss after stored TUS chunk',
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
    'real TUS chunk acknowledgement loss resumes from the stored offset and sends once',
    () async {
      final config =
          jsonDecode(
                await File(
                  const String.fromEnvironment('HORUS_LOCAL_STATUS_FILE'),
                ).readAsString(),
              )
              as Map;
      final accounts =
          jsonDecode(
                await File(
                  const String.fromEnvironment('HORUS_LOCAL_CREDENTIALS_FILE'),
                ).readAsString(),
              )
              as Map;
      if (config['API_URL'] != 'http://127.0.0.1:57321') {
        throw StateError('Dedicated local regression backend required');
      }
      final url = config['API_URL'] as String,
          key = config['ANON_KEY'] as String;
      final owner = SupabaseClient(
        url,
        key,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      final admin = SupabaseClient(
        url,
        config['SERVICE_ROLE_KEY'] as String,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      final transport = _LostChunkAcknowledgement();
      var media = ChatMediaRepository(
        owner,
        baseUrl: url,
        publicKey: key,
        transport: transport,
      );
      final conversation = const Uuid().v4();
      ChatPendingAttachment? pending;
      try {
        await owner.auth.signInWithPassword(
          email: accounts['student']['email'] as String,
          password: accounts['student']['password'] as String,
        );
        final user = owner.auth.currentUser!.id;
        await admin.from('conversations').insert({
          'id': conversation,
          'created_by': user,
          'is_group': true,
        });
        await admin.from('conversation_members').insert({
          'conversation_id': conversation,
          'user_id': user,
        });
        final bytes = Uint8List(7 * 1024 * 1024)
          ..fillRange(0, 7 * 1024 * 1024, 65);
        final source = XFile.fromData(
          bytes,
          name: 'synthetic-notes.txt',
          path: 'synthetic-notes.txt',
          mimeType: 'text/plain',
        );
        pending = await media.prepare(user, source);
        final cancellation = Completer<void>();
        final progress = <double>[];
        await expectLater(
          media.upload(
            owner: user,
            conversationId: conversation,
            attachment: pending,
            abort: cancellation.future,
            onCheckpoint: (checkpoint) async {
              pending = checkpoint;
            },
            onProgress: progress.add,
          ),
          throwsA(isA<http.ClientException>()),
        );
        expect(pending!.uploadUrl, isNotNull);
        expect(transport.offsets, [0]);
        media.dispose();
        final resumed = _LostChunkAcknowledgement()..drop = false;
        media = ChatMediaRepository(
          owner,
          baseUrl: url,
          publicKey: key,
          transport: resumed,
        );
        await media.reselect(user, pending!, source);
        pending = await media.upload(
          owner: user,
          conversationId: conversation,
          attachment: pending!,
          abort: cancellation.future,
          onCheckpoint: (checkpoint) async {
            pending = checkpoint;
          },
          onProgress: progress.add,
        );
        expect(pending!.ready, isTrue);
        expect(resumed.offsets, [6 * 1024 * 1024]);
        expect(progress.last, 1);
        final operation = const Uuid().v4();
        final parameters = {
          'p_operation_id': operation,
          'p_conversation_id': conversation,
          'p_content': 'Synthetic attachment test',
          'p_expected_actor': user,
          'p_attachment_ids': [pending!.id],
        };
        final first =
            await owner.rpc('send_chat_media_message_once', params: parameters)
                as Map;
        final second =
            await owner.rpc('send_chat_media_message_once', params: parameters)
                as Map;
        expect(first['id'], second['id']);
        expect(
          (await owner
                  .from('messages')
                  .select('id')
                  .eq('conversation_id', conversation))
              .length,
          1,
        );
        expect(await media.download(user, pending!.id), bytes);
      } finally {
        media.dispose();
        if (pending != null && owner.auth.currentUser != null) {
          final path =
              '$conversation/${owner.auth.currentUser!.id}/${pending!.id}';
          for (final bucket in ['chat_uploads', 'chat_attachments']) {
            await admin.storage.from(bucket).remove([path]);
          }
        }
        await admin.from('conversations').delete().eq('id', conversation);
        await owner.dispose();
        await admin.dispose();
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
