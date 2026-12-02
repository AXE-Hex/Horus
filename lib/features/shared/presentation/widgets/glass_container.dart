import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/theme/app_shadows.dart';
import 'package:horus/core/theme/app_spacing.dart';

class GlassContainer extends ConsumerWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final Gradient? gradient;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;
  final double blur;
  final double opacity;

  const GlassContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius,
    this.onTap,
    this.onLongPress,
    this.color,
    this.gradient,
    this.border,
    this.boxShadow,
    this.blur = 30.0,
    this.opacity = 0.08,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const defaultRadius = AppRadius.card;
    final BorderRadius radius =
        borderRadius ?? BorderRadius.circular(defaultRadius);

    return _buildSurface(context, radius);
  }

  Widget _buildSurface(BuildContext context, BorderRadius radius) {
    final container = Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).colorScheme.surface,
        gradient: gradient,
        borderRadius: radius,
        border:
            border ??
            Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow:
            boxShadow ?? AppShadows.forBrightness(Theme.of(context).brightness),
      ),
      child: child,
    );

    if (onTap != null || onLongPress != null) {
      return Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: radius,
          child: container,
        ),
      );
    }
    return container;
  }
}
