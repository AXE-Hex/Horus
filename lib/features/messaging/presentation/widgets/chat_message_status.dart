import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import '../../data/models/chat_message_details.dart';
import 'chat_presentation.dart';

class ChatMessageStatus extends StatelessWidget {
  const ChatMessageStatus({
    super.key,
    required this.message,
    required this.currentUserId,
    required this.foreground,
    this.details,
  });
  final MessageRecord message;
  final String? currentUserId;
  final Color foreground;
  final ChatMessageDetails? details;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final own = message.senderId == currentUserId;
    final deliveryStatus = details?.deliveryStatus ?? message.status;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          if (message.isEdited)
            Text(
              t.messaging.edited,
              style: chatTextStyle(
                theme.textTheme.labelSmall,
              )?.copyWith(color: foreground.withValues(alpha: .8)),
            ),
          Tooltip(
            message: DateFormat.yMMMd(
              Localizations.localeOf(context).toString(),
            ).add_Hm().format(message.createdAt.toLocal()),
            child: Text(
              DateFormat.Hm(
                Localizations.localeOf(context).toString(),
              ).format(message.createdAt.toLocal()),
              style: chatTextStyle(
                theme.textTheme.labelSmall,
              )?.copyWith(color: foreground.withValues(alpha: .8)),
            ),
          ),
          if (own &&
              {
                MessageStatus.sent,
                MessageStatus.delivered,
                MessageStatus.read,
              }.contains(deliveryStatus))
            Tooltip(
              message: switch (deliveryStatus) {
                MessageStatus.read => t.extracted.read,
                MessageStatus.delivered => t.messaging.delivered,
                _ => t.messaging.sent,
              },
              child: Icon(
                deliveryStatus == MessageStatus.sent
                    ? Icons.check_rounded
                    : Icons.done_all_rounded,
                size: 16,
                color: foreground,
                semanticLabel: switch (deliveryStatus) {
                  MessageStatus.read => t.extracted.read,
                  MessageStatus.delivered => t.messaging.delivered,
                  _ => t.messaging.sent,
                },
              ),
            ),
        ],
      ),
    );
  }
}
