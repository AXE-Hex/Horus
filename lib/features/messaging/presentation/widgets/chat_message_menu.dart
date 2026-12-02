import 'package:horus/shared/widgets/horus_coming_soon.dart';
import 'chat_emoji_picker.dart';
import 'chat_message_attachments.dart';
import '../providers/chat_media_provider.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'chat_forward_picker.dart';
import 'chat_report_dialog.dart';
import 'chat_message_info.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';

enum _MessageAction {
  copy,
  reply,
  edit,
  deleteMe,
  deleteEveryone,
  star,
  react,
  pin,
  forward,
  report,
  info,
  download,
}

/// All persisted actions are checked again by the database when executed.
class ChatMessageMenu extends ConsumerWidget {
  const ChatMessageMenu({
    super.key,
    required this.message,
    required this.child,
    required this.onReply,
    required this.onEdit,
    required this.onChanged,
    this.selected,
    this.onSelection,
  });

  final MessageRecord message;
  final Widget child;
  final ValueChanged<MessageRecord> onReply;
  final ValueChanged<MessageRecord> onEdit;
  final VoidCallback onChanged;
  final bool? selected;
  final ValueChanged<bool?>? onSelection;

  bool _current(WidgetRef ref, AuthState actor) =>
      identical(ref.read(authControllerProvider), actor) &&
      actor.isReady &&
      actor.hasPermission(RolePermission.accessMessaging);

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    Offset position,
  ) async {
    final actor = ref.read(authControllerProvider);
    if (!_current(ref, actor)) return;
    final repository = ref.read(conversationRepositoryProvider);
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final menuPosition = RelativeRect.fromSize(
      overlay.globalToLocal(position) & Size.zero,
      overlay.size,
    );
    try {
      final details = await repository.messageDetails(message);
      if (!context.mounted) return;
      if (!_current(ref, actor)) return;
      final own = message.senderId == actor.user?.id;
      final indexed = ref
          .read(chatAttachmentIndexProvider(message.conversationId))
          .asData
          ?.value[message.id];
      final single = ref
          .read(chatMessageAttachmentsProvider((message.id, message.createdAt)))
          .asData
          ?.value;
      final hasPrivateMedia =
          indexed?.isNotEmpty == true || single?.isNotEmpty == true;
      String? quickReaction;
      final action = await showMenu<_MessageAction>(
        context: context,
        position: menuPosition,
        semanticLabel: t.messaging.actions,
        items: [
          if (details.actionsAvailable)
            PopupMenuItem(
              enabled: false,
              height: 56,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final emoji in chatQuickReactions)
                      IconButton(
                        tooltip: emoji,
                        onPressed: () {
                          quickReaction = emoji;
                          Navigator.pop(context, _MessageAction.react);
                        },
                        icon: Text(emoji),
                      ),
                    IconButton(
                      tooltip: t.messaging.react,
                      onPressed: () =>
                          Navigator.pop(context, _MessageAction.react),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ),
          if (hasPrivateMedia)
            PopupMenuItem(
              value: _MessageAction.download,
              child: Text(t.messaging.media.download),
            ),
          PopupMenuItem(
            value: _MessageAction.reply,
            child: Text(t.messaging.reply),
          ),
          PopupMenuItem(
            value: _MessageAction.copy,
            child: Text(t.messaging.copy),
          ),
          if (details.actionsAvailable)
            PopupMenuItem(
              value: _MessageAction.forward,
              child: Text(t.messaging.forward),
            ),
          if (details.canPin)
            PopupMenuItem(
              value: _MessageAction.pin,
              child: Text(details.pinned ? t.messaging.unpin : t.messaging.pin),
            ),
          if (own && details.receiptInfoAvailable)
            PopupMenuItem(
              value: _MessageAction.info,
              child: Text(t.messaging.message_info),
            ),
          if (own && details.actionsAvailable)
            PopupMenuItem(
              value: _MessageAction.edit,
              child: Text(t.messaging.editing),
            ),
          if (details.actionsAvailable)
            PopupMenuItem(
              value: _MessageAction.react,
              child: Text(t.messaging.react),
            ),
          if (details.actionsAvailable)
            PopupMenuItem(
              value: _MessageAction.star,
              child: Text(
                details.starred ? t.messaging.unstar : t.messaging.star,
              ),
            ),
          if (details.actionsAvailable)
            PopupMenuItem(
              value: _MessageAction.report,
              child: Text(t.messaging.report),
            ),
          if (details.actionsAvailable)
            PopupMenuItem(
              value: _MessageAction.deleteMe,
              child: Text(t.messaging.delete_me),
            ),
          if (details.canDeleteEveryone)
            PopupMenuItem(
              value: _MessageAction.deleteEveryone,
              child: Text(t.messaging.delete_everyone),
            ),
        ],
      );
      if (action == null || !context.mounted || !_current(ref, actor)) return;
      switch (action) {
        case _MessageAction.download:
          await showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(t.messaging.media.download),
              content: SingleChildScrollView(
                child: ChatMessageAttachments(
                  message: message,
                  showExports: true,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(t.shared.close),
                ),
              ],
            ),
          );
        case _MessageAction.info:
          await showDialog<void>(
            context: context,
            builder: (_) => ChatMessageInfo(message: message),
          );
        case _MessageAction.report:
          await showDialog<bool>(
            context: context,
            builder: (_) => ChatReportDialog(message: message),
          );
        case _MessageAction.copy:
          await Clipboard.setData(ClipboardData(text: message.content));
        case _MessageAction.reply:
          onReply(message);
        case _MessageAction.edit:
          onEdit(message);
        case _MessageAction.pin:
          await repository.pinMessage(message, pinned: !details.pinned);
        case _MessageAction.forward:
          final destination = await showDialog<String>(
            context: context,
            builder: (_) => const ChatForwardPicker(),
          );
          if (destination == null ||
              !context.mounted ||
              !_current(ref, actor)) {
            return;
          }
          if (hasPrivateMedia || message.mediaUrl != null) {
            await showHorusComingSoon(context, feature: t.messaging.forward);
            return;
          }
          await repository.forwardMessage(message, destination);
        case _MessageAction.star:
          await repository.starMessage(message, starred: !details.starred);
        case _MessageAction.react:
          final reaction =
              quickReaction ??
              await _reaction(context, details.reactions.any((r) => r.mine));
          if (reaction == null || !context.mounted || !_current(ref, actor)) {
            return;
          }
          await repository.reactToMessage(
            message,
            reaction.isEmpty ? null : reaction,
          );
        case _MessageAction.deleteMe:
        case _MessageAction.deleteEveryone:
          final confirmed = await _confirmDelete(context);
          if (!confirmed || !context.mounted || !_current(ref, actor)) return;
          await repository.deleteMessage(
            message,
            everyone: action == _MessageAction.deleteEveryone,
          );
      }
      if (context.mounted && _current(ref, actor)) onChanged();
    } catch (_) {
      if (context.mounted && _current(ref, actor)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.messaging.action_failed)));
      }
    }
  }

  Future<bool> _confirmDelete(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.messaging.confirm_delete),
          content: Text(t.messaging.delete_window),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.shared.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.shared.confirm),
            ),
          ],
        ),
      ) ??
      false;

  Future<String?> _reaction(BuildContext context, bool hasReaction) async {
    if (!hasReaction) return showChatEmojiPanel(context);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.messaging.react),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, ''),
            child: Text(t.messaging.remove_reaction),
          ),
          TextButton(
            onPressed: () async {
              final reaction = await showChatEmojiPanel(context);
              if (context.mounted && reaction != null) {
                Navigator.pop(context, reaction);
              }
            },
            child: Text(t.messaging.emoji),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = Semantics(
      container: true,
      explicitChildNodes: true,
      customSemanticsActions: {
        CustomSemanticsAction(label: t.messaging.actions): () =>
            _open(context, ref, Offset.zero),
      },
      child: GestureDetector(
        onLongPressStart: (details) =>
            _open(context, ref, details.globalPosition),
        onSecondaryTapUp: (details) =>
            _open(context, ref, details.globalPosition),
        child: Align(
          alignment:
              message.senderId == ref.watch(authControllerProvider).user?.id
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Stack(
            children: [
              child,
              PositionedDirectional(
                top: 0,
                end: 0,
                child: IconButton(
                  tooltip: t.messaging.actions,
                  onPressed: () {
                    final box = context.findRenderObject()! as RenderBox;
                    _open(
                      context,
                      ref,
                      box.localToGlobal(Offset(box.size.width / 2, 0)),
                    );
                  },
                  icon: Icon(
                    Icons.more_horiz,
                    size: 18,
                    color:
                        message.senderId ==
                            ref.watch(authControllerProvider).user?.id
                        ? AppColors.white
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected == null) return body;
    return Row(
      children: [
        Checkbox(
          value: selected,
          onChanged: onSelection,
          semanticLabel: t.messaging.workspace.select_messages,
        ),
        Expanded(child: body),
      ],
    );
  }
}
