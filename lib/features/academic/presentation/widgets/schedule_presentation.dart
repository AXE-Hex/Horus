import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/app_text_styles.dart';

// Academic names may contain Arabic in an English interface.
TextStyle? scheduleTextStyle(TextStyle? base) =>
    base?.copyWith(fontFamilyFallback: [AppTextStyles.bodyMedium.fontFamily!]);

class ScheduleMetadata extends StatelessWidget {
  const ScheduleMetadata({super.key, required this.icon, required this.value});
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs, top: 2),
          child: Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      Flexible(
        child: Text(
          value,
          style: scheduleTextStyle(Theme.of(context).textTheme.bodySmall),
        ),
      ),
    ],
  );
}

// Preserve non-zero seconds and malformed source values rather than inventing a time.
String scheduleTimeLabel(String raw) {
  final match = RegExp(r'^(\d{1,2}):(\d{2})(?::00(?:\.0+)?)?$').firstMatch(raw);
  if (match == null) return raw;
  return '${match[1]!.padLeft(2, '0')}:${match[2]}';
}
