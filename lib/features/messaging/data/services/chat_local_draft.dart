import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'chat_secure_store.dart';

final chatLocalDraftProvider = Provider<ChatLocalDraft>(
  (ref) => ChatLocalDraft(ref.watch(chatSecureStoreProvider)),
);

/// Encrypted device recovery only. Drafts are never read by the send queue.
class ChatLocalDraft {
  ChatLocalDraft([ChatSecureStore? storage])
    : _storage = storage ?? ChatSecureStore();
  final ChatSecureStore _storage;
  String _key(String userId, String conversationId) =>
      'horus.chat.draft.$userId.$conversationId';
  Future<String?> read(String userId, String conversationId) async {
    final value = await _storage.read(_key(userId, conversationId));
    if (value == null) return null;
    return (jsonDecode(value) as Map<String, dynamic>)['content'] as String;
  }

  Future<void> save(String userId, String conversationId, String content) =>
      _storage.write(
        _key(userId, conversationId),
        content.isEmpty ? null : jsonEncode({'content': content}),
      );
}
