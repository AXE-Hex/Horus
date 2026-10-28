import 'dart:async';

import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/shared/widgets/app_card.dart';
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
  Timer? _clock;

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
      widget.meetings
          .where((slot) => slot.day.index + 1 == date.weekday)
          .toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  @override
  Widget build(BuildContext context) {
    final days = _days;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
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
        if (widget.meetings.any((slot) => slot.day == ScheduleDay.unknown)) ...[
          const SizedBox(height: AppSpacing.lg),
          for (final slot in widget.meetings.where(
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
    final theme = Theme.of(context);
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final name = isArabic
        ? slot.course?.nameAr ?? slot.course?.nameEn
        : slot.course?.nameEn;
    final lecture = slot.scheduleType == ScheduleType.lecture;
    final color = lecture
        ? theme.colorScheme.primary
        : theme.colorScheme.tertiary;
    final start = _minutes(slot.startTime), end = _minutes(slot.endTime);
    final now = DateTime.now();
    final minute = now.hour * 60 + now.minute;
    final active =
        date != null &&
        DateUtils.isSameDay(date, now) &&
        start != null &&
        end != null &&
        minute >= start &&
        minute < end;
    return HorusCard(
      onTap: onOpenCourse == null ? null : () => onOpenCourse!(slot.courseId),
      borderSide: BorderSide(
        color: active ? color : color.withValues(alpha: .24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Icon(
                lecture ? Icons.menu_book_outlined : Icons.science_outlined,
                size: 18,
                color: color,
              ),
              Text(
                _typeLabel(),
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
              if (active)
                Text(
                  t.academic.live,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.gold600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${_shortTime(slot.startTime)} – ${_shortTime(slot.endTime)}',
            textDirection: TextDirection.ltr,
            style: theme.textTheme.labelLarge?.copyWith(color: color),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(name ?? '—', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          if (slot.professorName != null || slot.course?.instructorName != null)
            Text(
              slot.professorName ?? slot.course!.instructorName!,
              style: theme.textTheme.bodySmall,
            ),
          if (slot.teachingAssistantName != null)
            Text(slot.teachingAssistantName!, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Icon(
                Icons.place_outlined,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              Text(
                [
                  slot.building,
                  slot.room,
                ].whereType<String>().where((v) => v.isNotEmpty).join(' · '),
                style: theme.textTheme.bodySmall,
              ),
              if (slot.sectionName != null)
                Text(slot.sectionName!, style: theme.textTheme.bodySmall),
              if (slot.subSectionName != null)
                Text(slot.subSectionName!, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  String _typeLabel() => switch (slot.scheduleType) {
    ScheduleType.lecture => t.schedule.type_lecture,
    ScheduleType.lab || ScheduleType.tutorial => t.schedule.type_section,
    ScheduleType.online => t.schedule.status_online,
    ScheduleType.unknown => t.schedule.time,
  };

  static String _shortTime(String value) =>
      value.length >= 5 ? value.substring(0, 5) : value;
  static int? _minutes(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(value);
    if (match == null) return null;
    final hour = int.parse(match[1]!), minute = int.parse(match[2]!);
    return hour < 24 && minute < 60 ? hour * 60 + minute : null;
  }
}
