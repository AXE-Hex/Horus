import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:intl/intl.dart';
import '../providers/conversation_provider.dart';

class ChatMessageInfo extends ConsumerWidget {
  const ChatMessageInfo({super.key, required this.message});
  final MessageRecord message;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(messageReceiptInfoProvider(message));
    final record = info.asData?.value;
    final rows = math.max(1, record?.recipients.length ?? 0);
    final baseHeight = record == null
        ? 120.0
        : record.tracked
        ? rows * 116.0 + 52
        : 160.0;
    final contentHeight = math.min(
      baseHeight * MediaQuery.textScalerOf(context).scale(1),
      MediaQuery.sizeOf(context).height * .5,
    );
    String timestamp(DateTime? value) => value == null
        ? t.messaging.not_acknowledged
        : DateFormat.yMd(
            Localizations.localeOf(context).toString(),
          ).add_Hms().format(value.toLocal());
    return AlertDialog(
      title: Text(t.messaging.message_info),
      content: SizedBox(
        width: 560,
        height: contentHeight,
        child: info.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () =>
                  ref.invalidate(messageReceiptInfoProvider(message)),
              child: Text(t.shared.retry),
            ),
          ),
          data: (record) {
            if (record == null) return Text(t.messaging.unavailable);
            if (!record.tracked) {
              return SingleChildScrollView(
                child: Text(t.messaging.legacy_receipts),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${t.messaging.sent}: ${timestamp(record.sentAt)}'),
                const Divider(),
                Expanded(
                  child: record.recipients.isEmpty
                      ? Center(child: Text(t.messaging.no_receipt_recipients))
                      : ListView.builder(
                          itemCount: record.recipients.length,
                          itemBuilder: (context, index) {
                            final recipient = record.recipients[index];
                            return ListTile(
                              title: Text(
                                recipient.name ??
                                    t.messaging.former_participant,
                              ),
                              subtitle: Text(
                                '${t.messaging.delivered}: ${timestamp(recipient.deliveredAt)}\n${t.extracted.read}: ${timestamp(recipient.readAt)}',
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.shared.close),
        ),
      ],
    );
  }
}
