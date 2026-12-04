import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/academic/presentation/providers/staff_attendance_provider.dart';
import 'package:horus/features/academic/presentation/providers/professor_provider.dart';
import 'package:horus/core/i18n/schedule_labels.dart';
import 'package:horus/features/academic/presentation/widgets/schedule_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/presentation/providers/course_workspace_provider.dart';
import 'package:horus/features/academic/presentation/screens/course_grades_screen.dart';
import 'package:horus/features/academic/presentation/providers/student_attendance_provider.dart';
import 'package:horus/features/academic/presentation/widgets/student_session_attendance.dart';
import 'package:horus/features/academic/data/repositories/staff_attendance_repository.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_upload_dialog.dart';
import 'package:horus/features/academic/presentation/widgets/course_material_audience_folders.dart';
import 'package:horus/features/academic/presentation/course_file_size_format.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_actions.dart';
import 'package:horus/features/academic/domain/course.dart';
import 'package:horus/features/messaging/presentation/widgets/college_direct_message_button.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/utils/directional_icons.dart';
import 'package:horus/shared/utils/content_direction.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_feature_banner.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

part 'course_workspace_navigation.dart';
part 'course_workspace_staff_attendance.dart';

enum CourseWorkspaceSection {
  overview,
  posts,
  materials,
  assignments,
  attendance,
  grades,
  schedule,
  exams,
  people,
  groups,
}

extension CourseWorkspaceSectionX on CourseWorkspaceSection {
  String get path => name;

  String label(BuildContext context) {
    final strings = context.t.course_workspace;
    return switch (this) {
      CourseWorkspaceSection.overview => strings.overview,
      CourseWorkspaceSection.posts => strings.posts,
      CourseWorkspaceSection.materials => strings.materials,
      CourseWorkspaceSection.assignments => strings.assignments,
      CourseWorkspaceSection.attendance => strings.attendance,
      CourseWorkspaceSection.grades => strings.grades,
      CourseWorkspaceSection.schedule => strings.schedule,
      CourseWorkspaceSection.exams => strings.exams,
      CourseWorkspaceSection.people => strings.people,
      CourseWorkspaceSection.groups => strings.groups,
    };
  }

  static CourseWorkspaceSection parse(String? value) =>
      CourseWorkspaceSection.values.firstWhere(
        (section) => section.path == value,
        orElse: () => CourseWorkspaceSection.overview,
      );

  static bool contains(String? value) =>
      CourseWorkspaceSection.values.any((section) => section.path == value);

  /// Present each functional course operation once. Server-side course access
  /// and grading delegation still determine which records can be used.
  static List<CourseWorkspaceSection> visibleFor(AuthState auth) => [
    CourseWorkspaceSection.overview,
    CourseWorkspaceSection.posts,
    CourseWorkspaceSection.materials,
    if (auth.hasPermission(RolePermission.enrollCourses) ||
        auth.hasPermission(RolePermission.manageAttendance))
      CourseWorkspaceSection.attendance,
    if (auth.hasPermission(RolePermission.manageGrades) ||
        auth.hasPermission(RolePermission.manageAttendance))
      CourseWorkspaceSection.grades,
    CourseWorkspaceSection.schedule,
    CourseWorkspaceSection.exams,
    if (auth.profile?.roles.contains(UserRole.professor) == true &&
        auth.hasPermission(RolePermission.manageTAs))
      CourseWorkspaceSection.people,
  ];
}

class CourseWorkspaceScreen extends ConsumerWidget {
  const CourseWorkspaceScreen({
    super.key,
    required this.courseId,
    this.section = CourseWorkspaceSection.overview,
  });

  final String courseId;
  final CourseWorkspaceSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseWorkspaceCourseProvider(courseId));
    return course.when(
      loading: () => HorusPageScaffold(
        appBar: AppBar(title: Text(t.navigation.courses)),
        body: const HorusLoadingState(),
      ),
      error: (_, _) => HorusPageScaffold(
        appBar: AppBar(title: Text(t.navigation.courses)),
        body: HorusErrorState(
          message: t.academic.error,
          onRetry: () =>
              ref.invalidate(courseWorkspaceCourseProvider(courseId)),
        ),
      ),
      data: (record) {
        if (record == null) {
          return HorusPageScaffold(
            appBar: AppBar(
              leading: _BackButton(onPressed: () => _goBack(context)),
              title: Text(t.navigation.courses),
            ),
            body: HorusEmptyState(
              icon: Icons.lock_outline,
              title: t.course_workspace.access_denied,
            ),
          );
        }
        return _CourseWorkspaceContent(
          course: record,
          section: section,
          onBack: () => _goBack(context),
          onSectionSelected: (next) {
            final route = next == CourseWorkspaceSection.overview
                ? '/courses/${Uri.encodeComponent(courseId)}'
                : '/courses/${Uri.encodeComponent(courseId)}/${next.path}';
            context.go(route);
          },
        );
      },
    );
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/courses');
    }
  }
}

class _CourseWorkspaceContent extends ConsumerWidget {
  const _CourseWorkspaceContent({
    required this.course,
    required this.section,
    required this.onBack,
    required this.onSectionSelected,
  });

  final Course course;
  final CourseWorkspaceSection section;
  final VoidCallback onBack;
  final ValueChanged<CourseWorkspaceSection> onSectionSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availableSections = CourseWorkspaceSectionX.visibleFor(
      ref.watch(authControllerProvider),
    );
    return HorusPageScaffold(
      maxContentWidth: double.infinity,
      applyPagePadding: false,
      appBar: AppBar(
        leading: _BackButton(onPressed: onBack),
        title: Builder(
          builder: (context) {
            final isArabic = t.$meta.locale.languageCode == 'ar';
            final name = isArabic && course.nameAr?.trim().isNotEmpty == true
                ? course.nameAr!
                : course.name;
            return Semantics(
              header: true,
              label: '${course.code}, $name, ${section.label(context)}',
              child: Text(
                '${course.code} · $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          },
        ),
      ),
      body: Column(
        children: [
          _CourseSectionNavigation(
            section: section,
            visibleSections: availableSections,
            onSelected: onSectionSelected,
            expanded: false,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: availableSections.contains(section)
                  ? _sectionBody(context)
                  : HorusEmptyState(
                      icon: Icons.lock_outline,
                      title: section.label(context),
                      subtitle: t.course_workspace.not_available,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionBody(BuildContext context) => switch (section) {
    CourseWorkspaceSection.overview => _CourseOverview(course: course),
    CourseWorkspaceSection.posts => _CourseAnnouncements(courseId: course.id),
    CourseWorkspaceSection.materials => _CourseMaterials(course: course),
    CourseWorkspaceSection.attendance => _CourseAttendance(courseId: course.id),
    CourseWorkspaceSection.schedule => _CourseSchedule(courseId: course.id),
    CourseWorkspaceSection.exams => _CourseExams(courseId: course.id),
    CourseWorkspaceSection.people ||
    CourseWorkspaceSection.groups => _CoursePeople(courseId: course.id),
    CourseWorkspaceSection.assignments => HorusEmptyState(
      icon: _sectionIcon(section),
      title: section.label(context),
      subtitle: t.course_workspace.not_available,
    ),
    CourseWorkspaceSection.grades => CourseGradesScreen(courseId: course.id),
  };

  IconData _sectionIcon(CourseWorkspaceSection section) => switch (section) {
    CourseWorkspaceSection.assignments => Icons.assignment_outlined,
    CourseWorkspaceSection.grades => Icons.grade_outlined,
    CourseWorkspaceSection.people => Icons.people_outline,
    CourseWorkspaceSection.groups => Icons.groups_outlined,
    _ => Icons.school_outlined,
  };
}

class _CourseOverview extends ConsumerWidget {
  const _CourseOverview({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final name = isArabic && course.nameAr?.trim().isNotEmpty == true
        ? course.nameAr!
        : course.name;
    final auth = ref.watch(authControllerProvider);
    final registeredSchedule = auth.hasPermission(RolePermission.enrollCourses)
        ? ref.watch(courseWorkspaceScheduleProvider(course.id))
        : null;
    return ListView(
      children: [
        HorusFeatureBanner(title: name, subtitle: course.code),
        const SizedBox(height: AppSpacing.md),
        HorusCard(
          variant: AppCardVariant.academic,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(course.code, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${course.credits} ${t.academic.credits}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (course.description?.trim().isNotEmpty == true) ...[
                const SizedBox(height: AppSpacing.fieldSpacing),
                Text(
                  course.description!,
                  textDirection: contentDirection(
                    course.description!,
                    Directionality.of(context),
                  ),
                  textAlign: Directionality.of(context) == TextDirection.rtl
                      ? TextAlign.right
                      : TextAlign.left,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
        if (registeredSchedule != null)
          registeredSchedule.when(
            loading: () => const Padding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              child: HorusLoadingState(inline: true),
            ),
            error: (_, _) => const SizedBox.shrink(),
            data: (meetings) {
              if (meetings.isEmpty) return const SizedBox.shrink();
              final first = meetings.first;
              final labels = [
                first.sectionName,
                first.subSectionName,
              ].whereType<String>().where((value) => value.isNotEmpty).toList();
              if (labels.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: HorusCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.groups_outlined),
                    title: Text(t.course_workspace.registered_section),
                    subtitle: Text(labels.join(' · ')),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _CourseAnnouncements extends ConsumerWidget {
  const _CourseAnnouncements({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(courseWorkspaceAnnouncementsProvider(courseId));
    return items.when(
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: t.academic.error,
        onRetry: () =>
            ref.invalidate(courseWorkspaceAnnouncementsProvider(courseId)),
      ),
      data: (announcements) => announcements.isEmpty
          ? HorusEmptyState(
              icon: Icons.campaign_outlined,
              title: t.course_workspace.no_announcements,
            )
          : ListView.separated(
              itemCount: announcements.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final announcement = announcements[index];
                final isArabic = t.$meta.locale.languageCode == 'ar';
                final title =
                    isArabic && announcement.titleAr?.trim().isNotEmpty == true
                    ? announcement.titleAr!
                    : announcement.title;
                final content =
                    isArabic &&
                        announcement.contentAr?.trim().isNotEmpty == true
                    ? announcement.contentAr!
                    : announcement.content;
                return HorusCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        DateFormat.yMMMd(
                          Localizations.localeOf(context).toLanguageTag(),
                        ).format(announcement.publishedAt.toLocal()),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        content,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _CourseMaterials extends ConsumerWidget {
  const _CourseMaterials({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final files = ref.watch(courseWorkspaceMaterialsProvider(course.id));
    final auth = ref.watch(authControllerProvider);
    return Column(
      children: [
        if (auth.hasPermission(RolePermission.uploadMaterials))
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.icon(
              onPressed: () async {
                final uploaded = await showDialog<bool>(
                  context: context,
                  builder: (_) => CourseFileUploadDialog(
                    courseId: course.id,
                    courseCode: course.code,
                  ),
                );
                if (context.mounted && uploaded == true) {
                  ref.invalidate(courseWorkspaceMaterialsProvider(course.id));
                }
              },
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(t.course_workspace.upload_material),
            ),
          ),
        if (auth.hasPermission(RolePermission.uploadMaterials))
          const SizedBox(height: AppSpacing.md),
        Expanded(
          child: files.when(
            loading: () => const HorusLoadingState(),
            error: (_, _) => HorusErrorState(
              message: t.academic.error,
              onRetry: () =>
                  ref.invalidate(courseWorkspaceMaterialsProvider(course.id)),
            ),
            data: (records) => CourseMaterialAudienceFolders(
              courseId: course.id,
              unfiled: [
                for (final record in records)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _MaterialRow(record: record),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MaterialRow extends StatelessWidget {
  const _MaterialRow({required this.record});

  final SharedFileRecord record;

  @override
  Widget build(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final title = isArabic && record.titleAr?.trim().isNotEmpty == true
        ? record.titleAr!
        : record.title;
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(record.createdAt.toLocal());
    final fileSize = formatCourseFileSize(record.fileSizeBytes);
    return HorusCard(
      child: Row(
        children: [
          Icon(
            Icons.insert_drive_file_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  fileSize == null ? date : '$fileSize · $date',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (record.courseId != null)
            CourseFileActions(
              courseId: record.courseId!,
              fileId: record.id,
              fileType: record.fileType,
              title: title,
            ),
        ],
      ),
    );
  }
}

class _CourseAttendance extends ConsumerStatefulWidget {
  const _CourseAttendance({required this.courseId});

  final String courseId;

  @override
  ConsumerState<_CourseAttendance> createState() => _CourseAttendanceState();
}

class _CourseAttendanceState extends ConsumerState<_CourseAttendance> {
  int _page = 0;
  bool _scheduled = false;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    if (auth.hasPermission(RolePermission.manageAttendance)) {
      return _StaffCourseAttendance(
        key: ValueKey((
          ref.watch(authenticatedUiScopeProvider),
          widget.courseId,
        )),
        courseId: widget.courseId,
      );
    }
    if (!auth.hasPermission(RolePermission.enrollCourses)) {
      return HorusEmptyState(
        icon: Icons.event_available_outlined,
        title: t.course_workspace.attendance,
        subtitle: t.course_workspace.not_available,
      );
    }
    final user = ref.watch(authControllerProvider).user;
    if (user == null) return const SizedBox.shrink();
    if (auth.hasPermission(RolePermission.viewAttendance)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AttendanceModePicker(
            scheduled: _scheduled,
            onChanged: (value) => setState(() => _scheduled = value),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: _scheduled
                ? StudentSessionAttendanceList(
                    key: ValueKey((
                      ref.watch(authenticatedUiScopeProvider),
                      widget.courseId,
                    )),
                    courseId: widget.courseId,
                  )
                : _courseDayRecords(context),
          ),
        ],
      );
    }
    return _courseDayRecords(context);
  }

  Widget _courseDayRecords(BuildContext context) {
    final records = ref.watch(
      studentAttendanceProvider((page: _page, courseId: widget.courseId)),
    );
    return records.when(
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: t.academic.error,
        onRetry: () => ref.invalidate(
          studentAttendanceProvider((page: _page, courseId: widget.courseId)),
        ),
      ),
      data: (items) => items.isEmpty
          ? HorusEmptyState(
              icon: Icons.event_available_outlined,
              title: t.academic.no_data,
            )
          : Column(
              children: [
                HorusCard(
                  child: Wrap(
                    spacing: AppSpacing.gridSpacing,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _AttendanceCount(
                        label: t.attendance.present,
                        value: items
                            .where((r) => r.status == AttendanceStatus.present)
                            .length,
                      ),
                      _AttendanceCount(
                        label: t.attendance.absent,
                        value: items
                            .where((r) => r.status == AttendanceStatus.absent)
                            .length,
                      ),
                      _AttendanceCount(
                        label: t.attendance.late,
                        value: items
                            .where((r) => r.status == AttendanceStatus.late)
                            .length,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return HorusCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_note_outlined),
                          title: Text(_attendanceLabel(item.status)),
                          subtitle: Text(
                            DateFormat.yMMMd(
                              Localizations.localeOf(context).toLanguageTag(),
                            ).format(item.date.toLocal()),
                          ),
                          trailing: item.notes == null || item.notes!.isEmpty
                              ? null
                              : Tooltip(
                                  message: item.notes!,
                                  child: const Icon(Icons.info_outline),
                                ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).previousPageTooltip,
                      onPressed: _page > 0
                          ? () => setState(() => _page--)
                          : null,
                      icon: Icon(directionalChevron(context, forward: false)),
                    ),
                    Text('${_page + 1}'),
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).nextPageTooltip,
                      onPressed: items.length == attendancePageSize
                          ? () => setState(() => _page++)
                          : null,
                      icon: Icon(directionalChevron(context, forward: true)),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  String _attendanceLabel(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => t.attendance.present,
    AttendanceStatus.absent => t.attendance.absent,
    AttendanceStatus.late => t.attendance.late,
    AttendanceStatus.excused => t.attendance.excused,
    AttendanceStatus.unknown => t.attendance.unknown,
  };
}

class _AttendanceCount extends StatelessWidget {
  const _AttendanceCount({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value.toString(), style: Theme.of(context).textTheme.titleLarge),
      Text(label, style: Theme.of(context).textTheme.labelMedium),
    ],
  );
}

class _CourseSchedule extends ConsumerWidget {
  const _CourseSchedule({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(courseWorkspaceScheduleProvider(courseId));
    return schedule.when(
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: t.academic.error,
        onRetry: () =>
            ref.invalidate(courseWorkspaceScheduleProvider(courseId)),
      ),
      data: (items) => items.isEmpty
          ? HorusEmptyState(
              icon: Icons.calendar_today_outlined,
              title: t.course_workspace.no_schedule,
            )
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final item = items[index];
                final room = [item.room, item.building]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(' · ');
                final section = [item.sectionName, item.subSectionName]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(' · ');
                final staff = [item.professorName, item.teachingAssistantName]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(' · ');
                final details = [
                  room,
                  section,
                  staff,
                ].where((value) => value.isNotEmpty).join(' · ');
                return HorusCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule_outlined),
                    title: Text(
                      '${scheduleDayLabel(item.day.name)} · ${_formatTime(context, item.startTime)}–${_formatTime(context, item.endTime)}',
                    ),
                    subtitle: item.isSupervision
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpacing.xs),
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.xs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    timetableSessionTypeLabel(
                                      item.scheduleType,
                                    ),
                                  ),
                                  const ScheduleSupervisionBadge(),
                                ],
                              ),
                              if (details.isNotEmpty) Text(details),
                            ],
                          )
                        : details.isEmpty
                        ? null
                        : Text(details),
                  ),
                );
              },
            ),
    );
  }

  String _formatTime(BuildContext context, Object? value) {
    final parts = value?.toString().split(':') ?? const [];
    if (parts.length < 2) return value?.toString() ?? '';
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return value?.toString() ?? '';
    }
    return MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay(hour: hour, minute: minute));
  }
}

class _CoursePeople extends ConsumerWidget {
  const _CoursePeople({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final canManageTAs =
        auth.profile?.roles.contains(UserRole.professor) == true &&
        auth.hasPermission(RolePermission.manageTAs);
    if (!canManageTAs) {
      return HorusEmptyState(
        icon: Icons.people_outline,
        title: t.course_workspace.people,
        subtitle: t.course_workspace.not_available,
      );
    }
    final profile = ref.watch(professorProfileProvider);
    return profile.when(
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: t.academic.error,
        onRetry: () => ref.invalidate(professorProfileProvider),
      ),
      data: (value) => value == null
          ? HorusEmptyState(
              icon: Icons.people_outline,
              title: t.academic.no_data,
            )
          : ListView(
              children: [
                if (canManageTAs)
                  HorusCard(
                    onTap: () => context.push(
                      '/manage-tas?courseId=${Uri.encodeComponent(courseId)}',
                      extra: value,
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.people_alt_outlined),
                      title: Text(t.academic.manage_tas),
                      trailing: Icon(
                        directionalChevron(context, forward: true),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  t.course_workspace.legacy_scope_notice,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
    );
  }
}

class _CourseExams extends ConsumerWidget {
  const _CourseExams({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(courseWorkspaceExamsProvider(courseId));
    return exams.when(
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: t.academic.error,
        onRetry: () => ref.invalidate(courseWorkspaceExamsProvider(courseId)),
      ),
      data: (items) => items.isEmpty
          ? HorusEmptyState(
              icon: Icons.event_outlined,
              title: t.course_workspace.no_exams,
            )
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final exam = items[index];
                final room = [exam.room, exam.building]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(' · ');
                return HorusCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(_examLabel(exam.examType)),
                    subtitle: Text(
                      '${DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(exam.examDate.toLocal())} · ${_formatExamTime(context, exam.startTime)}–${_formatExamTime(context, exam.endTime)}${room.isEmpty ? '' : ' · $room'}',
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _examLabel(ExamType type) => switch (type) {
    ExamType.midterm => t.course_workspace.exam_midterm,
    ExamType.finalExam => t.course_workspace.exam_final,
    ExamType.quiz => t.course_workspace.exam_quiz,
    ExamType.makeup => t.course_workspace.exam_makeup,
    ExamType.unknown => t.course_workspace.exam_unknown,
  };

  String _formatExamTime(BuildContext context, String value) {
    final parts = value.split(':');
    if (parts.length < 2) return value;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return value;
    }
    return MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay(hour: hour, minute: minute));
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: onPressed,
    icon: const BackButtonIcon(),
  );
}
