import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/academic/presentation/providers/course_catalog_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/student_attendance_provider.dart';
import 'package:horus/features/academic/presentation/widgets/student_session_attendance.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

/// Reference-aligned presentation over the existing paged attendance provider.
class AttendanceReferenceScreen extends ConsumerStatefulWidget {
  const AttendanceReferenceScreen({super.key, this.courseId});

  final String? courseId;

  @override
  ConsumerState<AttendanceReferenceScreen> createState() =>
      _AttendanceReferenceScreenState();
}

class _AttendanceReferenceScreenState
    extends ConsumerState<AttendanceReferenceScreen> {
  int _page = 0;
  bool _scheduled = false;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    if (auth.hasPermission(RolePermission.manageAttendance) &&
        widget.courseId == null) {
      return const _StaffAttendanceCoursePicker();
    }
    final canViewSessions = auth.hasPermission(RolePermission.viewAttendance);
    final scheduled = canViewSessions && _scheduled;
    final query = (page: _page, courseId: widget.courseId);
    final attendance = scheduled
        ? null
        : ref.watch(studentAttendanceProvider(query));
    final labels = MaterialLocalizations.of(context);
    return HorusPageScaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.backToHorus()),
        title: Text(t.attendance.title),
        actions: attendance == null
            ? null
            : [
                IconButton(
                  tooltip: labels.previousPageTooltip,
                  onPressed: _page > 0 ? () => setState(() => _page--) : null,
                  icon: const BackButtonIcon(),
                ),
                Center(child: Text('${_page + 1}')),
                attendance.maybeWhen(
                  data: (records) => IconButton(
                    tooltip: labels.nextPageTooltip,
                    onPressed: records.length == attendancePageSize
                        ? () => setState(() => _page++)
                        : null,
                    icon: Transform.flip(
                      flipX: true,
                      child: const BackButtonIcon(),
                    ),
                  ),
                  orElse: () => IconButton(
                    tooltip: labels.nextPageTooltip,
                    onPressed: null,
                    icon: Transform.flip(
                      flipX: true,
                      child: const BackButtonIcon(),
                    ),
                  ),
                ),
              ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canViewSessions) ...[
            AttendanceModePicker(
              scheduled: scheduled,
              onChanged: (value) => setState(() => _scheduled = value),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Expanded(
            child: scheduled
                ? StudentSessionAttendanceList(
                    key: ValueKey((
                      ref.watch(authenticatedUiScopeProvider),
                      widget.courseId,
                    )),
                    courseId: widget.courseId,
                  )
                : attendance!.when(
                    loading: () => const HorusLoadingState(),
                    error: (_, _) => HorusErrorState(
                      message: t.academic.error,
                      onRetry: () =>
                          ref.invalidate(studentAttendanceProvider(query)),
                    ),
                    data: (records) {
                      if (records.isEmpty) {
                        return HorusEmptyState(
                          icon: Icons.fact_check_outlined,
                          title: t.academic.no_data,
                        );
                      }
                      final groups = <String, List<AttendanceRecord>>{};
                      for (final record in records) {
                        groups
                            .putIfAbsent(record.courseId, () => [])
                            .add(record);
                      }
                      return ListView.separated(
                        itemCount: groups.length + 1,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) => index == 0
                            ? _AttendanceSummary(records: records)
                            : _AttendanceCourseRow(
                                records: groups.values.elementAt(index - 1),
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceSummary extends StatelessWidget {
  const _AttendanceSummary({required this.records});

  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    final present = records
        .where((r) => r.status == AttendanceStatus.present)
        .length;
    final absent = records
        .where((r) => r.status == AttendanceStatus.absent)
        .length;
    final late = records.where((r) => r.status == AttendanceStatus.late).length;
    final ratio = ((present + late) * 100 / records.length).round();
    return HorusCard(
      variant: AppCardVariant.academic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.attendance.page_scope,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Text(
            t.attendance.ratio,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text('$ratio%', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              Text('${t.attendance.present}: $present'),
              Text('${t.attendance.absent}: $absent'),
              Text('${t.attendance.late}: $late'),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceCourseRow extends StatelessWidget {
  const _AttendanceCourseRow({required this.records});

  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final course = records.first.course;
    final name =
        (t.$meta.locale.languageCode == 'ar'
            ? course?.nameAr ?? course?.nameEn
            : course?.nameEn ?? course?.nameAr) ??
        course?.code ??
        records.first.courseId;
    final present = records
        .where((r) => r.status == AttendanceStatus.present)
        .length;
    final absent = records
        .where((r) => r.status == AttendanceStatus.absent)
        .length;
    final late = records.where((r) => r.status == AttendanceStatus.late).length;
    final ratio = ((present + late) * 100 / records.length).round();
    return HorusCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.fact_check_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(name, style: theme.textTheme.titleMedium)),
              const SizedBox(width: AppSpacing.sm),
              Text('$ratio%', style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              Text('${t.attendance.present}: $present'),
              Text('${t.attendance.absent}: $absent'),
              Text('${t.attendance.late}: $late'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 32,
            width: double.infinity,
            child: CustomPaint(
              painter: _AttendanceTrendPainter(
                records.reversed
                    .map(
                      (record) =>
                          record.status == AttendanceStatus.present ||
                          record.status == AttendanceStatus.late,
                    )
                    .toList(),
                theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceTrendPainter extends CustomPainter {
  const _AttendanceTrendPainter(this.values, this.color);

  final List<bool> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : size.width * i / (values.length - 1);
      final y = values[i] ? 2.0 : size.height - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    if (values.length == 1) {
      canvas.drawCircle(
        Offset(size.width / 2, values.first ? 2 : size.height - 2),
        2,
        paint,
      );
    } else {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AttendanceTrendPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.values != values;
}

class _StaffAttendanceCoursePicker extends ConsumerWidget {
  const _StaffAttendanceCoursePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    if (user == null || !auth.hasPermission(RolePermission.manageAttendance)) {
      return HorusPageScaffold(
        appBar: AppBar(title: Text(t.attendance.title)),
        body: HorusEmptyState(
          icon: Icons.lock_outline,
          title: t.course_workspace.not_available,
        ),
      );
    }
    final courses = ref.watch(courseCatalogProvider(user.id));
    return HorusPageScaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.backToHorus()),
        title: Text(t.attendance.title),
      ),
      body: courses.when(
        loading: () => const HorusLoadingState(),
        error: (_, _) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(courseCatalogProvider(user.id)),
        ),
        data: (catalog) => catalog.courses.isEmpty
            ? HorusEmptyState(
                icon: Icons.school_outlined,
                title: t.academic.no_data,
              )
            : ListView.separated(
                itemCount: catalog.courses.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final course = catalog.courses[index];
                  return HorusCard(
                    child: ListTile(
                      title: Text(course.name),
                      subtitle: Text(course.code),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(
                        '/courses/${Uri.encodeComponent(course.id)}/attendance',
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
