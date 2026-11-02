import 'chat_presence_controls.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'chat_contact_privacy.dart';
import 'chat_lock_gate.dart';
import 'chat_presentation.dart';

/// Only supported actions are exposed; presence/calling is not fabricated.
class ChatConversationHeader extends StatelessWidget {
  const ChatConversationHeader({
    super.key,
    required this.conversation,
    required this.currentUserId,
    required this.onSearch,
    required this.onRefresh,
    this.showBack = true,
    this.legacyProfessorContext = false,
  });
  final ConversationRecord conversation;
  final String? currentUserId;
  final VoidCallback onSearch;
  final VoidCallback onRefresh;
  final bool showBack;
  final bool legacyProfessorContext;
  @override
  Widget build(BuildContext context) {
    final peers = conversation.members.where((m) => m.userId != currentUserId);
    final profile = peers.firstOrNull?.profile;
    final name = conversation.isGroup
        ? conversation.title ?? t.academic.groups
        : profile?.fullName ?? t.extracted.user;
    final identity = Row(
      children: [
        ChatAvatar(
          name: name,
          url: conversation.isGroup ? null : profile?.avatarUrl,
          isGroup: conversation.isGroup,
          size: 44,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                legacyProfessorContext ? t.academic.ta_team_chat : name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: chatTextStyle(
                  Theme.of(context).textTheme.titleLarge,
                )?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (!conversation.isGroup && peers.isNotEmpty)
                ChatPresenceLabel(userId: peers.first.userId),
              if (conversation.isGroup)
                Text(
                  t.messaging.participant_count(
                    count: conversation.members.length,
                  ),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
            ],
          ),
        ),
      ],
    );
    final tools = [
      const ChatPresenceSettingsButton(),
      ChatLockButton(conversationId: conversation.id),
      if (!conversation.isGroup)
        for (final peer in peers) ChatContactPrivacy(peerId: peer.userId),
      IconButton(
        tooltip: t.messaging.search_messages,
        onPressed: onSearch,
        icon: const Icon(Icons.search),
      ),
    ];
    final refresh = IconButton(
      tooltip: t.messaging.refresh,
      onPressed: onRefresh,
      icon: const Icon(Icons.refresh_rounded),
    );
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow =
                constraints.maxWidth < 560 ||
                MediaQuery.textScalerOf(context).scale(16) > 24;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (showBack) const ChatBackButton(),
                    Expanded(child: identity),
                    if (!narrow) ...tools,
                    refresh,
                  ],
                ),
                if (narrow)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Wrap(children: tools),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
