import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/horus_theme_extensions.dart';

enum AppBadgeSemanticState { success, warning, danger, info }

/// Compact labeled badge. Semantic factories resolve through the active theme;
/// the general constructor remains for caller-defined non-status decoration.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.border,
    this.semanticState,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final BoxBorder? border;
  final AppBadgeSemanticState? semanticState;

  factory AppBadge.success({required String label, Key? key}) => AppBadge(
    key: key,
    label: label,
    backgroundColor: AppColors.successBg,
    textColor: AppColors.success,
    semanticState: AppBadgeSemanticState.success,
  );

  factory AppBadge.warning({required String label, Key? key}) => AppBadge(
    key: key,
    label: label,
    backgroundColor: AppColors.warningBg,
    textColor: AppColors.warning,
    semanticState: AppBadgeSemanticState.warning,
  );

  factory AppBadge.danger({required String label, Key? key}) => AppBadge(
    key: key,
    label: label,
    backgroundColor: AppColors.dangerBg,
    textColor: AppColors.danger,
    semanticState: AppBadgeSemanticState.danger,
  );

  factory AppBadge.info({required String label, Key? key}) => AppBadge(
    key: key,
    label: label,
    backgroundColor: AppColors.infoBg,
    textColor: AppColors.info,
    semanticState: AppBadgeSemanticState.info,
  );

  factory AppBadge.gold({required String label, Key? key}) => AppBadge(
    key: key,
    label: label,
    backgroundColor: AppColors.gold100,
    textColor: AppColors.gold700,
    border: Border.all(color: AppColors.gold500, width: 1),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = theme.extension<HorusSemanticColors>();
    var resolvedBackground = backgroundColor;
    var resolvedForeground = textColor;

    if (semantic != null && semanticState != null) {
      final pair = switch (semanticState!) {
        AppBadgeSemanticState.success => (
          semantic.successContainer,
          semantic.onSuccessContainer,
        ),
        AppBadgeSemanticState.warning => (
          semantic.warningContainer,
          semantic.onWarningContainer,
        ),
        AppBadgeSemanticState.danger => (
          semantic.dangerContainer,
          semantic.onDangerContainer,
        ),
        AppBadgeSemanticState.info => (
          semantic.infoContainer,
          semantic.onInfoContainer,
        ),
      };
      resolvedBackground = pair.$1;
      resolvedForeground = pair.$2;
    }

    return Semantics(
      label: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 24),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: resolvedBackground,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: border,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: resolvedForeground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

typedef HorusBadge = AppBadge;
