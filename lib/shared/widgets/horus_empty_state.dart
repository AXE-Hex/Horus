import 'package:flutter/material.dart';

import '../../core/theme/app_animations.dart';
import '../../core/theme/app_spacing.dart';

/// Empty content state. All copy is supplied by the owning feature/locales.
class HorusEmptyState extends StatelessWidget {
  const HorusEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconSize = 48,
    this.pulseIcon = false,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final double iconSize;
  final bool pulseIcon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final duration = AppMotion.duration(context, AppDurations.standard);
    final iconColor = theme.colorScheme.onSurfaceVariant;
    final iconWidget = Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: iconSize, color: iconColor),
    );

    final animatedIcon = pulseIcon && duration != Duration.zero
        ? TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.96, end: 1),
            duration: duration,
            curve: AppMotion.curve(context, AppCurves.enterCurve),
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: iconWidget,
          )
        : iconWidget;

    return Semantics(
      liveRegion: true,
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                animatedIcon,
                const SizedBox(height: AppSpacing.fieldSpacing),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (action != null) ...[
                  const SizedBox(height: AppSpacing.fieldSpacing),
                  action!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
