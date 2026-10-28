part of 'exam_schedule_screen.dart';

class _ExamCountdown extends HookWidget {
  const _ExamCountdown({required this.nextExam});

  final DateTime nextExam;

  @override
  Widget build(BuildContext context) {
    final now = useState(DateTime.now());
    useEffect(() {
      final timer = Timer.periodic(const Duration(minutes: 1), (_) {
        now.value = DateTime.now();
      });
      return timer.cancel;
    }, [nextExam]);
    final timeLeft = nextExam.difference(now.value);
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
