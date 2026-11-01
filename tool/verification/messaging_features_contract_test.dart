import 'local_messaging_database.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

({Future<void> ready, StreamSubscription<int> subscription})
_observeReceiptChanges(Stream<int> stream, void Function() changed) {
  final ready = Completer<void>();
  final subscription = stream.listen(
    (_) {
      changed();
      if (!ready.isCompleted) ready.complete();
    },
    onError: (Object error, StackTrace stack) {
      if (!ready.isCompleted) ready.completeError(error, stack);
    },
  );
  return (
    ready: ready.future.timeout(const Duration(seconds: 15)),
    subscription: subscription,
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  test(
    'real local Auth persists message actions and isolates personal state',
    () async {
      final config =
          jsonDecode(
                File(
                  const String.fromEnvironment('HORUS_LOCAL_STATUS_FILE'),
                ).readAsStringSync(),
              )
              as Map;
      final accounts =
          jsonDecode(
                File(
                  const String.fromEnvironment('HORUS_LOCAL_CREDENTIALS_FILE'),
                ).readAsStringSync(),
              )
              as Map;
      final url = config['API_URL'] as String;
      expect(Uri.parse(url).host, '127.0.0.1');
      expect(
        Uri.parse(url).port,
        57321,
        reason: 'Only the isolated regression API may be mutated.',
      );
      final clients = <SupabaseClient>[];
      SupabaseClient client(String key) {
        final value = SupabaseClient(
          url,
          config[key] as String,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        clients.add(value);
        return value;
      }

      Future<SupabaseClient> login(String fixture) async {
        final value = client('ANON_KEY');
        await value.auth.signInWithPassword(
          email: accounts[fixture]['email'] as String,
          password: accounts[fixture]['password'] as String,
        );
        return value;
      }

      final admin = client('SERVICE_ROLE_KEY');
      final student = await login('student');
      final professor = await login('professor');
      final outsider = await login('unrelated');
      final guest = await login('guest');
      final sameUserDevice = await login('student');
      final conversationId = const Uuid().v4();
      final otherId = const Uuid().v4();
      addTearDown(() async {
        for (final id in [conversationId, otherId]) {
          await admin.from('messages').delete().eq('conversation_id', id);
          await admin.from('conversations').delete().eq('id', id);
        }
        for (final client in clients) {
          await client.dispose();
        }
      });
      await admin.from('conversations').insert([
        {'id': conversationId, 'created_by': student.auth.currentUser!.id},
        {'id': otherId, 'created_by': student.auth.currentUser!.id},
      ]);
      await admin.from('conversation_members').insert([
        for (final id in [conversationId, otherId])
          for (final user in [student, professor])
            {'conversation_id': id, 'user_id': user.auth.currentUser!.id},
      ]);
      final own = ConversationRepository(student);
      final peer = ConversationRepository(professor);
      final device = ConversationRepository(sameUserDevice);
      final original = await own.sendMessage(
        conversationId: conversationId,
        content: 'Original بحث message',
      );
      final receiptsBefore = await own.messageReceiptInfo(original);
      expect(receiptsBefore.tracked, isTrue);
      expect(
        receiptsBefore.recipients.single.deliveredAt,
        isNull,
        reason: 'Persisted INSERT is never a delivery acknowledgement.',
      );
      expect((await own.messageDetails(original)).deliveryStatus?.name, 'sent');
      var senderReceiptEvents = 0;
      var outsiderReceiptEvents = 0;
      final senderEvents = _observeReceiptChanges(
        own.watchReceiptChanges(conversationId),
        () => senderReceiptEvents++,
      );
      final outsiderEvents = _observeReceiptChanges(
        ConversationRepository(outsider).watchReceiptChanges(conversationId),
        () => outsiderReceiptEvents++,
      );
      addTearDown(() async {
        await senderEvents.subscription.cancel();
        await outsiderEvents.subscription.cancel();
      });
      await Future.wait([senderEvents.ready, outsiderEvents.ready]);
      final senderReadyEvents = senderReceiptEvents;
      final outsiderReadyEvents = outsiderReceiptEvents;
      await peer.acknowledgeMessages(conversationId, [original]);
      final privateSignals = await student
          .from('message_receipt_signals')
          .select('id')
          .eq('conversation_id', conversationId);
      expect(
        privateSignals,
        hasLength(1),
        reason: 'Sender owns one signal, not another recipients signal.',
      );
      expect(
        await outsider
            .from('message_receipt_signals')
            .select('id')
            .eq('conversation_id', conversationId),
        isEmpty,
      );
      final until = DateTime.now().add(const Duration(seconds: 15));
      while (senderReceiptEvents <= senderReadyEvents &&
          DateTime.now().isBefore(until)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(senderReceiptEvents, greaterThan(senderReadyEvents));
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(
        outsiderReceiptEvents,
        outsiderReadyEvents,
        reason: 'Unrelated users receive no private receipt UPDATE signals.',
      );
      expect(
        (await own.messageDetails(original)).deliveryStatus?.name,
        'delivered',
      );
      final deliveredAt = (await own.messageReceiptInfo(
        original,
      )).recipients.single.deliveredAt;
      expect(deliveredAt, isNotNull);
      await peer.acknowledgeMessages(conversationId, [original], read: true);
      final acknowledged = (await device.messageReceiptInfo(
        original,
      )).recipients.single;
      expect(acknowledged.readAt, isNotNull);
      expect(acknowledged.readAt!.isBefore(acknowledged.deliveredAt!), isFalse);
      expect((await own.messageDetails(original)).deliveryStatus?.name, 'read');
      await peer.acknowledgeMessages(conversationId, [original], read: true);
      expect(
        (await own.messageReceiptInfo(original)).recipients.single.deliveredAt,
        deliveredAt,
      );
      expect(
        (await own.messageReceiptInfo(original)).recipients.single.readAt,
        acknowledged.readAt,
      );
      final receiptDenied = isA<PostgrestException>().having(
        (e) => e.code,
        'receipt authorization',
        '42501',
      );
      await expectLater(
        peer.messageReceiptInfo(original),
        throwsA(receiptDenied),
      );
      await expectLater(
        ConversationRepository(
          outsider,
        ).acknowledgeMessages(conversationId, [original]),
        throwsA(receiptDenied),
      );
      await expectLater(
        ConversationRepository(
          guest,
        ).acknowledgeMessages(conversationId, [original]),
        throwsA(receiptDenied),
      );
      await expectLater(
        professor
            .from('message_receipts')
            .update({
              'delivered_at': DateTime.now()
                  .add(const Duration(days: 1))
                  .toIso8601String(),
            })
            .eq('message_id', original.id),
        throwsA(receiptDenied),
      );
      await expectLater(
        professor.rpc<void>(
          'acknowledge_chat_messages',
          params: {
            'p_conversation_id': conversationId,
            'p_messages': [
              {
                'id': original.id,
                'created_at': original.createdAt.toUtc().toIso8601String(),
              },
            ],
            'p_read': true,
            'p_expected_actor': student.auth.currentUser!.id,
          },
        ),
        throwsA(receiptDenied),
      );
      final reply = await peer.replyToMessage(
        original,
        'Reply to the original',
      );
      expect(reply.replyToId, original.id);
      expect(
        (await peer.getMessages(conversationId)).first.reply!.content,
        original.content,
      );
      await own.editMessage(original, 'Updated بحث message');
      final edited = (await peer.getMessages(conversationId)).last;
      expect(edited.content, 'Updated بحث message');
      expect(edited.isEdited, isTrue);
      final denied = isA<PostgrestException>().having(
        (e) => e.code,
        'SQLSTATE',
        '42501',
      );
      await expectLater(
        peer.editMessage(edited, 'Peer tampering'),
        throwsA(denied),
      );
      await expectLater(
        own.editMessage(original, 'Lost update'),
        throwsA(
          isA<PostgrestException>().having(
            (e) => e.code,
            'conflict SQLSTATE',
            '40001',
          ),
        ),
      );
      await own.reactToMessage(reply, '👍');
      await own.reactToMessage(reply, '❤️');
      final reaction = await device.messageDetails(reply);
      expect(reaction.reactions.single.emoji, '❤️');
      expect(reaction.reactions.single.mine, isTrue);
      await own.reactToMessage(reply, null);
      expect((await peer.messageDetails(reply)).reactions, isEmpty);
      await own.starMessage(reply, starred: true);
      expect((await device.messageDetails(reply)).starred, isTrue);
      expect((await peer.messageDetails(reply)).starred, isFalse);
      expect(
        (await own.searchMessages(conversationId, 'بحث')).single.id,
        original.id,
      );
      expect(
        (await own.searchMessages(conversationId, '%')).isEmpty,
        isTrue,
        reason: 'Search treats wildcard characters as literal text.',
      );
      final foreign = await own.sendMessage(
        conversationId: otherId,
        content: 'Separate scope',
      );
      await expectLater(
        student.from('messages').insert({
          'conversation_id': conversationId,
          'sender_id': student.auth.currentUser!.id,
          'content': 'Invalid reply',
          'reply_to_id': foreign.id,
        }),
        throwsA(
          isA<PostgrestException>().having(
            (e) => e.code,
            'reply scope SQLSTATE',
            '23503',
          ),
        ),
      );
      for (final actor in [outsider, guest]) {
        final repository = ConversationRepository(actor);
        await expectLater(repository.messageDetails(reply), throwsA(denied));
        await expectLater(
          repository.reactToMessage(reply, '👍'),
          throwsA(denied),
        );
        await expectLater(
          repository.starMessage(reply, starred: true),
          throwsA(denied),
        );
        await expectLater(
          repository.searchMessages(conversationId, 'Reply'),
          throwsA(denied),
        );
      }
      await peer.pinMessage(edited, pinned: true);
      expect((await device.messageDetails(edited)).pinned, isTrue);
      await own.pinMessage(edited, pinned: false);
      await admin
          .from('conversations')
          .update({'is_group': true})
          .eq('id', conversationId);
      await expectLater(peer.pinMessage(edited, pinned: true), throwsA(denied));
      await own.pinMessage(edited, pinned: true);
      await own.forwardMessage(edited, otherId);
      expect((await peer.getMessages(otherId)).first.content, edited.content);
      expect(
        (await own.messageDetailsBatch(conversationId, [
          edited,
        ]))[edited.id]!.pinned,
        isTrue,
      );
      await expectLater(
        ConversationRepository(outsider).forwardMessage(edited, otherId),
        throwsA(denied),
      );
      final reportOperation = const Uuid().v4();
      addTearDown(() async {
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
          "DELETE FROM private.message_reports WHERE operation_id='$reportOperation'::uuid",
        ]);
        expect(
          cleanup.exitCode,
          0,
          reason: 'Remove only this isolated test report.',
        );
      });
      await own.reportMessage(
        reply,
        reason: 'privacy',
        notes: 'Local verification only',
        operationId: reportOperation,
      );
      await device.reportMessage(
        reply,
        reason: 'privacy',
        notes: 'Local verification only',
        operationId: reportOperation,
      );
      await expectLater(
        student.schema('private').from('message_reports').select(),
        throwsA(
          isA<PostgrestException>().having(
            (e) => e.code,
            'private API schema',
            'PGRST106',
          ),
        ),
      );
      await admin
          .from('conversations')
          .update({'is_group': false})
          .eq('id', conversationId);
      await own.blockContact(professor.auth.currentUser!.id, blocked: true);
      expect(
        await device.isContactBlocked(professor.auth.currentUser!.id),
        isTrue,
      );
      expect(
        await peer.isContactBlocked(student.auth.currentUser!.id),
        isFalse,
      );
      await expectLater(
        peer.sendMessage(
          conversationId: conversationId,
          content: 'Blocked incoming',
        ),
        throwsA(denied),
      );
      await expectLater(
        own.forwardMessage(foreign, conversationId),
        throwsA(denied),
      );
      expect(
        (await peer.getMessages(conversationId)).any((m) => m.id == reply.id),
        isTrue,
      );
      await own.blockContact(professor.auth.currentUser!.id, blocked: false);
      await peer.sendMessage(
        conversationId: conversationId,
        content: 'Restored authorized contact',
      );
      await own.deleteMessage(reply);
      expect(
        (await device.getMessages(conversationId)).any((m) => m.id == reply.id),
        isFalse,
      );
      expect(
        (await peer.getMessages(conversationId)).any((m) => m.id == reply.id),
        isTrue,
      );
      await expectLater(device.messageDetails(reply), throwsA(denied));
      await own.deleteMessage(edited, everyone: true);
      expect(
        (await peer.getMessages(conversationId)).any((m) => m.id == edited.id),
        isFalse,
      );
    },
  );
}
