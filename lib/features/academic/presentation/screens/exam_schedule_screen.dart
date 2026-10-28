import 'package:horus/features/academic/presentation/providers/exam_schedule_provider.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'dart:async';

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
import 'package:intl/intl.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

part 'exam_date_scroller.dart';
part 'exam_countdown.dart';
part 'exam_card.dart';

class ExamScheduleScreen extends HookConsumerWidget {
  const ExamScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = useState<DateTime?>(null);
    final semesterAsync = ref.watch(currentSemesterProvider);
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.academic.exam_schedule),
        leading: BackButton(onPressed: () => context.backToHorus()),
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
              final selected = selectedDate.value;
              final visible = exams
                  .where(
                    (exam) =>
                        selected == null ||
                        DateUtils.isSameDay(exam.examDate, selected),
                  )
                  .toList();
              final upcoming = exams
                  .where((exam) => _examStart(exam).isAfter(DateTime.now()))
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
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            semesterName,
                            style: Theme.of(context).textTheme.titleLarge,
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
                        );
                        if (constraints.maxWidth >= 900 &&
                            MediaQuery.textScalerOf(context).scale(16) <= 24) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: summary),
                              const SizedBox(width: 16),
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
                        title: t.academic.no_exams_on_this_day,
                      ),
                    )
                  else
                    SliverList.builder(
                      itemCount: visible.length,
                      itemBuilder: (context, index) =>
                          _ExamCard(exam: visible[index]),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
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
  );
}
