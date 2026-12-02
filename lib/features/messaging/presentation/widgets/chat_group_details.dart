import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import '../providers/conversation_provider.dart';
import 'chat_participant_picker.dart';

class ChatGroupDetails extends ConsumerStatefulWidget {
  const ChatGroupDetails({super.key, required this.conversation});
  final ConversationRecord conversation;
  @override
  ConsumerState<ChatGroupDetails> createState() => _ChatGroupDetailsState();
}

class _ChatGroupDetailsState extends ConsumerState<ChatGroupDetails> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(authControllerProvider);
    final source = ref.watch(conversationProvider(widget.conversation.id));
    if (source.isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (source.hasError) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: TextButton(
            onPressed: () =>
                ref.invalidate(conversationProvider(widget.conversation.id)),
            child: Text(t.shared.retry),
          ),
        ),
      );
    }
    final conversation = source.asData?.value;
    if (conversation == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(t.messaging.unavailable)),
      );
    }
    final member = conversation.members.where(
      (m) => m.userId == actor.user?.id,
    );
    if (!actor.isReady || member.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(t.messaging.unavailable)),
      );
    }
    final canManage =
        member.first.isAdmin || conversation.createdBy == actor.user?.id;
    final labels = t.messaging.workspace;
    return Scaffold(
      appBar: AppBar(title: Text(conversation.title ?? labels.groups)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            t.messaging.participant_count(count: conversation.members.length),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (canManage)
            OutlinedButton(
              onPressed: () =>
                  showChatMemberManagement(context, labels.manage_members),
              child: Text(labels.manage_members),
            ),
          TextField(
            decoration: InputDecoration(
              labelText: labels.members,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value.toLowerCase()),
          ),
          for (final member in conversation.members.where(
            (m) => (m.profile?.fullName ?? '').toLowerCase().contains(_query),
          ))
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
              title: Text(member.profile?.fullName ?? t.extracted.user),
              trailing: member.isAdmin
                  ? Tooltip(
                      message: labels.group_admin,
                      child: const Icon(Icons.shield_outlined),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}
