import 'package:horus/features/shared/data/models/shared_records.dart';

/// A server-authorized snapshot; client clocks never grant deletion access.
class ChatMessageDetails {
  const ChatMessageDetails({
    required this.starred,
    this.actionsAvailable = true,
    this.receiptInfoAvailable = false,
    this.pinned = false,
    this.canPin = false,
    this.forwarded = false,
    this.receiptsTracked = false,
    this.canAcknowledge = false,
    this.deliveryAcknowledged = false,
    this.readAcknowledged = false,
    this.deliveryStatus,
    required this.canDeleteEveryone,
    required this.reactions,
  });

  final bool actionsAvailable;
  final bool receiptInfoAvailable;
  final bool starred;
  final bool pinned;
  final bool canPin;
  final bool forwarded;
  final bool receiptsTracked;
  final bool canAcknowledge;
  final bool deliveryAcknowledged;
  final bool readAcknowledged;
  final MessageStatus? deliveryStatus;
  final bool canDeleteEveryone;
  final List<ChatReaction> reactions;

  factory ChatMessageDetails.fromJson(Map<String, dynamic> json) =>
      ChatMessageDetails(
        starred: json['starred'] == true,
        receiptInfoAvailable: json.containsKey('receipts_tracked'),
        pinned: json['pinned'] == true,
        canPin: json['can_pin'] == true,
        forwarded: json['forwarded'] == true,
        receiptsTracked: json['receipts_tracked'] == true,
        canAcknowledge: json['can_acknowledge'] == true,
        deliveryAcknowledged: json['my_delivery_acknowledged'] == true,
        readAcknowledged: json['my_read_acknowledged'] == true,
        deliveryStatus: switch (json['delivery_status']) {
          'sent' => MessageStatus.sent,
          'delivered' => MessageStatus.delivered,
          'read' => MessageStatus.read,
          _ => null,
        },
        canDeleteEveryone: json['can_delete_everyone'] == true,
        reactions: (json['reactions'] as List<dynamic>)
            .map(
              (row) => ChatReaction(
                emoji: (row as Map<String, dynamic>)['emoji'] as String,
                mine: row['mine'] == true,
              ),
            )
            .toList(growable: false),
      );
}

class ChatReaction {
  const ChatReaction({required this.emoji, required this.mine});
  final String emoji;
  final bool mine;
}
