import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';

Future<void> insertChatEmoji(
  BuildContext context,
  TextEditingController controller,
  FocusNode focusNode,
) async {
  final emoji = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t.messaging.emoji,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final symbol in const [
                  '😀',
                  '😊',
                  '❤️',
                  '👍',
                  '👏',
                  '🙏',
                  '🎉',
                  '📚',
                  '✅',
                  '💡',
                  '😂',
                  '😮',
                ])
                  TextButton(
                    onPressed: () => Navigator.pop(context, symbol),
                    child: Text(
                      symbol,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted || emoji == null) return;
  final selection = controller.selection;
  final start = selection.isValid ? selection.start : controller.text.length;
  final end = selection.isValid ? selection.end : controller.text.length;
  controller.value = TextEditingValue(
    text: controller.text.replaceRange(start, end, emoji),
    selection: TextSelection.collapsed(offset: start + emoji.length),
  );
  focusNode.requestFocus();
}
