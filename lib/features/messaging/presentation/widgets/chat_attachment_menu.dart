import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horus/core/i18n/strings.g.dart';

enum ChatAttachmentAction {
  document,
  media,
  camera,
  audio,
  contact,
  poll,
  event,
  sticker,
}

/// The Material menu owns edge flipping, Escape, outside dismissal and focus.
class ChatAttachmentMenu extends StatefulWidget {
  const ChatAttachmentMenu({super.key, required this.onSelected});
  final ValueChanged<ChatAttachmentAction> onSelected;
  @override
  State<ChatAttachmentMenu> createState() => _ChatAttachmentMenuState();
}

class _ChatAttachmentMenuState extends State<ChatAttachmentMenu> {
  final _controller = MenuController();
  final _trigger = FocusNode(debugLabel: 'chat-attachment-trigger');
  @override
  void dispose() {
    _trigger.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = t.messaging.media;
    final theme = Theme.of(context);
    final desktop =
        MediaQuery.sizeOf(context).width >= 600 &&
        const {
          TargetPlatform.linux,
          TargetPlatform.macOS,
          TargetPlatform.windows,
        }.contains(theme.platform);
    final entries = [
      (
        ChatAttachmentAction.document,
        labels.document,
        Icons.description_outlined,
      ),
      (
        ChatAttachmentAction.media,
        labels.photos_videos,
        Icons.photo_library_outlined,
      ),
      (ChatAttachmentAction.camera, labels.camera, Icons.photo_camera_outlined),
      (ChatAttachmentAction.audio, labels.audio, Icons.headphones_outlined),
      (ChatAttachmentAction.contact, labels.contact, Icons.person_outline),
      (ChatAttachmentAction.poll, labels.poll, Icons.poll_outlined),
      (ChatAttachmentAction.event, labels.event, Icons.event_outlined),
      (
        ChatAttachmentAction.sticker,
        labels.new_sticker,
        Icons.add_reaction_outlined,
      ),
    ];
    return Focus(
      canRequestFocus: false,
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape &&
            _controller.isOpen) {
          _controller.close();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: MenuAnchor(
        controller: _controller,
        childFocusNode: _trigger,
        consumeOutsideTap: true,
        alignmentOffset: const Offset(0, -8),
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(
            theme.colorScheme.surfaceContainerHigh,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 4),
          ),
        ),
        menuChildren: [
          for (final (action, label, icon) in entries)
            MenuItemButton(
              key: ValueKey('chat-attach-${action.name}'),
              style: MenuItemButton.styleFrom(
                minimumSize: Size(216, desktop ? 36 : 44),
                padding: desktop
                    ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
                    : null,
                tapTargetSize: desktop
                    ? MaterialTapTargetSize.shrinkWrap
                    : MaterialTapTargetSize.padded,
                textStyle: theme.textTheme.labelMedium,
              ),
              leadingIcon: Icon(
                icon,
                size: 18,
                color: action.index.isEven
                    ? theme.colorScheme.primary
                    : theme.colorScheme.secondary,
              ),
              onPressed: () => widget.onSelected(action),
              child: Text(label),
            ),
        ],
        builder: (context, controller, child) => IconButton(
          key: const ValueKey('chat-attachment-menu'),
          focusNode: _trigger,
          tooltip: labels.attach,
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
              _trigger.requestFocus();
            }
          },
          icon: const Icon(Icons.attach_file),
        ),
      ),
    );
  }
}
