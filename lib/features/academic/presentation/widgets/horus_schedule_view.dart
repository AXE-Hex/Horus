import 'dart:async';

import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:intl/intl.dart' hide TextDirection;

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
  bool _weekly = true;
  DateTime _selected = DateUtils.dateOnly(DateTime.now());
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
    final saturdayOffset = (_selected.weekday + 1) % 7;
    return List.generate(
      7,
      (index) => DateTime(
        _selected.year,
        _selected.month,
        _selected.day - saturdayOffset + index,
      ),
    );
  }

  List<StudentScheduleRecord> _onDay(DateTime date) =>
      widget.meetings
          .where((slot) => slot.day.index + 1 == date.weekday)
          .toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  void _move(int amount) => setState(() {
    _selected = DateTime(
      _selected.year,
      _selected.month,
      _selected.day + amount * (_weekly ? 7 : 1),
    );
  });

  @override
  Widget build(BuildContext context) {
    final locale = t.$meta.locale.languageCode;
    final days = _days;
    final labels = MaterialLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        HorusCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _weekly
                        ? '${DateFormat.MMMd(locale).format(days.first)} — ${DateFormat.yMMMd(locale).format(days.last)}'
                        : DateFormat.yMMMMEEEEd(locale).format(_selected),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: true,
                        label: Text(t.glass_ui.weekly),
                        icon: const Icon(Icons.view_week_outlined),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Text(t.glass_ui.daily),
                        icon: const Icon(Icons.view_agenda_outlined),
                      ),
                    ],
                    selected: {_weekly},
                    onSelectionChanged: (value) =>
                        setState(() => _weekly = value.single),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: _weekly
                        ? t.glass_ui.previous_week
                        : labels.previousPageTooltip,
                    onPressed: () => _move(-1),
                    icon: const BackButtonIcon(),
                  ),
                  TextButton(
                    onPressed: () => setState(
                      () => _selected = DateUtils.dateOnly(DateTime.now()),
                    ),
                    child: Text(t.glass_ui.today),
                  ),
                  IconButton(
                    tooltip: _weekly
                        ? t.glass_ui.next_week
                        : labels.nextPageTooltip,
                    onPressed: () => _move(1),
                    icon: Transform.flip(
                      flipX: true,
                      child: const BackButtonIcon(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final day in days)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(
                      '${DateFormat.E(locale).format(day)} ${DateFormat.d(locale).format(day)}',
                    ),
                    selected: DateUtils.isSameDay(day, _selected),
                    onSelected: (_) => setState(() {
                      _selected = day;
                      _weekly = false;
                    }),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (_weekly)
          LayoutBuilder(
            builder: (context, constraints) {
              final dayWidth = (constraints.maxWidth / 7).clamp(196.0, 260.0);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final day in days)
                      SizedBox(
                        width: dayWidth,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: AppSpacing.md,
                          ),
                          child: _dayColumn(context, day),
                        ),
                      ),
                  ],
                ),
              );
            },
          )
        else
          _dayColumn(context, _selected),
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

  Widget _dayColumn(BuildContext context, DateTime date) {
    final items = _onDay(date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Text(
            DateFormat.yMMMMEEEEd(t.$meta.locale.languageCode).format(date),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        if (items.isEmpty)
          HorusCard(
            child: Text(
              t.schedule.no_lectures,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          )
        else
          for (final slot in items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _ScheduleMeetingCard(
                slot: slot,
                date: date,
                onOpenCourse: widget.onOpenCourse,
              ),
            ),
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
