part of 'exam_schedule_screen.dart';

class _ExamCountdown extends HookWidget {
  const _ExamCountdown({required this.nextExam});

  final DateTime nextExam;

  @override
  Widget build(BuildContext context) {
    if (!nextExam.isAfter(DateTime.now())) return const SizedBox.shrink();

    final timeLeft = useState(nextExam.difference(DateTime.now()));
    useEffect(() {
      final timer = Timer.periodic(const Duration(minutes: 1), (_) {
        timeLeft.value = nextExam.difference(DateTime.now());
      });
      return timer.cancel;
    }, [nextExam]);

    final days = timeLeft.value.inDays;
    final hours = timeLeft.value.inHours % 24;
    final minutes = timeLeft.value.inMinutes % 60;
    final theme = Theme.of(context);

    return AppCard(
      variant: AppCardVariant.academic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.academic.next_exam_in, style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 12,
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
        Text(value, style: theme.textTheme.headlineSmall),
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
