import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/chat_presence.dart';

final chatPresenceRepositoryProvider = Provider<ChatPresenceRepository>(
  (ref) => ChatPresenceRepository(ref.watch(supabaseClientProvider)),
);

class ChatPresenceRepository {
  ChatPresenceRepository(this._client);
  final SupabaseClient _client;
  Future<ChatPresencePreferences?> preferences() async {
    try {
      final row = await _client.rpc('chat_presence_preferences');
      return ChatPresencePreferences.fromJson(
        Map<String, dynamic>.from(row as Map),
      );
    } on PostgrestException catch (error) {
      if (error.code == 'PGRST202' || error.code == '42883') return null;
      rethrow;
    }
  }

  Future<ChatPresencePreferences> save(
    String actor,
    ChatPresencePreferences preferences,
  ) async {
    final row = await _client.rpc(
      'set_chat_presence_preferences',
      params: preferences.parameters(actor),
    );
    return ChatPresencePreferences.fromJson(
      Map<String, dynamic>.from(row as Map),
    );
  }

  Future<void> heartbeat(
    String actor,
    String connection,
    String activity,
  ) async {
    if (_client.auth.currentUser?.id != actor) {
      throw StateError('Presence identity changed');
    }
    await _client.rpc(
      'heartbeat_chat_presence',
      params: {
        'p_expected_actor': actor,
        'p_connection_id': connection,
        'p_activity': activity,
      },
    );
  }

  Future<Map<String, DateTime>> privateReadCutoffs(List<String> ids) async {
    final rows = await _client.rpc(
      'get_chat_private_read_cutoffs',
      params: {'p_conversation_ids': ids},
    );
    return {
      for (final row in rows as List)
        row['conversation_id'] as String: DateTime.parse(
          row['last_read_at'] as String,
        ),
    };
  }

  Future<Map<String, ChatPresence>> peers(List<String> ids) async {
    final rows = await _client.rpc(
      'get_chat_presence',
      params: {'p_peer_ids': ids},
    );
    return {
      for (final raw in rows as List)
        (raw as Map)['user_id'] as String: ChatPresence.fromJson(
          Map<String, dynamic>.from(raw),
        ),
    };
  }
}
