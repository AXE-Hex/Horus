import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/schedule_labels.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/academic.dart'
    show ScheduleSupervisionBadge;

/// Chronological, day-grouped preview. It represents a proposed timetable,
/// never a confirmed enrollment or a payment receipt.
class RegistrationWeeklyPreview extends StatelessWidget {
  const RegistrationWeeklyPreview({
    super.key,
    required this.rows,
    required this.isArabic,
  });
  final List<Map<String, dynamic>> rows;
  final bool isArabic;

  static const days = [
    'sunday',
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
  ];

  static Map<String, List<Map<String, dynamic>>> groupByDay(
    List<Map<String, dynamic>> rows,
  ) {
    final result = <String, List<Map<String, dynamic>>>{};
    final sorted = [...rows]
      ..sort(
        (a, b) => (a['start_time']?.toString() ?? '').compareTo(
          b['start_time']?.toString() ?? '',
        ),
      );
    for (final day in days) {
      final slots = sorted
          .where((row) => row['day']?.toString().toLowerCase() == day)
          .toList();
      if (slots.isNotEmpty) result[day] = slots;
    }
    final other = sorted
        .where((row) => !days.contains(row['day']?.toString().toLowerCase()))
        .toList();
    if (other.isNotEmpty) result['unknown'] = other;
    return result;
  }

  String _timeRange(BuildContext context, Map<String, dynamic> row) {
    final start = row['start_time']?.toString() ?? '';
    final end = row['end_time']?.toString() ?? '';
    try {
      return scheduleTimeRangeLabel(context, start, end);
    } on FormatException {
      return '—';
    } on RangeError {
      return '—';
    }
  }

  Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};

  Widget _slot(BuildContext context, Map<String, dynamic> row) {
    final colors = Theme.of(context).colorScheme;
    final course = _map(row['course']);
    final professor = _map(row['assigned_professor']);
    final assistant = _map(row['teaching_assistant']);
    final owner = _map(course['professor']);
    final kind = row['schedule_type']?.toString();
    final courseName =
        (isArabic ? course['name_ar'] ?? course['name_en'] : course['name_en'])
            ?.toString() ??
        '';
    final actualProfessor = professor['full_name'] ?? owner['full_name'];
    final actualAssistant = assistant['full_name'];
    final room = [
      row['building'],
      row['room'],
    ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
    final details = <String>[
      if (actualAssistant is String &&
          actualAssistant.isNotEmpty &&
          kind != 'lecture')
        t.ui.formats.teaching_assistant_name(value: actualAssistant)
      else if (actualProfessor is String && actualProfessor.isNotEmpty)
        t.ui.formats.professor_name(value: actualProfessor),
      if (room.isNotEmpty) room,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: BorderDirectional(
            start: BorderSide(
              color: kind == 'lecture' ? colors.primary : colors.tertiary,
              width: 4,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.schedule_outlined,
                    size: 16,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _timeRange(context, row),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(courseName, style: Theme.of(context).textTheme.titleSmall),
              Text(
                [
                  if (course['code'] case final String code
                      when code.isNotEmpty)
                    code,
                  scheduleActivityLabel(kind),
                ].join(' · '),
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              if (row['is_supervision'] == true)
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.itemSpacing),
                  child: ScheduleSupervisionBadge(),
                ),
              for (final detail in details)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(detail),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grouped = groupByDay(rows);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1100
            ? 3
            : constraints.maxWidth >= 640
            ? 2
            : 1;
        final width =
            (constraints.maxWidth - (columns - 1) * AppSpacing.gridSpacing) /
            columns;
        return Wrap(
          spacing: AppSpacing.gridSpacing,
          runSpacing: AppSpacing.gridSpacing,
          children: [
            for (final day in grouped.entries)
              SizedBox(
                width: width,
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                scheduleDayLabel(day.key),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              '${day.value.length}',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final row in day.value) _slot(context, row),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
