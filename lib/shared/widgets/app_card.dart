import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_shadows.dart';

enum AppCardVariant { standard, academic, premium }

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final BorderSide? borderSide;
  final AppCardVariant variant;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.borderSide,
    this.variant = AppCardVariant.standard,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = switch (variant) {
      AppCardVariant.standard => (
        color: theme.colorScheme.surface,
        border:
            borderSide ?? BorderSide(color: theme.colorScheme.outlineVariant),
        shadows: AppShadows.none,
      ),
      AppCardVariant.academic => (
        color: theme.colorScheme.surfaceContainerLow,
        border:
            borderSide ?? BorderSide(color: theme.colorScheme.outlineVariant),
        shadows: AppShadows.none,
      ),
      AppCardVariant.premium => (
        color: theme.colorScheme.surface,
        border: borderSide ?? BorderSide(color: AppColors.gold500, width: 1),
        shadows: AppShadows.forBrightness(theme.brightness, level: 1),
      ),
    };

    final cardWidget = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? semantic.color,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.fromBorderSide(semantic.border),
        boxShadow: semantic.shadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
              child: child,
            ),
          ),
        ),
      ),
    );

    return cardWidget;
  }
}

class UniversityCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  const UniversityCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.card);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        gradient: AppColors.universityCardGradient,
        borderRadius: radius,
        border: Border.fromBorderSide(AppBorders.goldSubtle),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Stable Horus naming for new consumers; [AppCard] remains the compatibility
/// implementation used by current feature screens.
typedef HorusCard = AppCard;
