class ChatMessageReceiptInfo {
  const ChatMessageReceiptInfo({
    required this.tracked,
    required this.sentAt,
    required this.recipients,
  });
  final bool tracked;
  final DateTime sentAt;
  final List<ChatRecipientReceipt> recipients;

  factory ChatMessageReceiptInfo.fromJson(Map<String, dynamic> json) =>
      ChatMessageReceiptInfo(
        tracked: json['tracked'] == true,
        sentAt: DateTime.parse(json['sent_at'] as String),
        recipients: (json['recipients'] as List<dynamic>)
            .map(
              (row) => ChatRecipientReceipt.fromJson(
                Map<String, dynamic>.from(row as Map),
              ),
            )
            .toList(growable: false),
      );
}

class ChatRecipientReceipt {
  const ChatRecipientReceipt({
    required this.userId,
    this.name,
    this.deliveredAt,
    this.readAt,
  });
  final String userId;
  final String? name;
  final DateTime? deliveredAt;
  final DateTime? readAt;

  factory ChatRecipientReceipt.fromJson(Map<String, dynamic> json) =>
      ChatRecipientReceipt(
        userId: json['user_id'] as String,
        name: json['name'] as String?,
        deliveredAt: json['delivered_at'] == null
            ? null
            : DateTime.parse(json['delivered_at'] as String),
        readAt: json['read_at'] == null
            ? null
            : DateTime.parse(json['read_at'] as String),
      );
}
