import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/shared/utils/directional_icons.dart';
import 'package:intl/intl.dart';
import 'package:horus/core/i18n/schedule_labels.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/student_attendance_provider.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

class AttendanceModePicker extends StatelessWidget {
  const AttendanceModePicker({
    super.key,
    required this.scheduled,
    required this.onChanged,
  });

  final bool scheduled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final labels = context.t.course_workspace;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        ChoiceChip(
          label: Text(labels.course_day),
          selected: !scheduled,
          onSelected: (_) => onChanged(false),
        ),
        ChoiceChip(
          label: Text(labels.scheduled_session),
          selected: scheduled,
          onSelected: (_) => onChanged(true),
        ),
      ],
    );
  }
}

class StudentSessionAttendanceList extends ConsumerStatefulWidget {
  const StudentSessionAttendanceList({super.key, this.courseId});

  final String? courseId;

  @override
  ConsumerState<StudentSessionAttendanceList> createState() =>
      _StudentSessionAttendanceListState();
}

class _StudentSessionAttendanceListState
    extends ConsumerState<StudentSessionAttendanceList> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final query = (page: _page, courseId: widget.courseId);
    final records = ref.watch(studentSessionAttendanceProvider(query));
    final labels = MaterialLocalizations.of(context);
    final strings = context.t;
    final locale = Localizations.localeOf(context);
    final dateFormat = DateFormat.yMMMd(locale.toLanguageTag());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.course_workspace.session_time_zone,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (_page > 0 || records.value?.length == attendancePageSize)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: labels.previousPageTooltip,
                onPressed: _page > 0 ? () => setState(() => _page--) : null,
                icon: Icon(directionalChevron(context, forward: false)),
              ),
              Text('${_page + 1}'),
              IconButton(
                tooltip: labels.nextPageTooltip,
                onPressed: records.value?.length == attendancePageSize
                    ? () => setState(() => _page++)
                    : null,
                icon: Icon(directionalChevron(context, forward: true)),
              ),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: records.when(
            loading: () => const HorusLoadingState(),
            error: (_, _) => HorusErrorState(
              message: strings.academic.error,
              onRetry: () =>
                  ref.invalidate(studentSessionAttendanceProvider(query)),
            ),
            data: (items) => items.isEmpty
                ? HorusEmptyState(
                    icon: Icons.fact_check_outlined,
                    title: strings.academic.no_data,
                  )
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final record = items[index];
                      final courseName =
                          (locale.languageCode == 'ar'
                              ? record.courseNameAr ?? record.courseName
                              : record.courseName ?? record.courseNameAr) ??
                          record.courseCode;
                      final status = switch (record.status) {
                        AttendanceStatus.present => strings.attendance.present,
                        AttendanceStatus.absent => strings.attendance.absent,
                        AttendanceStatus.late => strings.attendance.late,
                        AttendanceStatus.excused => strings.attendance.excused,
                        AttendanceStatus.unknown => strings.academic.no_data,
                      };
                      return HorusCard(
                        key: ValueKey(record.id),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.courseId == null && courseName != null)
                              Text(courseName),
                            Text(
                              status,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              '${dateFormat.format(record.date)} · ${scheduleTimeRangeLabel(context, record.startTime, record.endTime)}',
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
