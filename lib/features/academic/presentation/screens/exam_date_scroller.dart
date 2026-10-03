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
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildDateItem(null, t.academic.all, selectedDate == null),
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
            final dayNum = date.day.toString();
            return _buildDateItem(date, '$dayName $dayNum', isSelected);
          }),
        ],
      ),
    );
  }

  Widget _buildDateItem(DateTime? date, String label, bool isSelected) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onDateSelected(date),
      ),
    );
  }
}
