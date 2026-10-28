part of 'exam_schedule_screen.dart';

class _DateScroller extends StatelessWidget {
  final List<DateTime> dates;
  final DateTime? selectedDate;
  final Function(DateTime?) onDateSelected;

  const _DateScroller({
    required this.dates,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          _buildDateItem(context, null, t.academic.all, selectedDate == null),
          ...dates.map((date) {
            final isSelected =
                selectedDate != null &&
                date.year == selectedDate!.year &&
                date.month == selectedDate!.month &&
                date.day == selectedDate!.day;
            final dayName = DateFormat(
              'EEE',
              t.$meta.locale.languageCode,
            ).format(date);
            final dayNum = DateFormat.MMMd(
              t.$meta.locale.languageCode,
            ).format(date);
            return _buildDateItem(
              context,
              date,
              '$dayName $dayNum',
              isSelected,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDateItem(
    BuildContext context,
    DateTime? date,
    String label,
    bool isSelected,
  ) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        key: ValueKey(
          date == null
              ? 'exam-date-all'
              : 'exam-date-${date.toIso8601String()}',
        ),
        label: Text(label),
        showCheckmark: false,
        selected: isSelected,
        selectedColor: AppColors.gold500,
        labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: isSelected
              ? AppColors.navy900
              : Theme.of(context).colorScheme.onSurface,
        ),
        onSelected: (_) => onDateSelected(date),
      ),
    );
  }
}
