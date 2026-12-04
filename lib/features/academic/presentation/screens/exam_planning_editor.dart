part of 'exam_planning_screen.dart';

typedef _ExamEditorValues = ({
  DateTime date,
  String start,
  String end,
  String roomId,
});

class _ExamPlanningEditor extends StatefulWidget {
  const _ExamPlanningEditor({
    required this.term,
    required this.type,
    required this.rooms,
    this.draft,
  });

  final ExamPlanningTerm term;
  final PlannedExamType type;
  final List<ExamPlanningRoom> rooms;
  final ExamPlanningDraft? draft;

  @override
  State<_ExamPlanningEditor> createState() => _ExamPlanningEditorState();
}

class _ExamPlanningEditorState extends State<_ExamPlanningEditor> {
  DateTime? _date;
  TimeOfDay? _start, _end;
  String? _roomId;

  TimeOfDay _parseTime(String value) {
    final parts = value.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  String _formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}:00';

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    if (draft == null) return;
    _date = draft.date;
    _start = _parseTime(draft.start);
    _end = _parseTime(draft.end);
    if (widget.rooms.any((room) => room.id == draft.roomId)) {
      _roomId = draft.roomId;
    }
  }

  Future<void> _pickDate() async {
    final first = DateUtils.dateOnly(widget.term.start);
    final last = DateUtils.dateOnly(widget.term.end);
    final candidate = _date ?? DateUtils.dateOnly(DateTime.now());
    final initial = candidate.isBefore(first)
        ? first
        : candidate.isAfter(last)
            ? last
            : candidate;
    final value = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (mounted && value != null) setState(() => _date = value);
  }

  Future<void> _pickTime(bool start) async {
    final value = await showTimePicker(
      context: context,
      initialTime: (start ? _start : _end) ??
          const TimeOfDay(hour: 9, minute: 30),
    );
    if (!mounted || value == null) return;
    setState(() {
      if (start) {
        _start = value;
      } else {
        _end = value;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final valid = _date != null &&
        !_date!.isBefore(DateUtils.dateOnly(widget.term.start)) &&
        !_date!.isAfter(DateUtils.dateOnly(widget.term.end)) &&
        _start != null &&
        _end != null &&
        _minutes(_start!) < _minutes(_end!) &&
        _roomId != null;
    return AlertDialog(
      title: Text(_typeLabel(widget.type)),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(
              _date == null
                  ? t.exam_schedule.date
                  : MaterialLocalizations.of(context).formatMediumDate(_date!),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => _pickTime(true),
            child: Text('${t.messaging.presence.start}: ${_start?.format(context) ?? "—"}'),
          ),
          OutlinedButton(
            onPressed: () => _pickTime(false),
            child: Text('${t.messaging.presence.end}: ${_end?.format(context) ?? "—"}'),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _roomId,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.academic.room),
            items: [
              for (final room in widget.rooms)
                DropdownMenuItem(
                  value: room.id,
                  child: Text(
                    '${room.building} · ${room.name} (${room.capacity})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _roomId = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.shared.cancel),
        ),
        FilledButton(
          onPressed: !valid
              ? null
              : () => Navigator.pop(
                  context,
                  (
                    date: _date!,
                    start: _formatTime(_start!),
                    end: _formatTime(_end!),
                    roomId: _roomId!,
                  ),
                ),
          child: Text(t.shared.save),
        ),
      ],
    );
  }
}

class _ExamReturnComment extends StatefulWidget {
  const _ExamReturnComment();

  @override
  State<_ExamReturnComment> createState() => _ExamReturnCommentState();
}

class _ExamReturnCommentState extends State<_ExamReturnComment> {
  String _comment = '';

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(t.course_workspace.s2_grades.returned),
    scrollable: true,
    content: TextField(
      decoration: InputDecoration(labelText: t.messaging.report_reason),
      maxLength: 2000,
      maxLines: 4,
      onChanged: (value) => setState(() => _comment = value.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(t.shared.cancel),
      ),
      FilledButton(
        onPressed: _comment.isEmpty || _comment.length > 2000
            ? null
            : () => Navigator.pop(context, _comment),
        child: Text(t.shared.confirm),
      ),
    ],
  );
}
