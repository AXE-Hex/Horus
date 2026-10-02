import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// Loading state with an optional localized announcement for assistive tech.
class HorusLoadingState extends StatelessWidget {
  const HorusLoadingState({super.key, this.label, this.inline = false});

  final String? label;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final indicator = SizedBox.square(
      dimension: inline ? 20 : 32,
      child: const CircularProgressIndicator(strokeWidth: 2.5),
    );
    final text = label == null
        ? null
        : Text(label!, style: Theme.of(context).textTheme.bodyMedium);

    return Semantics(
      liveRegion: true,
      label: label,
      child: ExcludeSemantics(
        child: Center(
          child: inline
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    indicator,
                    if (text != null) ...[
                      const SizedBox(width: AppSpacing.md),
                      text,
                    ],
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    indicator,
                    if (text != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      text,
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
