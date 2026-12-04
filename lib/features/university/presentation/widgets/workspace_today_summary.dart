import 'package:horus/features/academic/academic.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_section_header.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

class WorkspaceTodaySummary extends ConsumerStatefulWidget {
  const WorkspaceTodaySummary({super.key});

  @override
  ConsumerState<WorkspaceTodaySummary> createState() =>
      _WorkspaceTodaySummaryState();
}

class _WorkspaceTodaySummaryState extends ConsumerState<WorkspaceTodaySummary> {
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  int? _minutes(String time) {
    final parts = time.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour > 23 || minute > 59) return null;
    return hour * 60 + minute;
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(studentScheduleProvider);
    return schedule.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      loading: () => const Padding(
        padding: EdgeInsets.only(top: AppSpacing.lg),
        child: HorusLoadingState(inline: true),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: HorusCard(
          child: Row(
            children: [
              Expanded(child: Text(t.academic.error)),
              IconButton(
                tooltip: t.shared.retry,
                onPressed: () => ref.invalidate(studentScheduleProvider),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
      ),
      data: (meetings) {
        final now = DateTime.now();
        final currentMinute = now.hour * 60 + now.minute;
        final remaining = meetings.where((meeting) {
          final end = _minutes(meeting.endTime);
          return meeting.day != ScheduleDay.unknown &&
              meeting.day.index + 1 == now.weekday &&
              end != null &&
              end > currentMinute &&
              _minutes(meeting.startTime) != null;
        }).toList()..sort((a, b) => a.startTime.compareTo(b.startTime));
        if (remaining.isEmpty) return const SizedBox.shrink();
        final meeting = remaining.first;
        final start = _minutes(meeting.startTime)!;
        final end = _minutes(meeting.endTime)!;
        final isArabic = t.$meta.locale.languageCode == 'ar';
        final course = meeting.course;
        final name = course == null
            ? t.academic.no_data
            : isArabic
            ? course.nameAr ?? course.nameEn
            : course.nameEn;
        final startTime = TimeOfDay(
          hour: start ~/ 60,
          minute: start % 60,
        ).format(context);
        final endTime = TimeOfDay(
          hour: end ~/ 60,
          minute: end % 60,
        ).format(context);
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HorusSectionHeader(
                title: '${t.glass_ui.today} · ${t.schedule.title}',
              ),
              const SizedBox(height: AppSpacing.sm),
              HorusCard(
                key: const ValueKey('workspace-today-summary'),
                child: Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    Text(name, style: Theme.of(context).textTheme.titleMedium),
                    if (meeting.isSupervision) ...[
                      Text(timetableSessionTypeLabel(meeting.scheduleType)),
                      const ScheduleSupervisionBadge(),
                    ],
                    Text(
                      '$startTime – $endTime',
                      textDirection: TextDirection.ltr,
                    ),
                    Text(
                      start <= currentMinute
                          ? t.schedule.status_started
                          : t.schedule.status_active,
                    ),
                    if (meeting.room != null && meeting.room!.trim().isNotEmpty)
                      Text(meeting.room!),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
