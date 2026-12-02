part of 'exam_schedule_screen.dart';

class _ExamCountdown extends StatelessWidget {
  const _ExamCountdown({
    required this.nextExam,
    required this.now,
    required this.courseName,
  });
  final DateTime now;
  final String courseName;

  final DateTime nextExam;

  @override
  Widget build(BuildContext context) {
    final timeLeft = nextExam.difference(now);
    if (timeLeft.isNegative) return const SizedBox.shrink();

    final days = timeLeft.inDays;
    final hours = timeLeft.inHours % 24;
    final minutes = timeLeft.inMinutes % 60;
    final theme = Theme.of(context);

    return AppCard(
      variant: AppCardVariant.academic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.academic.next_exam_in, style: theme.textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            courseName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: scheduleTextStyle(
              theme.textTheme.titleSmall,
            )?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: AppSpacing.gridSpacing,
            children: [
              _TimeUnit(days.toString().padLeft(2, '0'), t.academic.days),
              _TimeUnit(hours.toString().padLeft(2, '0'), t.academic.hours),
              _TimeUnit(minutes.toString().padLeft(2, '0'), t.academic.mins),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeUnit extends StatelessWidget {
  const _TimeUnit(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
