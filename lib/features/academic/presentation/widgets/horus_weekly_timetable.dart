part of 'horus_schedule_view.dart';

class _WeeklyPresentationSwitcher extends StatelessWidget {
  const _WeeklyPresentationSwitcher({
    required this.cards,
    required this.onChanged,
  });
  final bool cards;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: .4),
          ),
        ),
        child: Wrap(
          spacing: 3,
          runSpacing: 3,
          children: [
            for (final mode in [false, true])
              ChoiceChip(
                key: ValueKey('schedule-week-cards-$mode'),
                selected: cards == mode,
                showCheckmark: false,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                label: Text(mode ? t.schedule.day_cards : t.schedule.full_week),
                selectedColor: AppColors.gold500,
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: cards == mode
                      ? AppColors.navy950
                      : theme.colorScheme.onSurface,
                ),
                onSelected: (_) => onChanged(mode),
              ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyDayCard extends StatelessWidget {
  const _WeeklyDayCard({
    super.key,
    required this.day,
    required this.meetings,
    required this.cards,
    this.onOpenCourse,
  });
  final DateTime day;
  final List<StudentScheduleRecord> meetings;
  final bool cards;
  final ValueChanged<String>? onOpenCourse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateUtils.isSameDay(day, DateTime.now());
    final dark = theme.brightness == Brightness.dark;
    final surface = dark ? AppColors.navy950 : theme.colorScheme.surface;
    final border = today ? AppColors.gold500 : theme.colorScheme.outlineVariant;
    final dayHeader = _WeeklyDayHeader(day: day, today: today);
    final agenda = meetings.isEmpty
        ? _WeeklyEmptyDay(cards: cards)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final meeting in meetings)
                _WeeklyMeetingCard(
                  slot: meeting,
                  date: day,
                  cards: cards,
                  onOpenCourse: onOpenCourse,
                ),
            ],
          );
    return Container(
      decoration: BoxDecoration(
        color: today
            ? Color.alphaBlend(
                AppColors.gold500.withValues(alpha: dark ? .09 : .08),
                surface,
              )
            : surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: today ? 1.5 : 1),
        boxShadow: today
            ? [
                BoxShadow(
                  color: AppColors.gold500.withValues(alpha: .12),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 3,
                color: !cards || today
                    ? AppColors.gold500
                    : AppColors.transparent,
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
              child: cards
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        dayHeader,
                        const SizedBox(height: 10),
                        if (meetings.isEmpty)
                          Expanded(child: Center(child: agenda))
                        else
                          agenda,
                      ],
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final sideBySide =
                            constraints.maxWidth >= 560 &&
                            MediaQuery.textScalerOf(context).scale(14) <= 21;
                        if (sideBySide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 112, child: dayHeader),
                              const SizedBox(width: 12),
                              Expanded(child: agenda),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            dayHeader,
                            const SizedBox(height: 10),
                            agenda,
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyDayHeader extends StatelessWidget {
  const _WeeklyDayHeader({required this.day, required this.today});
  final DateTime day;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = t.$meta.locale.languageCode;
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(
          Icons.calendar_today_outlined,
          size: 18,
          color: theme.brightness == Brightness.dark
              ? AppColors.gold500
              : AppColors.gold900,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormat.EEEE(locale).format(day),
              style: theme.textTheme.titleSmall,
            ),
            Text(
              DateFormat.MMMd(locale).format(day),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        if (today)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.gold500,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              t.glass_ui.today,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.navy950,
              ),
            ),
          ),
      ],
    );
  }
}

class _WeeklyEmptyDay extends StatelessWidget {
  const _WeeklyEmptyDay({required this.cards});
  final bool cards;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: cards ? 22 : 10),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          Icon(
            Icons.event_available_outlined,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          Text(
            t.schedule.empty_day,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _WeeklyMeetingCard extends StatelessWidget {
  const _WeeklyMeetingCard({
    required this.slot,
    required this.date,
    required this.cards,
    this.onOpenCourse,
  });
  final StudentScheduleRecord slot;
  final DateTime date;
  final bool cards;
  final ValueChanged<String>? onOpenCourse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final name = isArabic
        ? slot.course?.nameAr ?? slot.course?.nameEn
        : slot.course?.nameEn;
    final lecture = slot.scheduleType == ScheduleType.lecture;
    final label = switch (slot.scheduleType) {
      ScheduleType.lecture => t.schedule.type_lecture,
      ScheduleType.lab || ScheduleType.tutorial => t.schedule.type_section,
      ScheduleType.online => t.schedule.status_online,
      ScheduleType.unknown => t.schedule.time,
    };
    final now = DateTime.now();
    final start = _ScheduleMeetingCard._minutes(slot.startTime);
    final end = _ScheduleMeetingCard._minutes(slot.endTime);
    final minute = now.hour * 60 + now.minute;
    final active =
        DateUtils.isSameDay(date, now) &&
        start != null &&
        end != null &&
        minute >= start &&
        minute < end;
    final gold = theme.brightness == Brightness.dark
        ? AppColors.gold500
        : AppColors.gold900;
    final details = [
      if (slot.professorName ?? slot.course?.instructorName
          case final String instructor)
        (Icons.person_outline, instructor),
      if (slot.teachingAssistantName case final String assistant)
        (Icons.person_outline, assistant),
      if ([
            slot.building,
            slot.room,
          ].whereType<String>().where((v) => v.isNotEmpty).join(' · ')
          case final String place when place.isNotEmpty)
        (Icons.place_outlined, place),
      if (slot.sectionName case final String section when section.isNotEmpty)
        (Icons.groups_outlined, section),
      if (slot.subSectionName case final String subsection
          when subsection.isNotEmpty)
        (Icons.groups_outlined, subsection),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: theme.brightness == Brightness.dark
            ? AppColors.navy800.withValues(alpha: .55)
            : AppColors.lightBackground,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onOpenCourse == null
              ? null
              : () => onOpenCourse!(slot.courseId),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: cards ? 10 : 8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: active
                    ? AppColors.gold500
                    : theme.colorScheme.outlineVariant.withValues(alpha: .3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: .13),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Wrap(
                        spacing: 5,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Icon(
                            lecture
                                ? Icons.menu_book_outlined
                                : Icons.science_outlined,
                            size: 15,
                            color: gold,
                          ),
                          Text(
                            label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(name ?? '—', style: theme.textTheme.titleSmall),
                    if (active)
                      Text(
                        t.academic.live,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: gold,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${_ScheduleMeetingCard._shortTime(slot.startTime)} – ${_ScheduleMeetingCard._shortTime(slot.endTime)}',
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      for (final detail in details)
                        Wrap(
                          spacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Icon(detail.$1, size: 14, color: gold),
                            Text(detail.$2, style: theme.textTheme.bodySmall),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
