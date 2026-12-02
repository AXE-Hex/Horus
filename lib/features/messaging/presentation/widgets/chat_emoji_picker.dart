import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';

const chatQuickReactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];
const _emoji = [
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
  '😢',
  '🔥',
  '💯',
  '🥳',
  '🤔',
  '🙌',
  '👋',
  '⭐',
  '😍',
  '😎',
  '💪',
  '🎓',
];

Future<String?> showChatEmojiPanel(
  BuildContext context, {
  int initialTab = 0,
}) => showModalBottomSheet<String>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 520),
  builder: (context) => DefaultTabController(
    length: 3,
    initialIndex: initialTab,
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .55,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    t.messaging.emoji,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              CloseButton(),
            ],
          ),
          TabBar(
            tabs: [
              Tab(text: t.messaging.emoji),
              Tab(text: t.messaging.workspace.gifs),
              Tab(text: t.messaging.workspace.stickers),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                GridView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 64,
                    mainAxisExtent: 56,
                  ),
                  itemCount: _emoji.length,
                  itemBuilder: (context, i) => TextButton(
                    onPressed: () => Navigator.pop(context, _emoji[i]),
                    child: Text(
                      _emoji[i],
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
                for (var i = 0; i < 2; i++)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(t.shared.coming_soon),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);

Future<void> insertChatEmoji(
  BuildContext context,
  TextEditingController controller,
  FocusNode focusNode,
) async {
  final emoji = await showChatEmojiPanel(context);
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
