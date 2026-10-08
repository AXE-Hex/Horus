import 'package:flutter/material.dart';
import '../../core/theme/app_animations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/horus_theme_extensions.dart';

class AppProgressBar extends StatelessWidget {
  final double percentage; // 0.0 to 1.0
  final double height;

  const AppProgressBar({super.key, required this.percentage, this.height = 5.0})
    : assert(percentage >= 0.0 && percentage <= 1.0);

  Color _getProgressColor(double value, BuildContext context) {
    final theme = Theme.of(context);
    final semantic = theme.extension<HorusSemanticColors>();
    if (value >= 0.85) return AppColors.gold500; // Gold = Excellent
    if (value >= 0.70) return theme.colorScheme.primary; // Blue = Good
    if (value >= 0.60) {
      return semantic?.warning ?? AppColors.warning; // Medium
    }
    return semantic?.danger ?? AppColors.danger; // Poor
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.surfaceContainerHighest;
    final duration = AppMotion.duration(context, AppDurations.standard);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.progress),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: percentage),
        duration: duration,
        curve: AppMotion.curve(context, AppCurves.enterCurve),
        builder: (context, value, child) {
          return LinearProgressIndicator(
            value: value,
            minHeight: height,
            backgroundColor: bg,
            valueColor: AlwaysStoppedAnimation(
              _getProgressColor(value, context),
            ),
          );
        },
      ),
    );
  }
}
