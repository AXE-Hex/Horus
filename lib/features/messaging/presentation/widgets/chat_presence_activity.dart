import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/chat_presence_provider.dart';

class ChatPresenceActivity extends ConsumerWidget {
  const ChatPresenceActivity({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(chatPresenceProvider);
    void touch() => ref.read(chatPresenceProvider.notifier).touch();
    return Listener(
      onPointerDown: (_) => touch(),
      onPointerHover: (_) => touch(),
      onPointerMove: (_) => touch(),
      onPointerSignal: (_) => touch(),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, _) {
          touch();
          return KeyEventResult.ignored;
        },
        child: child,
      ),
    );
  }
}
