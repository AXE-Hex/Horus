import 'package:horus/features/messaging/domain/chat_message_limits.dart';
import '../models/chat_pending_message.dart';
import 'dart:async';

import '../models/chat_message_details.dart';
import '../models/chat_message_receipt_info.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final conversationRepositoryProvider = Provider<ConversationRepository>(
  (ref) => ConversationRepository(ref.watch(supabaseClientProvider)),
);

class ConversationRepository {
  ConversationRepository(this._client);

  final SupabaseClient _client;

  static const _conversationProjection = '''
    id, title, is_group, created_by, last_message, last_message_at,
    created_at, updated_at,
    conversation_members(
      conversation_id, user_id, joined_at, last_read_at, is_admin, is_muted,
      profiles(id, full_name, avatar_url)
    )
  ''';

  static const _messageProjection = '''
    id, conversation_id, sender_id, content, media_url, status,
    reply_to_id, is_edited, created_at, deleted_at,
    sender:profiles!messages_sender_id_fkey(id, full_name, avatar_url)
  ''';

  bool _missingFunction(PostgrestException error) =>
      error.code == 'PGRST202' || error.code == '42883';

  Future<bool> canMessageCollegeMember(String peerId) => _client.rpc<bool>(
    'can_message_college_member',
    params: {'p_peer_id': peerId},
  );

  /// The RPC validates both memberships and atomically reuses an existing pair.
  Future<String> openCollegeConversation(String peerId) async {
    return _client.rpc<String>(
      'open_college_direct_conversation',
      params: {'p_peer_id': peerId},
    );
  }

  Future<List<ConversationRecord>> getConversations({
    int limit = 30,
    int offset = 0,
  }) async {
    if (limit < 1 || limit > 50 || offset < 0) {
      throw ArgumentError('Conversation page is out of range.');
    }
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const [];

    final response = await _client
        .from('conversations')
        .select(_conversationProjection)
        .order('last_message_at', ascending: false)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return (response as List<dynamic>)
        .map(
          (row) => ConversationRecord.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .where(
          (conversation) =>
              conversation.members.any((member) => member.userId == userId),
        )
        .toList(growable: false);
  }

  Future<ConversationRecord?> getConversation(String conversationId) async {
    final response = await _client
        .from('conversations')
        .select(_conversationProjection)
        .eq('id', conversationId)
        .maybeSingle();
    if (response == null) return null;
    return ConversationRecord.fromJson(Map<String, dynamic>.from(response));
  }

  /// Events only invalidate protected reads; payloads never become UI records.
  Stream<int> watchMessageChanges(String conversationId) =>
      _watchConversationChanges(conversationId);

  Stream<int> watchInboxChanges() => _watchConversationChanges(null);

  Stream<int> watchReceiptChanges(String conversationId) =>
      _watchConversationChanges(
        conversationId,
        table: 'message_receipt_signals',
        event: PostgresChangeEvent.update,
      );

  Stream<int> _watchConversationChanges(
    String? conversationId, {
    String table = 'conversations',
    PostgresChangeEvent event = PostgresChangeEvent.all,
  }) async* {
    final changes = StreamController<int>();
    var revision = 0;
    void refresh() {
      if (!changes.isClosed) changes.add(++revision);
    }

    final channel = _client
        .channel('horus:$table:${conversationId ?? 'inbox'}')
        .onPostgresChanges(
          event: event,
          schema: 'public',
          table: table,
          filter: conversationId == null
              ? null
              : PostgresChangeFilter(
                  type: PostgresChangeFilterType.eq,
                  column: table == 'conversations' ? 'id' : 'conversation_id',
                  value: conversationId,
                ),
          callback: (_) => refresh(),
        )
        .onSystemEvents((payload) {
          if (payload is! Map || payload['extension'] != 'postgres_changes') {
            return;
          }
          if (payload['status'] == 'ok') {
            // Socket join precedes CDC readiness; reread after PostgreSQL joins.
            refresh();
          } else if (payload['status'] == 'error' && !changes.isClosed) {
            changes.addError(
              StateError('Message database synchronization unavailable.'),
            );
          }
        })
        .subscribe((status, _) {
          if (!changes.isClosed &&
              (status == RealtimeSubscribeStatus.channelError ||
                  status == RealtimeSubscribeStatus.timedOut)) {
            changes.addError(
              StateError('Message synchronization unavailable: ${status.name}'),
            );
          }
        });
    try {
      yield* changes.stream;
    } finally {
      await _client.removeChannel(channel);
      await changes.close();
    }
  }

  Future<List<MessageRecord>> getMessages(
    String conversationId, {
    int limit = 50,
    DateTime? before,
    String? beforeId,
  }) async {
    if (beforeId != null &&
        (before == null ||
            !RegExp(
              r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
            ).hasMatch(beforeId))) {
      throw ArgumentError('Invalid message cursor.');
    }
    if (limit < 1 || limit > 100) {
      throw ArgumentError('Message page is out of range.');
    }
    var query = _client
        .from('messages')
        .select(_messageProjection)
        .eq('conversation_id', conversationId)
        .isFilter('deleted_at', null);
    if (before != null) {
      final timestamp = before.toUtc().toIso8601String();
      query = beforeId == null
          ? query.lt('created_at', timestamp)
          : query.or(
              'created_at.lt.$timestamp,and(created_at.eq.$timestamp,id.lt.$beforeId)',
            );
    }

    final response = await query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(limit);
    return _withReplyPreviews(response as List<dynamic>, conversationId);
  }

  Future<List<MessageRecord>> _withReplyPreviews(
    List<dynamic> rows,
    String conversationId,
  ) async {
    final ids = rows
        .map((row) => row['reply_to_id'])
        .whereType<String>()
        .toSet();
    final replies = ids.isEmpty
        ? <dynamic>[]
        : await _client
              .from('messages')
              .select('id,content,created_at')
              .eq('conversation_id', conversationId)
              .inFilter('id', ids.toList());
    final byId = {for (final row in replies) row['id']: row};
    return rows
        .map((row) {
          final json = Map<String, dynamic>.from(row as Map);
          if (json['reply'] == null && json['reply_to_id'] != null) {
            json['reply'] = byId[json['reply_to_id']];
          }
          return MessageRecord.fromJson(json);
        })
        .toList(growable: false);
  }

  Future<MessageRecord?> getMessage(MessageRecord target) async {
    final row = await _client
        .from('messages')
        .select(_messageProjection)
        .eq('conversation_id', target.conversationId)
        .eq('id', target.id)
        .eq('created_at', target.createdAt.toUtc().toIso8601String())
        .maybeSingle();
    if (row == null) return null;
    return (await _withReplyPreviews([row], target.conversationId)).single;
  }

  Future<bool> supportsOutbox() async {
    try {
      return await _client.rpc<bool>('chat_outbox_supported');
    } on PostgrestException catch (error) {
      if (!_missingFunction(error)) rethrow;
      return false;
    }
  }

  Future<MessageRecord> sendQueuedMessage(ChatPendingMessage pending) async {
    if (_client.auth.currentUser?.id != pending.senderId) {
      throw StateError('Queued sender no longer active');
    }
    final json = await _client.rpc<Map<String, dynamic>>(
      pending.attachments.isEmpty
          ? 'send_chat_message_once'
          : 'send_chat_media_message_once',
      params: {
        if (pending.attachments.isNotEmpty)
          'p_attachment_ids': pending.attachments.map((a) => a.id).toList(),
        'p_operation_id': pending.operationId,
        'p_conversation_id': pending.conversationId,
        'p_content': pending.content,
        'p_expected_actor': pending.senderId,
        'p_reply_to_id': pending.replyToId,
      },
    );
    final message = MessageRecord.fromJson(json);
    if (message.senderId != pending.senderId ||
        message.conversationId != pending.conversationId) {
      throw StateError('Queued acknowledgement identity mismatch');
    }
    return message;
  }

  Future<MessageRecord> sendMessage({
    required String conversationId,
    required String content,
  }) => _insertMessage(conversationId, content);

  Future<MessageRecord> replyToMessage(MessageRecord target, String content) =>
      _insertMessage(target.conversationId, content, replyToId: target.id);

  Future<MessageRecord> _insertMessage(
    String conversationId,
    String content, {
    String? replyToId,
  }) async {
    final userId = _client.auth.currentUser?.id;
    final trimmed = content.trim();
    if (userId == null) throw StateError('Authentication is required.');
    if (trimmed.isEmpty || trimmed.length > ChatMessageLimits.textCharacters) {
      throw ArgumentError('Message must contain 1 to 10000 characters.');
    }
    final response = await _client
        .from('messages')
        .insert({
          'conversation_id': conversationId,
          'sender_id': userId,
          'content': trimmed,
          'reply_to_id': ?replyToId,
        })
        .select(_messageProjection)
        .single();
    return MessageRecord.fromJson(Map<String, dynamic>.from(response));
  }

  Map<String, dynamic> _messageKey(MessageRecord message) => {
    'p_id': message.id,
    'p_created_at': message.createdAt.toUtc().toIso8601String(),
  };

  Future<ChatMessageDetails> messageDetails(MessageRecord message) async {
    try {
      final json = await _client.rpc<Map<String, dynamic>>(
        'chat_message_details',
        params: _messageKey(message),
      );
      return ChatMessageDetails.fromJson(json);
    } on PostgrestException catch (error) {
      if (!_missingFunction(error)) rethrow;
      // Basic copy/reply works on older schemas, only after a protected reread.
      if (await getMessage(message) == null) {
        throw StateError('Message unavailable');
      }
      return const ChatMessageDetails(
        starred: false,
        actionsAvailable: false,
        canDeleteEveryone: false,
        reactions: [],
      );
    }
  }

  Future<Map<String, ChatMessageDetails>> messageDetailsBatch(
    String conversationId,
    List<MessageRecord> messages,
  ) async {
    if (messages.isEmpty) return const {};
    List<dynamic> rows;
    try {
      rows = await _client.rpc<List<dynamic>>(
        'chat_message_details_batch',
        params: {
          'p_conversation_id': conversationId,
          'p_ids': messages.map((m) => m.id).toList(),
        },
      );
    } on PostgrestException catch (error) {
      if (!_missingFunction(error)) rethrow;
      return const {};
    }
    return {
      for (final row in rows)
        row['id'] as String: ChatMessageDetails.fromJson(
          Map<String, dynamic>.from(row['details'] as Map),
        ),
    };
  }

  Future<bool?> isContactBlocked(String peerId) async {
    try {
      return await _client.rpc<bool>(
        'chat_contact_is_blocked',
        params: {'p_peer_id': peerId},
      );
    } on PostgrestException catch (error) {
      if (!_missingFunction(error)) rethrow;
      return null;
    }
  }

  Future<void> blockContact(String peerId, {required bool blocked}) async {
    await _client.rpc<void>(
      'set_chat_contact_block',
      params: {'p_peer_id': peerId, 'p_blocked': blocked},
    );
  }

  Future<void> reportMessage(
    MessageRecord message, {
    required String reason,
    required String notes,
    required String operationId,
  }) async {
    await _client.rpc<String>(
      'submit_chat_message_report',
      params: {
        ..._messageKey(message),
        'p_reason': reason,
        'p_notes': notes,
        'p_operation_id': operationId,
      },
    );
  }

  Future<void> pinMessage(MessageRecord message, {required bool pinned}) async {
    await _client.rpc<void>(
      'pin_chat_message',
      params: {..._messageKey(message), 'p_pinned': pinned},
    );
  }

  Future<void> forwardMessage(
    MessageRecord message,
    String targetConversationId,
  ) async {
    await _client.rpc<String>(
      'forward_chat_message',
      params: {
        ..._messageKey(message),
        'p_target_conversation_id': targetConversationId,
      },
    );
  }

  Future<void> editMessage(MessageRecord message, String content) async {
    await _client.rpc<void>(
      'edit_chat_message',
      params: {
        ..._messageKey(message),
        'p_content': content,
        'p_expected_content': message.content,
      },
    );
  }

  Future<void> deleteMessage(
    MessageRecord message, {
    bool everyone = false,
  }) async {
    await _client.rpc<void>(
      'delete_chat_message',
      params: {..._messageKey(message), 'p_everyone': everyone},
    );
  }

  Future<void> reactToMessage(MessageRecord message, String? emoji) async {
    await _client.rpc<void>(
      'react_to_chat_message',
      params: {..._messageKey(message), 'p_emoji': emoji},
    );
  }

  Future<void> starMessage(
    MessageRecord message, {
    required bool starred,
  }) async {
    await _client.rpc<void>(
      'star_chat_message',
      params: {..._messageKey(message), 'p_starred': starred},
    );
  }

  Future<List<MessageRecord>> searchMessages(
    String conversationId,
    String query, {
    int offset = 0,
  }) async {
    final term = query.trim();
    if (term.isEmpty || term.length > 120 || offset < 0) {
      throw ArgumentError('Invalid search page.');
    }
    List<dynamic> rows;
    try {
      rows = await _client.rpc<List<dynamic>>(
        'search_chat_messages',
        params: {
          'p_conversation_id': conversationId,
          'p_query': term,
          'p_offset': offset,
          'p_limit': 30,
        },
      );
    } on PostgrestException catch (error) {
      if (!_missingFunction(error)) rethrow;
      // Older hosted schemas lack the read-only RPC. Use the same authenticated
      // table/RLS boundary as history; never fall back after an authorization error.
      final literal = term
          .replaceAll(r'\', r'\\')
          .replaceAll('%', r'\%')
          .replaceAll('_', r'\_');
      rows = await _client
          .from('messages')
          .select(_messageProjection)
          .eq('conversation_id', conversationId)
          .isFilter('deleted_at', null)
          .ilike('content', '%$literal%')
          .order('created_at', ascending: false)
          .order('id', ascending: false)
          .range(offset, offset + 29);
    }
    return _withReplyPreviews(rows, conversationId);
  }

  Future<void> acknowledgeMessages(
    String conversationId,
    List<MessageRecord> messages, {
    bool read = false,
  }) async {
    if (messages.isEmpty ||
        messages.length > 100 ||
        messages.any((m) => m.conversationId != conversationId)) {
      throw ArgumentError('Invalid receipt page.');
    }
    await _client.rpc<void>(
      'acknowledge_chat_messages',
      params: {
        'p_conversation_id': conversationId,
        'p_messages': messages
            .map(
              (m) => {
                'id': m.id,
                'created_at': m.createdAt.toUtc().toIso8601String(),
              },
            )
            .toList(),
        'p_read': read,
        'p_expected_actor': _client.auth.currentUser?.id,
      },
    );
  }

  Future<ChatMessageReceiptInfo> messageReceiptInfo(
    MessageRecord message,
  ) async {
    final json = await _client.rpc<Map<String, dynamic>>(
      'chat_message_receipt_info',
      params: _messageKey(message),
    );
    return ChatMessageReceiptInfo.fromJson(json);
  }

  Future<void> markConversationRead(
    String conversationId, {
    required String messageId,
    required DateTime createdAt,
  }) async {
    await _client.rpc<void>(
      'mark_conversation_read',
      params: {
        'p_conversation_id': conversationId,
        'p_message_id': messageId,
        'p_message_created_at': createdAt.toUtc().toIso8601String(),
      },
    );
  }
}
