import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/messaging/data/models/chat_attachment.dart';
import 'package:horus/features/messaging/data/repositories/chat_media_repository.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/messaging/application/media/chat_image_processor.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  test(
    'edited PNG privately delivers exact pixels and denies unrelated or removed recipients',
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
        throw StateError('Dedicated loopback backend required');
      }
      final url = config['API_URL'] as String,
          key = config['ANON_KEY'] as String;
      SupabaseClient client(String key) => SupabaseClient(
        url,
        key,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      final sender = client(key),
          receiver = client(key),
          outsider = client(key),
          admin = client(config['SERVICE_ROLE_KEY'] as String);
      final sending = ChatMediaRepository(sender, baseUrl: url, publicKey: key);
      final receiving = ChatMediaRepository(
        receiver,
        baseUrl: url,
        publicKey: key,
      );
      final unrelated = ChatMediaRepository(
        outsider,
        baseUrl: url,
        publicKey: key,
      );
      String? conversation;
      ChatPendingAttachment? pending;
      try {
        for (final (session, role) in [
          (sender, 'student'),
          (receiver, 'professor'),
          (outsider, 'unrelated'),
        ]) {
          await session.auth.signInWithPassword(
            email: accounts[role]['email'] as String,
            password: accounts[role]['password'] as String,
          );
        }
        final actor = sender.auth.currentUser!.id,
            recipient = receiver.auth.currentUser!.id;
        conversation = await ConversationRepository(
          sender,
        ).openCollegeConversation(recipient);
        final original = await File(
          'assets/images/faculty-medicine-university-horus.png',
        ).readAsBytes();
        final edited = await editChatImage(original, ChatImageEdit.mirror);
        expect(edited, isNot(orderedEquals(original)));
        pending = await sending.prepare(
          actor,
          XFile.fromData(
            edited,
            name: 'edited.png',
            path: 'edited.png',
            mimeType: 'image/png',
          ),
        );
        pending = await sending.upload(
          owner: actor,
          conversationId: conversation,
          attachment: pending,
          abort: Completer<void>().future,
          onCheckpoint: (checkpoint) async => pending = checkpoint,
          onProgress: (_) {},
        );
        expect(pending!.ready, isTrue);
        final parameters = {
          'p_operation_id': const Uuid().v4(),
          'p_conversation_id': conversation,
          'p_content': 'Edited image local test',
          'p_expected_actor': actor,
          'p_attachment_ids': [pending!.id],
        };
        final first =
            await sender.rpc('send_chat_media_message_once', params: parameters)
                as Map;
        final repeated =
            await sender.rpc('send_chat_media_message_once', params: parameters)
                as Map;
        expect(repeated['id'], first['id']);
        expect(
          (await sender
                  .from('messages')
                  .select('id')
                  .eq('conversation_id', conversation))
              .length,
          1,
        );
        final delivered = await receiving.download(recipient, pending!.id);
        expect(delivered, orderedEquals(edited));
        final codec = await ui.instantiateImageCodec(delivered);
        final image = (await codec.getNextFrame()).image;
        expect(image.width, greaterThan(0));
        expect(image.height, greaterThan(0));
        image.dispose();
        codec.dispose();
        final denied = isA<FunctionException>().having(
          (e) => e.status,
          'HTTP status',
          403,
        );
        await expectLater(
          unrelated.download(outsider.auth.currentUser!.id, pending!.id),
          throwsA(denied),
        );
        await admin
            .from('conversation_members')
            .delete()
            .eq('conversation_id', conversation)
            .eq('user_id', recipient);
        await expectLater(
          receiving.download(recipient, pending!.id),
          throwsA(denied),
        );
      } finally {
        if (pending != null &&
            conversation != null &&
            sender.auth.currentUser != null) {
          final path =
              '$conversation/${sender.auth.currentUser!.id}/${pending!.id}';
          for (final bucket in ['chat_uploads', 'chat_attachments']) {
            await admin.storage.from(bucket).remove([path]);
          }
        }
        if (conversation != null) {
          await admin.from('conversations').delete().eq('id', conversation);
        }
        sending.dispose();
        receiving.dispose();
        unrelated.dispose();
        for (final session in [sender, receiver, outsider, admin]) {
          await session.dispose();
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
