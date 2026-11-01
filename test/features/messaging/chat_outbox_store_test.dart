import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/messaging/data/models/chat_pending_message.dart';
import 'package:horus/features/messaging/data/services/chat_local_draft.dart';
import 'package:horus/features/messaging/data/services/chat_outbox_store.dart';
import 'package:horus/features/messaging/data/services/chat_secure_store.dart';
import 'support/chat_platform_fixture.dart';

void main() {
  test(
    'outbox survives recreation, isolates identity/scope and never promotes a draft',
    () async {
      final draft = ChatLocalDraft();
      await draft.save('actor:scope', 'conversation', 'Unsent draft');
      final store = ChatOutboxStore(ChatSecureStore());
      expect(await store.read('project:actor:scope', 'actor'), isEmpty);
      final pending = ChatPendingMessage(
        operationId: 'operation',
        senderId: 'actor',
        conversationId: 'conversation',
        content: 'Explicit send intent',
        queuedAt: DateTime.utc(2026),
      );
      await store.write('project:actor:scope', [pending]);
      final recovered = await ChatOutboxStore(
        ChatSecureStore(),
      ).read('project:actor:scope', 'actor');
      expect(recovered.single.content, 'Explicit send intent');
      expect(await draft.read('actor:scope', 'conversation'), 'Unsent draft');
      expect(await store.read('other-project:actor:scope', 'actor'), isEmpty);
      expect(
        await store.read('project:another-actor:scope', 'another-actor'),
        isEmpty,
      );
      expect(await store.read('project:actor:changed-scope', 'actor'), isEmpty);
      await store.write('project:actor:scope', []);
      expect(await store.read('project:actor:scope', 'actor'), isEmpty);
    },
  );
  test('corrupted or foreign-owner persisted entries fail closed', () async {
    final row = ChatPendingMessage(
      operationId: 'operation',
      senderId: 'another-actor',
      conversationId: 'conversation',
      content: 'Foreign private text',
      queuedAt: DateTime.utc(2026),
    );
    chatSecureStorageFixture['horus.chat.outbox.project:actor'] = jsonEncode({
      'version': 1,
      'entries': [row.toJson()],
    });
    final store = ChatOutboxStore(ChatSecureStore());
    await expectLater(
      store.read('project:actor', 'actor'),
      throwsFormatException,
    );
    chatSecureStorageFixture['horus.chat.outbox.project:actor'] = '{invalid';
    await expectLater(
      store.read('project:actor', 'actor'),
      throwsFormatException,
    );
  });
}
