import 'package:horus/features/academic/presentation/providers/exam_schedule_provider.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/presentation/widgets/schedule_presentation.dart';

import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

part 'exam_date_scroller.dart';
part 'exam_countdown.dart';
part 'exam_card.dart';

class ExamScheduleScreen extends HookConsumerWidget {
  const ExamScheduleScreen({super.key, this.allowManagement = false});
  final bool allowManagement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = useState<DateTime?>(null);
    final clock = useState(DateTime.now());
    useEffect(() {
      final timer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => clock.value = DateTime.now(),
      );
      return timer.cancel;
    }, const []);
    final semesterAsync = ref.watch(currentSemesterProvider);
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.academic.exam_schedule),
        leading: BackButton(onPressed: () => context.backToHorus()),
        actions: [
          if (allowManagement)
            IconButton(
              key: const ValueKey('exam-planning-open'),
              tooltip: t.extracted.manage_schedules,
              icon: const Icon(Icons.edit_calendar),
              onPressed: () => context.push('/exam-schedule?manage=1'),
            ),
        ],
      ),
      body: semesterAsync.when(
        loading: () => const HorusLoadingState(),
        error: (_, _) => HorusErrorState(
          message: t.enrollment.error_loading,
          onRetry: () => ref.invalidate(currentSemesterProvider),
        ),
        data: (semester) {
          if (semester == null) {
            return HorusEmptyState(
              icon: LucideIcons.calendarDays,
              title: t.academic.no_data,
            );
          }
          final examsAsync = ref.watch(examScheduleProvider(semester.code));
          return examsAsync.when(
            loading: () => const HorusLoadingState(),
            error: (_, _) => HorusErrorState(
              message: t.enrollment.error_loading,
              onRetry: () =>
                  ref.invalidate(examScheduleProvider(semester.code)),
            ),
            data: (records) {
              final exams = [...records]
                ..sort((a, b) => _examStart(a).compareTo(_examStart(b)));
              final dates = exams
                  .map((exam) => DateUtils.dateOnly(exam.examDate))
                  .toSet()
                  .toList();
              final selected =
                  dates.any(
                    (date) => DateUtils.isSameDay(date, selectedDate.value),
                  )
                  ? selectedDate.value
                  : null;
              final visible = exams
                  .where(
                    (exam) =>
                        selected == null ||
                        DateUtils.isSameDay(exam.examDate, selected),
                  )
                  .toList();
              final upcoming = exams
                  .where(
                    (exam) =>
                        _validExamTime(exam.startTime) &&
                        _examStart(exam).isAfter(clock.value),
                  )
                  .firstOrNull;
              final semesterName = t.$meta.locale.languageCode == 'ar'
                  ? semester.nameAr ?? semester.nameEn
                  : semester.nameEn;
              final summary = AppCard(
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.calendarDays,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.gridSpacing),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            semesterName,
                            style: scheduleTextStyle(
                              Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            semester.code,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (upcoming == null) return summary;
                        final countdown = _ExamCountdown(
                          nextExam: _examStart(upcoming),
                          now: clock.value,
                          courseName:
                              upcoming.courseName ??
                              upcoming.courseCode ??
                              upcoming.courseId,
                        );
                        if (constraints.maxWidth >= 900 &&
                            MediaQuery.textScalerOf(context).scale(16) <= 24) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: summary),
                              const SizedBox(width: AppSpacing.gridSpacing),
                              Expanded(child: countdown),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            summary,
                            const SizedBox(height: 12),
                            countdown,
                          ],
                        );
                      },
                    ),
                  ),
                  if (dates.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      sliver: SliverToBoxAdapter(
                        child: _DateScroller(
                          dates: dates,
                          selectedDate: selected,
                          onDateSelected: (date) => selectedDate.value = date,
                        ),
                      ),
                    ),
                  if (visible.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: HorusEmptyState(
                        icon: LucideIcons.calendarX,
                        title: t.academic.no_exams_scheduled,
                      ),
                    )
                  else
                    SliverList.builder(
                      itemCount: visible
                          .map((exam) => DateUtils.dateOnly(exam.examDate))
                          .toSet()
                          .length,
                      itemBuilder: (context, index) {
                        final groupedDates = visible
                            .map((exam) => DateUtils.dateOnly(exam.examDate))
                            .toSet()
                            .toList();
                        final date = groupedDates[index];
                        return _ExamDateGroup(
                          date: date,
                          exams: visible
                              .where(
                                (exam) =>
                                    DateUtils.isSameDay(exam.examDate, date),
                              )
                              .toList(),
                          upcomingId: upcoming?.id,
                        );
                      },
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.sectionSpacing),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

DateTime _examStart(ExamScheduleRecord exam) {
  final parts = exam.startTime.split(':');
  final hour = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
  final minute = parts.length > 1 ? int.tryParse(parts[1]) : null;
  if (hour == null ||
      minute == null ||
      hour < 0 ||
      hour > 23 ||
      minute < 0 ||
      minute > 59) {
    return exam.examDate;
  }
  return DateTime(
    exam.examDate.year,
    exam.examDate.month,
    exam.examDate.day,
    hour,
    minute,
    parts.length > 2 ? int.tryParse(parts[2].split('.').first) ?? 0 : 0,
  );
}

bool _validExamTime(String time) {
  final parts = time.split(':');
  if (parts.length < 2) return false;
  final hour = int.tryParse(parts[0]), minute = int.tryParse(parts[1]);
  return hour != null &&
      minute != null &&
      hour >= 0 &&
      hour < 24 &&
      minute >= 0 &&
      minute < 60;
}

class _ExamDateGroup extends StatelessWidget {
  const _ExamDateGroup({
    required this.date,
    required this.exams,
    required this.upcomingId,
  });
  final DateTime date;
  final List<ExamScheduleRecord> exams;
  final String? upcomingId;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final requestedColumns = MediaQuery.textScalerOf(context).scale(16) > 24
          ? 1
          : constraints.maxWidth >= 1200
          ? 3
          : constraints.maxWidth >= 720
          ? 2
          : 1;
      final columns = requestedColumns > exams.length
          ? exams.length
          : requestedColumns;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(
              DateFormat.yMMMMEEEEd(t.$meta.locale.languageCode).format(date),
              key: ValueKey('exam-group-${date.toIso8601String()}'),
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          for (var start = 0; start < exams.length; start += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var column = 0; column < columns; column++) ...[
                    if (column > 0) const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: start + column < exams.length
                          ? _ExamCard(
                              exam: exams[start + column],
                              upcoming: exams[start + column].id == upcomingId,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );
}
