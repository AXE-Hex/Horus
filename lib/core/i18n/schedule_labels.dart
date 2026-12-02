import 'package:flutter/material.dart';

import 'strings.g.dart';

String scheduleDayLabel(Object? day) => switch (day?.toString().toLowerCase()) {
  'monday' => t.schedule.monday,
  'tuesday' => t.schedule.tuesday,
  'wednesday' => t.schedule.wednesday,
  'thursday' => t.schedule.thursday,
  'friday' => t.schedule.friday,
  'saturday' => t.schedule.saturday,
  'sunday' => t.schedule.sunday,
  _ => t.academic.no_data,
};

String scheduleActivityLabel(Object? activity) =>
    switch (activity?.toString().toLowerCase()) {
      'lecture' => t.academic.lecture,
      'lab' => t.ui.schedule_builder.lab,
      'tutorial' => t.ui.schedule_builder.tutorial,
      'online' => t.schedule.status_online,
      _ => activity?.toString() ?? t.ui.registration.class_activity,
    };

/// Formats institutional wall-clock times without converting to the device zone.
String scheduleTimeRangeLabel(BuildContext context, String start, String end) {
  final labels = MaterialLocalizations.of(context);
  String format(String value) {
    final parts = value.split(':');
    return labels.formatTimeOfDay(
      TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }

  return '${format(start)} – ${format(end)}';
}
