import 'dart:async';
import 'schedule_presentation.dart';

import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:intl/intl.dart' hide TextDirection;

part 'horus_weekly_timetable.dart';

class HorusScheduleView extends StatefulWidget {
  const HorusScheduleView({
    super.key,
    required this.meetings,
    this.onOpenCourse,
  });

  final List<StudentScheduleRecord> meetings;
  final ValueChanged<String>? onOpenCourse;

  @override
  State<HorusScheduleView> createState() => _HorusScheduleViewState();
}

class _HorusScheduleViewState extends State<HorusScheduleView> {
  bool _weekCards = false;
  bool _showSupervision = false;
  Timer? _clock;

  bool get _hasSupervision =>
      widget.meetings.any((meeting) => meeting.isSupervision);

  List<StudentScheduleRecord> get _visibleMeetings => widget.meetings
      .where((meeting) => meeting.isSupervision == _showSupervision)
      .toList(growable: false);

  @override
  void didUpdateWidget(covariant HorusScheduleView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new authorized schedule must default to physical teaching again.
    if (!identical(oldWidget.meetings, widget.meetings) || !_hasSupervision) {
      _showSupervision = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  List<DateTime> get _days {
    final selected = DateUtils.dateOnly(DateTime.now());
    final saturdayOffset = (selected.weekday + 1) % 7;
    return List.generate(
      7,
      (index) => DateTime(
        selected.year,
        selected.month,
        selected.day - saturdayOffset + index,
      ),
    );
  }

  List<StudentScheduleRecord> _onDay(DateTime date) =>
      _visibleMeetings
          .where((slot) => slot.day.index + 1 == date.weekday)
          .toList()
        ..sort((a, b) {
          final first = _ScheduleMeetingCard._minutes(a.startTime);
          final second = _ScheduleMeetingCard._minutes(b.startTime);
          return first != null && second != null
              ? first.compareTo(second)
              : a.startTime.compareTo(b.startTime);
        });

  @override
  Widget build(BuildContext context) {
    final days = _days;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        if (_hasSupervision) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  key: const ValueKey('schedule-personal-teaching'),
                  selected: !_showSupervision,
                  label: Text(t.schedule.title),
                  onSelected: (_) =>
                      setState(() => _showSupervision = false),
                ),
                ChoiceChip(
                  key: const ValueKey('schedule-personal-supervision'),
                  selected: _showSupervision,
                  label: Text(
                    '${t.schedule.supervision} (${widget.meetings.where((meeting) => meeting.isSupervision).length})',
                  ),
                  onSelected: (_) =>
                      setState(() => _showSupervision = true),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _WeeklyPresentationSwitcher(
          cards: _weekCards,
          onChanged: (cards) => setState(() => _weekCards = cards),
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = MediaQuery.textScalerOf(context).scale(14) > 21
                ? 1
                : constraints.maxWidth >= 1000
                ? 3
                : constraints.maxWidth >= 640
                ? 2
                : 1;
            if (!_weekCards) {
              return Column(
                children: [
                  for (final day in days)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _WeeklyDayCard(
                        key: ValueKey('schedule-day-${day.weekday}'),
                        day: day,
                        meetings: _onDay(day),
                        cards: false,
                        onOpenCourse: widget.onOpenCourse,
                      ),
                    ),
                ],
              );
            }
            return Column(
              children: [
                for (var start = 0; start < days.length; start += columns)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var column = 0; column < columns; column++) ...[
                            if (column > 0) const SizedBox(width: 12),
                            Expanded(
                              child: start + column < days.length
                                  ? _WeeklyDayCard(
                                      key: ValueKey(
                                        'schedule-day-${days[start + column].weekday}',
                                      ),
                                      day: days[start + column],
                                      meetings: _onDay(days[start + column]),
                                      cards: true,
                                      onOpenCourse: widget.onOpenCourse,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (_visibleMeetings.any((slot) => slot.day == ScheduleDay.unknown)) ...[
          const SizedBox(height: AppSpacing.fieldSpacing),
          for (final slot in _visibleMeetings.where(
            (slot) => slot.day == ScheduleDay.unknown,
          ))
            _ScheduleMeetingCard(
              slot: slot,
              date: null,
              onOpenCourse: widget.onOpenCourse,
            ),
        ],
      ],
    );
  }
}

class _ScheduleMeetingCard extends StatelessWidget {
  const _ScheduleMeetingCard({
    required this.slot,
    required this.date,
    this.onOpenCourse,
  });
  final StudentScheduleRecord slot;
  final DateTime? date;
  final ValueChanged<String>? onOpenCourse;

  @override
  Widget build(BuildContext context) {
    return _WeeklyMeetingCard(
      slot: slot,
      date: date,
      cards: true,
      onOpenCourse: onOpenCourse,
    );
  }

  static String _shortTime(String value) => scheduleTimeLabel(value);
  static int? _minutes(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(value);
    if (match == null) return null;
    final hour = int.parse(match[1]!), minute = int.parse(match[2]!);
    return hour < 24 && minute < 60 ? hour * 60 + minute : null;
  }
}
