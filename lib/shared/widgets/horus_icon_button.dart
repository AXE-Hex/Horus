import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_layout.dart';

enum HorusIconButtonVariant { standard, filled, tonal }

/// Accessible 44×44 icon action. Labels are localized by the caller.
class HorusIconButton extends StatelessWidget {
  const HorusIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = HorusIconButtonVariant.standard,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final HorusIconButtonVariant variant;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = selected
        ? theme.colorScheme.secondaryContainer
        : theme.colorScheme.primary;
    final foreground = selected
        ? theme.colorScheme.onSecondaryContainer
        : theme.colorScheme.onPrimary;

    final button = switch (variant) {
      HorusIconButtonVariant.standard => IconButton(
        tooltip: label,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppLayout.minimumTouchTarget),
          backgroundColor: selected
              ? theme.colorScheme.secondaryContainer
              : AppColors.transparent,
          foregroundColor: selected
              ? theme.colorScheme.onSecondaryContainer
              : theme.colorScheme.onSurfaceVariant,
        ),
        icon: Icon(icon),
      ),
      HorusIconButtonVariant.filled => IconButton.filled(
        tooltip: label,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppLayout.minimumTouchTarget),
          backgroundColor: background,
          foregroundColor: foreground,
        ),
        icon: Icon(icon),
      ),
      HorusIconButtonVariant.tonal => IconButton.filledTonal(
        tooltip: label,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppLayout.minimumTouchTarget),
        ),
        icon: Icon(icon),
      ),
    };

    return Semantics(button: true, label: label, child: button);
  }
}
