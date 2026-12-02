part of 'course_workspace_screen.dart';

class _StaffCourseAttendance extends ConsumerStatefulWidget {
  const _StaffCourseAttendance({super.key, required this.courseId});

  final String courseId;

  @override
  ConsumerState<_StaffCourseAttendance> createState() =>
      _StaffCourseAttendanceState();
}

class _StaffCourseAttendanceState
    extends ConsumerState<_StaffCourseAttendance> {
  DateTime _date = DateTime.now();
  String? _savingStudentId;
  String? _selectedSessionId;
  bool _bySession = false;

  String get _day => _date.toIso8601String().split('T').first;

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (selected == null || !mounted || _date == selected) return;
    setState(() {
      _date = selected;
      _selectedSessionId = null;
    });
  }

  Future<void> _save(
    StaffAttendanceQuery query,
    StaffAttendanceStudent student,
    String status, {
    StaffAttendanceSessionQuery? session,
  }) async {
    if (_savingStudentId != null || !ref.read(authControllerProvider).isReady) {
      return;
    }
    final scope = ref.read(authenticatedUiScopeProvider);
    bool ownsAccount() =>
        mounted &&
        ref.read(authControllerProvider).isReady &&
        ref.read(authenticatedUiScopeProvider) == scope;
    bool ownsView() =>
        ownsAccount() &&
        widget.courseId == query.courseId &&
        _day == query.date &&
        _bySession == (session != null) &&
        (session == null || _selectedSessionId == session.scheduleId);
    void refreshRoster() {
      if (session == null) {
        ref.invalidate(staffCourseAttendanceProvider(query));
      } else {
        ref.invalidate(staffAttendanceSessionRosterProvider(session));
      }
    }

    setState(() => _savingStudentId = student.studentId);
    try {
      final repository = ref.read(staffAttendanceRepositoryProvider);
      if (session == null) {
        await repository.save(
          query: query,
          studentId: student.studentId,
          status: status,
          expectedStatus: student.status,
        );
      } else {
        await repository.saveSession(
          query: session,
          student: student,
          status: status,
        );
      }
      if (ownsAccount()) refreshRoster();
    } catch (error) {
      final conflict =
          error is AppException && error.kind == AppErrorKind.conflict;
      if (conflict && ownsAccount()) refreshRoster();
      if (mounted && ownsView()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(conflict ? error.message : t.academic.error)),
        );
      }
    } finally {
      if (mounted) setState(() => _savingStudentId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = ref.watch(authenticatedUiScopeProvider);
    final auth = ref.watch(authControllerProvider);
    if (!auth.hasPermission(RolePermission.manageAttendance)) {
      return HorusEmptyState(
        icon: Icons.lock_outline,
        title: t.course_workspace.attendance,
        subtitle: t.course_workspace.not_available,
      );
    }
    final query = (courseId: widget.courseId, date: _day);
    final dateLabel = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(_date);
    final labels = context.t.course_workspace;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _chooseDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(dateLabel),
            ),
            ChoiceChip(
              label: Text(labels.course_day),
              selected: !_bySession,
              onSelected: (_) => setState(() => _bySession = false),
            ),
            ChoiceChip(
              label: Text(labels.scheduled_session),
              selected: _bySession,
              onSelected: (_) => setState(() => _bySession = true),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: _bySession
              ? _buildScheduledRoster(context, query, scope)
              : _buildRoster(context, query, scope),
        ),
      ],
    );
  }

  Widget _buildScheduledRoster(
    BuildContext context,
    StaffAttendanceQuery query,
    AuthenticatedUiScope scope,
  ) {
    final labels = context.t.course_workspace;
    return ref
        .watch(staffAttendanceSessionsProvider(query))
        .when(
          loading: () => const HorusLoadingState(),
          error: (_, _) => HorusErrorState(
            message: t.academic.error,
            onRetry: () =>
                ref.invalidate(staffAttendanceSessionsProvider(query)),
          ),
          data: (sessions) {
            if (sessions.isEmpty) {
              return HorusEmptyState(
                icon: Icons.event_busy_outlined,
                title: labels.no_sessions,
              );
            }
            final selected = sessions
                .where((slot) => slot.id == _selectedSessionId)
                .firstOrNull;
            final details = selected == null
                ? null
                : ref
                      .watch(
                        staffAttendanceSessionDetailsProvider((
                          courseId: query.courseId,
                          scheduleId: selected.id,
                        )),
                      )
                      .asData
                      ?.value;
            final locationLabel = [details?.room, details?.building]
                .whereType<String>()
                .where((label) => label.isNotEmpty)
                .join(' · ');
            final professorId = details?.professorId;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('attendance-session-picker'),
                  icon: const Icon(Icons.event_note_outlined),
                  label: Text(
                    selected == null
                        ? labels.choose_session
                        : _sessionLabel(context, selected),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => _chooseSession(sessions, query.date),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  labels.session_time_zone,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (locationLabel.isNotEmpty)
                  Text(
                    locationLabel,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                if (selected != null &&
                    professorId != null &&
                    ref
                        .watch(authControllerProvider)
                        .hasPermission(RolePermission.accessMessaging))
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CollegeDirectMessageButton(
                      key: ValueKey((query, selected.id, professorId)),
                      peerId: professorId,
                      label: labels.message_session_professor,
                    ),
                  ),
                if (selected?.canMark == false)
                  Text(
                    labels.session_not_started,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const SizedBox(height: AppSpacing.sm),
                if (selected != null)
                  Expanded(
                    child: _buildRoster(
                      context,
                      query,
                      scope,
                      session: (scheduleId: selected.id, date: query.date),
                      canMark: selected.canMark,
                    ),
                  ),
              ],
            );
          },
        );
  }

  Future<void> _chooseSession(
    List<StaffAttendanceSession> sessions,
    String date,
  ) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.t.course_workspace.choose_session),
        children: [
          for (final session in sessions)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, session.id),
              child: Text(_sessionLabel(context, session)),
            ),
        ],
      ),
    );
    if (selected != null && mounted && _bySession && _day == date) {
      setState(() => _selectedSessionId = selected);
    }
  }

  String _sessionLabel(BuildContext context, StaffAttendanceSession slot) => [
    scheduleActivityLabel(slot.type),
    slot.section,
    ?slot.subsection,
    scheduleTimeRangeLabel(context, slot.startTime, slot.endTime),
  ].join(' · ');

  Widget _buildRoster(
    BuildContext context,
    StaffAttendanceQuery query,
    AuthenticatedUiScope scope, {
    StaffAttendanceSessionQuery? session,
    bool canMark = true,
  }) {
    final provider = session == null
        ? staffCourseAttendanceProvider(query)
        : staffAttendanceSessionRosterProvider(session);
    final roster = ref.watch(provider);
    return roster.when(
      loading: () => const HorusLoadingState(),
      error: (error, _) => HorusErrorState(
        message: error is AppException ? error.message : t.academic.error,
        onRetry: () => ref.invalidate(provider),
      ),
      data: (students) => students.isEmpty
          ? HorusEmptyState(
              icon: Icons.people_outline,
              title: t.academic.no_data,
            )
          : ListView.separated(
              itemCount: students.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final student = students[index];
                return _attendanceRow(
                  context,
                  student,
                  scope,
                  query,
                  session,
                  canMark,
                );
              },
            ),
    );
  }

  Widget _attendanceRow(
    BuildContext context,
    StaffAttendanceStudent student,
    AuthenticatedUiScope scope,
    StaffAttendanceQuery query,
    StaffAttendanceSessionQuery? session,
    bool canMark,
  ) {
    final arabicName = student.nameAr?.trim();
    final displayName =
        Localizations.localeOf(context).languageCode == 'ar' &&
            arabicName != null &&
            arabicName.isNotEmpty
        ? arabicName
        : student.name;
    final name = Text(
      displayName,
      style: Theme.of(context).textTheme.bodyMedium,
    );
    Widget statusControl({required bool expand}) =>
        _savingStudentId == student.studentId
        ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : DropdownButton<String>(
            key: ValueKey((scope, query, session, student.studentId)),
            isExpanded: expand,
            itemHeight: null,
            value:
                const {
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
              DropdownMenuItem(value: 'late', child: Text(t.attendance.late)),
              DropdownMenuItem(
                value: 'excused',
                child: Text(t.attendance.excused),
              ),
            ],
            onChanged: !canMark || _savingStudentId != null
                ? null
                : (status) {
                    if (status != null &&
                        mounted &&
                        ref.read(authControllerProvider).isReady &&
                        ref.read(authenticatedUiScopeProvider) == scope &&
                        widget.courseId == query.courseId &&
                        _day == query.date &&
                        _bySession == (session != null) &&
                        (session == null ||
                            _selectedSessionId == session.scheduleId)) {
                      _save(query, student, status, session: session);
                    }
                  },
          );
    return HorusCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final largeText = MediaQuery.textScalerOf(context).scale(14) >= 21;
          return constraints.maxWidth < 360 || largeText
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [name, statusControl(expand: true)],
                )
              : Row(
                  children: [
                    Expanded(child: name),
                    const SizedBox(width: AppSpacing.sm),
                    statusControl(expand: false),
                  ],
                );
        },
      ),
    );
  }
}
