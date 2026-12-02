import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_shadows.dart';
import 'horus_glass_surface.dart';

enum AppCardVariant { standard, academic, premium }

class AppCard extends StatefulWidget {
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
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _hovered = false;
  bool _focused = false;
  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final padding = widget.padding;
    final margin = widget.margin;
    final onTap = widget.onTap;
    final backgroundColor = widget.backgroundColor;
    final borderSide = widget.borderSide;
    final variant = widget.variant;
    final highlighted = onTap != null && (_hovered || _focused);
    final motion = HorusVisualEffects.enabledOf(context);

    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final semantic = switch (variant) {
      AppCardVariant.standard => (
        color: theme.colorScheme.surface,
        border:
            borderSide ?? BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      AppCardVariant.academic => (
        color: dark ? AppColors.navy800 : AppColors.navy100,
        border:
            borderSide ??
            BorderSide(color: dark ? AppColors.navy600 : AppColors.navy200),
      ),
      AppCardVariant.premium => (
        color: dark ? AppColors.navy900 : AppColors.warmWhite,
        border: borderSide ?? AppBorders.goldSubtle,
      ),
    };

    final cardWidget = AnimatedContainer(
      duration: motion ? const Duration(milliseconds: 180) : Duration.zero,
      curve: Curves.easeOutCubic,
      transform: Matrix4.translationValues(
        0,
        highlighted && motion ? -3 : 0,
        0,
      ),
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? semantic.color,
        gradient:
            dark &&
                backgroundColor == null &&
                variant == AppCardVariant.standard
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.darkBackground, AppColors.darkSurface],
              )
            : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.fromBorderSide(
          highlighted
              ? BorderSide(
                  color: theme.colorScheme.primary.withValues(alpha: .55),
                )
              : semantic.border,
        ),
        boxShadow: AppShadows.forBrightness(
          theme.brightness,
          level: variant == AppCardVariant.premium ? 2 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: onTap,
            onHover: (value) => setState(() => _hovered = value),
            onFocusChange: (value) => setState(() => _focused = value),
            child: Padding(
              padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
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
    final radius = BorderRadius.circular(AppRadius.md);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        gradient: AppColors.universityCardGradient,
        borderRadius: radius,
        border: Border.fromBorderSide(AppBorders.goldSubtle),
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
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
