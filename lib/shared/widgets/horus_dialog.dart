import 'package:flutter/material.dart';

/// Dialog layout wrapper. The caller owns localized copy and business actions.
class HorusDialog extends StatelessWidget {
  const HorusDialog({
    super.key,
    this.title,
    required this.content,
    this.actions = const [],
    this.semanticLabel,
    this.scrollable = true,
  });

  final Widget? title;
  final Widget content;
  final List<Widget> actions;
  final String? semanticLabel;
  final bool scrollable;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: title,
    content: content,
    actions: actions,
    semanticLabel: semanticLabel,
    scrollable: scrollable,
    actionsAlignment: MainAxisAlignment.end,
    actionsOverflowAlignment: OverflowBarAlignment.end,
  );
}

Future<T?> showHorusDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? barrierLabel,
}) => showDialog<T>(
  context: context,
  barrierDismissible: barrierDismissible,
  barrierLabel: barrierLabel,
  builder: builder,
);
