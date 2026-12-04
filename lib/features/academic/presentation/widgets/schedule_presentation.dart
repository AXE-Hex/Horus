import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/app_text_styles.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';

String timetableSessionTypeLabel(ScheduleType type) => switch (type) {
  ScheduleType.lecture => t.schedule.type_lecture,
  ScheduleType.lab => t.ui.schedule_builder.lab,
  ScheduleType.tutorial => t.schedule.type_section,
  ScheduleType.online => t.schedule.status_online,
  ScheduleType.unknown => t.schedule.time,
};

class ScheduleSupervisionBadge extends StatelessWidget {
  const ScheduleSupervisionBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = HorusSemanticColors.of(context);
    final label = t.schedule.supervision;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: colors.infoContainer,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: colors.info),
        ),
        child: Wrap(
          spacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(
              Icons.visibility_outlined,
              size: 16,
              color: colors.onInfoContainer,
            ),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: colors.onInfoContainer),
            ),
          ],
        ),
      ),
    );
  }
}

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
