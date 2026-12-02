part of 'exam_schedule_screen.dart';

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam, this.upcoming = false});
  final bool upcoming;
  final ExamScheduleRecord exam;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = exam.courseName ?? exam.courseCode ?? exam.courseId;
    final details = Wrap(
      spacing: 20,
      runSpacing: AppSpacing.itemSpacing,
      children: [
        _ExamMetadata(
          icon: LucideIcons.clock,
          value:
              '${scheduleTimeLabel(exam.startTime)} – ${scheduleTimeLabel(exam.endTime)}',
          timeRange: true,
        ),
        if (exam.room?.trim().isNotEmpty == true)
          _ExamMetadata(icon: LucideIcons.mapPin, value: exam.room!),
        if (exam.building?.trim().isNotEmpty == true)
          _ExamMetadata(icon: LucideIcons.building, value: exam.building!),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        key: ValueKey('exam-${exam.id}'),
        variant: AppCardVariant.academic,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    LucideIcons.bookOpen,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: scheduleTextStyle(
                          theme.textTheme.titleMedium,
                        )?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if ((exam.courseCode ?? exam.courseId) != title)
                        Text(
                          exam.courseCode ?? exam.courseId,
                          style: scheduleTextStyle(theme.textTheme.bodySmall),
                        ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Text(
                            switch (exam.examType) {
                              ExamType.midterm =>
                                t.course_workspace.exam_midterm,
                              ExamType.finalExam =>
                                t.course_workspace.exam_final,
                              ExamType.quiz => t.course_workspace.exam_quiz,
                              ExamType.makeup => t.course_workspace.exam_makeup,
                              ExamType.unknown =>
                                t.course_workspace.exam_unknown,
                            },
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (upcoming)
                            Text(
                              t.schedule.upcoming_exam,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          if (DateUtils.isSameDay(
                            exam.examDate,
                            DateTime.now(),
                          ))
                            Text(
                              t.glass_ui.today,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            details,
            if (exam.notes?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 12),
              Text(
                exam.notes!,
                style: scheduleTextStyle(theme.textTheme.bodyMedium),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExamMetadata extends StatelessWidget {
  const _ExamMetadata({
    required this.icon,
    required this.value,
    this.timeRange = false,
  });
  final bool timeRange;
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: Icon(
              icon,
              size: 16,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        TextSpan(text: value),
      ],
    ),
    textDirection: timeRange ? TextDirection.ltr : null,
    style: scheduleTextStyle(Theme.of(context).textTheme.bodyMedium)?.copyWith(
      color: timeRange ? Theme.of(context).colorScheme.primary : null,
      fontWeight: timeRange ? FontWeight.w700 : null,
    ),
  );
}
