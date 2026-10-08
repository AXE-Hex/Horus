import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/horus_theme_extensions.dart';

enum HorusStatusKind {
  available,
  selected,
  full,
  locked,
  conflict,
  disabled,
  unavailable,
  success,
  warning,
  info,
}

/// Non-interactive status indicator. Meaning is always carried by localized
/// text and an icon as well as color.
class HorusStatusChip extends StatelessWidget {
  const HorusStatusChip({
    super.key,
    required this.label,
    required this.kind,
    this.semanticLabel,
  });

  final String label;
  final HorusStatusKind kind;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<HorusSemanticColors>();
    final (icon, background, foreground) = switch (kind) {
      HorusStatusKind.available => (
        Icons.check_circle_outline,
        semantic?.infoContainer ?? scheme.secondaryContainer,
        semantic?.onInfoContainer ?? scheme.onSecondaryContainer,
      ),
      HorusStatusKind.selected => (
        Icons.check_circle,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      HorusStatusKind.full => (
        Icons.group_outlined,
        semantic?.warningContainer ?? scheme.tertiaryContainer,
        semantic?.onWarningContainer ?? scheme.onTertiaryContainer,
      ),
      HorusStatusKind.locked => (
        Icons.lock_outline,
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
      ),
      HorusStatusKind.conflict => (
        Icons.error_outline,
        semantic?.dangerContainer ?? scheme.errorContainer,
        semantic?.onDangerContainer ?? scheme.onErrorContainer,
      ),
      HorusStatusKind.disabled => (
        Icons.block_outlined,
        scheme.surfaceContainerHigh,
        semantic?.disabled ?? scheme.onSurfaceVariant,
      ),
      HorusStatusKind.unavailable => (
        Icons.remove_circle_outline,
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
      ),
      HorusStatusKind.success => (
        Icons.check_circle_outline,
        semantic?.successContainer ?? scheme.secondaryContainer,
        semantic?.onSuccessContainer ?? scheme.onSecondaryContainer,
      ),
      HorusStatusKind.warning => (
        Icons.warning_amber_rounded,
        semantic?.warningContainer ?? scheme.tertiaryContainer,
        semantic?.onWarningContainer ?? scheme.onTertiaryContainer,
      ),
      HorusStatusKind.info => (
        Icons.info_outline,
        semantic?.infoContainer ?? scheme.secondaryContainer,
        semantic?.onInfoContainer ?? scheme.onSecondaryContainer,
      ),
    };

    return Semantics(
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
