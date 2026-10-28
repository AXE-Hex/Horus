part of 'course_workspace_screen.dart';

/// Staff attendance is intentionally course-scoped; the database additionally
/// checks the active teaching assignment on every operation.
class _StaffCourseAttendance extends ConsumerStatefulWidget {
  const _StaffCourseAttendance({required this.courseId});

  final String courseId;

  @override
  ConsumerState<_StaffCourseAttendance> createState() =>
      _StaffCourseAttendanceState();
}

class _StaffCourseAttendanceState extends ConsumerState<_StaffCourseAttendance> {
  DateTime _date = DateTime.now();
  String? _savingStudentId;

  String get _day => DateFormat('yyyy-MM-dd').format(_date);

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  Future<void> _save(
    StaffAttendanceQuery query,
    StaffAttendanceStudent student,
    String status,
  ) async {
    if (_savingStudentId != null) return;
    setState(() => _savingStudentId = student.studentId);
    try {
      await ref.read(staffAttendanceRepositoryProvider).save(
        query: query,
        studentId: student.studentId,
        status: status,
      );
      ref.invalidate(staffCourseAttendanceProvider(query));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.academic.error)),
        );
      }
    } finally {
      if (mounted) setState(() => _savingStudentId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    if (!auth.hasPermission(RolePermission.manageAttendance)) {
      return HorusEmptyState(
        icon: Icons.lock_outline,
        title: t.course_workspace.attendance,
        subtitle: t.course_workspace.not_available,
      );
    }
    final query = (courseId: widget.courseId, date: _day);
    final roster = ref.watch(staffCourseAttendanceProvider(query));
    final dateLabel = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(_date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _chooseDate,
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(dateLabel),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: roster.when(
            loading: () => const HorusLoadingState(),
            error: (_, _) => HorusErrorState(
              message: t.academic.error,
              onRetry: () =>
                  ref.invalidate(staffCourseAttendanceProvider(query)),
            ),
            data: (students) => students.isEmpty
                ? HorusEmptyState(
                    icon: Icons.people_outline,
                    title: t.academic.no_data,
                  )
                : ListView.separated(
                    itemCount: students.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final student = students[index];
                      return HorusCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                student.name,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            if (_savingStudentId == student.studentId)
                              const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            else
                              DropdownButton<String>(
                                value: const {
                                  'present',
                                  'absent',
                                  'late',
                                  'excused',
                                }.contains(student.status)
                                    ? student.status
                                    : null,
                                hint: Text(t.academic.no_data),
                                items: [
                                  DropdownMenuItem(
                                    value: 'present',
                                    child: Text(t.attendance.present),
                                  ),
                                  DropdownMenuItem(
                                    value: 'absent',
                                    child: Text(t.attendance.absent),
                                  ),
                                  DropdownMenuItem(
                                    value: 'late',
                                    child: Text(t.attendance.late),
                                  ),
                                  DropdownMenuItem(
                                    value: 'excused',
                                    child: Text(t.attendance.excused),
                                  ),
                                ],
                                onChanged: (status) {
                                  if (status != null) {
                                    _save(query, student, status);
                                  }
                                },
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
