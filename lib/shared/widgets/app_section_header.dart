import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  final String? seeAllText;

  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
    this.seeAllText,
  }) : assert(onSeeAll == null || seeAllText != null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.colorScheme.primary;

    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Container(
            width: AppSpacing.xs,
            height: 16,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
          ),
          if (onSeeAll != null)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.6),
              child: TextButton(
                onPressed: onSeeAll,
                child: Text(
                  seeAllText!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: accentColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

typedef HorusSectionHeader = SectionHeader;
