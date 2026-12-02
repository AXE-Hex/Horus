import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// Content frame for major bottom-sheet workflows. Keep small confirmations in
/// dialogs and move multi-step tasks to full pages instead.
class HorusBottomSheet extends StatelessWidget {
  const HorusBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.maxHeightFactor = 0.9,
    this.padding = const EdgeInsets.all(AppSpacing.panelPadding),
  }) : assert(maxHeightFactor > 0 && maxHeightFactor <= 1);

  final Widget child;
  final Widget? title;
  final double maxHeightFactor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * maxHeightFactor;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                DefaultTextStyle(
                  style: Theme.of(context).textTheme.titleLarge!,
                  child: title!,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

Future<T?> showHorusBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useSafeArea = true,
  bool isDismissible = true,
  bool enableDrag = true,
  bool isScrollControlled = true,
}) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: useSafeArea,
  isDismissible: isDismissible,
  enableDrag: enableDrag,
  isScrollControlled: isScrollControlled,
  builder: builder,
);
