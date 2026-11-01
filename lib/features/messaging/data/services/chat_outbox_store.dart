import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_pending_message.dart';
import 'chat_secure_store.dart';

final chatOutboxStoreProvider = Provider<ChatOutboxStore>(
  (ref) => ChatOutboxStore(ref.watch(chatSecureStoreProvider)),
);

class ChatOutboxStore {
  ChatOutboxStore(this._storage);
  final ChatSecureStore _storage;
  String _key(String scope) => 'horus.chat.outbox.$scope';
  Future<List<ChatPendingMessage>> read(String scope, String senderId) async {
    final raw = await _storage.read(_key(scope));
    if (raw == null) return const [];
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['version'] != 1) throw const FormatException('Unsupported outbox');
    final entries = (json['entries'] as List<dynamic>)
        .map(
          (row) => ChatPendingMessage.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();
    if (entries.any((entry) => entry.senderId != senderId) ||
        entries.map((entry) => entry.operationId).toSet().length !=
            entries.length) {
      throw const FormatException('Outbox identity mismatch');
    }
    return List.unmodifiable(entries);
  }

  Future<void> write(String scope, List<ChatPendingMessage> entries) =>
      _storage.write(
        _key(scope),
        entries.isEmpty
            ? null
            : jsonEncode({
                'version': 1,
                'entries': entries.map((entry) => entry.toJson()).toList(),
              }),
      );
}
