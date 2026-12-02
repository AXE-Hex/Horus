import 'package:horus/features/messaging/domain/chat_message_limits.dart';
import 'chat_attachment.dart';

/// Persisted user-initiated send intent, distinct from a draft or sent message.
class ChatPendingMessage {
  const ChatPendingMessage({
    required this.operationId,
    required this.senderId,
    required this.conversationId,
    required this.content,
    required this.queuedAt,
    this.replyToId,
    this.attempts = 0,
    this.needsRetry = false,
    this.attachments = const [],
  });
  final String operationId;
  final String senderId;
  final String conversationId;
  final String content;
  final String? replyToId;
  final DateTime queuedAt;
  final int attempts;
  final bool needsRetry;
  final List<ChatPendingAttachment> attachments;

  ChatPendingMessage withAttempt({
    required int attempts,
    bool needsRetry = false,
    List<ChatPendingAttachment>? attachments,
  }) => ChatPendingMessage(
    operationId: operationId,
    senderId: senderId,
    conversationId: conversationId,
    content: content,
    queuedAt: queuedAt,
    replyToId: replyToId,
    attempts: attempts,
    needsRetry: needsRetry,
    attachments: attachments ?? this.attachments,
  );

  Map<String, Object?> toJson() => {
    'operation_id': operationId,
    'sender_id': senderId,
    'conversation_id': conversationId,
    'content': content,
    'reply_to_id': replyToId,
    'queued_at': queuedAt.toUtc().toIso8601String(),
    'attempts': attempts,
    'needs_retry': needsRetry,
    'attachments': attachments.map((a) => a.toJson()).toList(),
  };

  factory ChatPendingMessage.fromJson(Map<String, dynamic> row) {
    final content = row['content'] as String;
    final attempts = row['attempts'] as int;
    if (content.trim().isEmpty ||
        content.length > ChatMessageLimits.textCharacters ||
        attempts < 0) {
      throw const FormatException('Invalid pending message');
    }
    return ChatPendingMessage(
      operationId: row['operation_id'] as String,
      senderId: row['sender_id'] as String,
      conversationId: row['conversation_id'] as String,
      content: content,
      replyToId: row['reply_to_id'] as String?,
      queuedAt: DateTime.parse(row['queued_at'] as String),
      attempts: attempts,
      needsRetry: row['needs_retry'] as bool,
      attachments: [
        for (final a in row['attachments'] as List? ?? const [])
          ChatPendingAttachment.fromJson(Map<String, dynamic>.from(a as Map)),
      ],
    );
  }
}
