import 'package:flutter/material.dart';

/// A read acknowledgement requires a foreground, current route and a visible
/// bubble. Lazy-list cache construction alone must never mark a message read.
class ChatMessageVisibility extends StatefulWidget {
  const ChatMessageVisibility({
    super.key,
    required this.enabled,
    required this.onVisible,
    required this.child,
  });
  final bool enabled;
  final VoidCallback onVisible;
  final Widget child;
  @override
  State<ChatMessageVisibility> createState() => _ChatMessageVisibilityState();
}

class _ChatMessageVisibilityState extends State<ChatMessageVisibility>
    with WidgetsBindingObserver {
  ScrollPosition? _position;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (!identical(position, _position)) {
      _position?.removeListener(_schedule);
      _position = position;
      _position?.addListener(_schedule);
    }
    _schedule();
  }

  @override
  void didUpdateWidget(ChatMessageVisibility oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _schedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _position?.removeListener(_schedule);
    super.dispose();
  }

  void _schedule() {
    if (_scheduled || !widget.enabled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted ||
          !widget.enabled ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
      final box = context.findRenderObject();
      final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
      if (box is! RenderBox ||
          viewport is! RenderBox ||
          !box.hasSize ||
          !viewport.hasSize) {
        return;
      }
      final bubble = box.localToGlobal(Offset.zero) & box.size;
      final bounds = viewport.localToGlobal(Offset.zero) & viewport.size;
      final visible = bubble.intersect(bounds);
      final requiredHeight =
          (bubble.height < bounds.height ? bubble.height : bounds.height) / 2;
      if (!visible.isEmpty && visible.height >= requiredHeight) {
        widget.onVisible();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _schedule();
    return widget.child;
  }
}
