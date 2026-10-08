part of 'exam_schedule_screen.dart';

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam});

  final Map<String, dynamic> exam;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateTime = exam['dateTime'] as DateTime;
    final locale = t.$meta.locale.languageCode;
    final date = DateFormat(t.academic.d_mmmm, locale).format(dateTime);
    final time = DateFormat('hh:mm a', locale).format(dateTime);
    final room = exam['room'] as String?;

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: AppCard(
        variant: AppCardVariant.academic,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(LucideIcons.bookOpen, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam['subject'] as String,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        exam['id'] as String,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                _ExamMetadata(icon: LucideIcons.calendar, value: date),
                _ExamMetadata(icon: LucideIcons.clock, value: time),
                if (room != null && room.trim().isNotEmpty)
                  _ExamMetadata(icon: LucideIcons.mapPin, value: room),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(LucideIcons.calendarPlus),
                  label: Text(t.academic.add_to_calendar),
                ),
                IconButton(
                  tooltip: t.shared.coming_soon,
                  onPressed: null,
                  icon: const Icon(LucideIcons.mapPin),
                ),
              ],
            ),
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: value,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
