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

    return Row(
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
        Flexible(child: Text(title, style: theme.textTheme.titleMedium)),
        const Spacer(),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: Text(
              seeAllText!,
              style: theme.textTheme.labelLarge?.copyWith(color: accentColor),
            ),
          ),
      ],
    );
  }
}

typedef HorusSectionHeader = SectionHeader;
