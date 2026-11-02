part of 'exam_schedule_screen.dart';

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam});
  final ExamScheduleRecord exam;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = t.$meta.locale.languageCode;
    final date = DateFormat.yMMMd(locale).format(exam.examDate);
    final title = exam.courseName ?? exam.courseCode ?? exam.courseId;
    final details = Wrap(
      spacing: 20,
      runSpacing: 8,
      children: [
        _ExamMetadata(icon: LucideIcons.calendar, value: date),
        _ExamMetadata(
          icon: LucideIcons.clock,
          value: '${exam.startTime} – ${exam.endTime}',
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
                      Text(title, style: theme.textTheme.titleMedium),
                      Text(
                        exam.courseCode ?? exam.courseId,
                        style: theme.textTheme.bodySmall,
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
              Text(exam.notes!, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExamMetadata extends StatelessWidget {
  const _ExamMetadata({required this.icon, required this.value});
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
    style: Theme.of(context).textTheme.bodyMedium,
  );
}
