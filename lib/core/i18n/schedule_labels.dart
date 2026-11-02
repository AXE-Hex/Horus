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
