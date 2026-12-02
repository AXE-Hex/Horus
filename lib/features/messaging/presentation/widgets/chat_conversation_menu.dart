import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/shared/widgets/horus_coming_soon.dart';
import 'chat_contact_privacy.dart';
import 'chat_workspace_flows.dart';
import 'chat_poll_composer.dart';

class ChatConversationMenu extends ConsumerWidget {
  const ChatConversationMenu({
    super.key,
    required this.conversation,
    required this.onSelectMessages,
  });
  final ConversationRecord conversation;
  final VoidCallback onSelectMessages;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = t.messaging.workspace;
    return PopupMenuButton<String>(
      tooltip: labels.conversation_menu,
      onSelected: (action) async {
        switch (action) {
          case 'select':
            onSelectMessages();
          case 'poll':
            await showChatFeature(context, const ChatPollComposer());
          case 'group':
            await showChatFeature(
              context,
              ChatGroupDetails(conversation: conversation),
            );
          case 'link':
            await showChatCallFlow(context, labels.call_link, link: true);
          case 'call':
            await showChatCallFlow(context, labels.group_call, group: true);
          case 'block':
            final peer = conversation.members
                .where(
                  (member) =>
                      member.userId !=
                      ref.read(authControllerProvider).user?.id,
                )
                .firstOrNull;
            if (peer != null) {
              await ChatContactPrivacy(
                peerId: peer.userId,
              ).change(context, ref);
            }
          default:
            final title = {
              'mute': labels.mute,
              'disappear': labels.disappearing,
              'report': labels.report_conversation,
              'clear': labels.clear_chat,
              'delete': labels.delete_chat,
            }[action]!;
            var duration = 0;
            await showDialog<void>(
              context: context,
              builder: (context) => StatefulBuilder(
                builder: (context, update) => AlertDialog(
                  title: Text(title),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          action == 'disappear'
                              ? labels.privacy_unavailable
                              : labels.confirm_unavailable,
                        ),
                        if (action == 'disappear' || action == 'mute')
                          DropdownButtonFormField<int>(
                            initialValue: duration,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: t.messaging.presence.duration,
                            ),
                            items: [
                              for (final (value, label) in [
                                (0, labels.off),
                                (1, labels.one_day),
                                (7, labels.one_week),
                                (30, labels.one_month),
                                (90, labels.quarter),
                              ])
                                DropdownMenuItem(
                                  value: value,
                                  child: Text(label),
                                ),
                            ],
                            onChanged: (value) =>
                                update(() => duration = value!),
                          ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(t.shared.cancel),
                    ),
                    FilledButton(
                      onPressed: () =>
                          showHorusComingSoon(context, feature: title),
                      child: Text(t.shared.confirm),
                    ),
                  ],
                ),
              ),
            );
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'select', child: Text(labels.select_messages)),
        PopupMenuItem(value: 'mute', child: Text(labels.mute)),
        PopupMenuItem(value: 'disappear', child: Text(labels.disappearing)),
        PopupMenuItem(value: 'link', child: Text(labels.call_link)),
        PopupMenuItem(value: 'call', child: Text(labels.group_call)),
        PopupMenuItem(value: 'poll', child: Text(labels.create_poll)),
        if (conversation.isGroup)
          PopupMenuItem(value: 'group', child: Text(labels.group_details)),
        PopupMenuItem(value: 'report', child: Text(labels.report_conversation)),
        if (!conversation.isGroup)
          PopupMenuItem(value: 'block', child: Text(t.messaging.block)),
        PopupMenuItem(value: 'clear', child: Text(labels.clear_chat)),
        PopupMenuItem(value: 'delete', child: Text(labels.delete_chat)),
      ],
    );
  }
}
