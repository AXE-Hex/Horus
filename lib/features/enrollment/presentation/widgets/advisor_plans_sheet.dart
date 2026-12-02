import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/presentation/widgets/recorded_action_plan.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/presentation/providers/advisor_provider.dart';
import 'package:horus/features/enrollment/presentation/widgets/advisor_plan_note_editor.dart';
import 'package:horus/shared/widgets/horus_bottom_sheet.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AdvisorPlansSheet extends ConsumerWidget {
  const AdvisorPlansSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final scope = ref.watch(authenticatedUiScopeProvider);
    return HorusBottomSheet(
      title: Row(
        children: [
          Expanded(child: Text(t.enrollment.assigned_students)),
          const CloseButton(),
        ],
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .62,
        child: auth.isLoading
            ? const HorusLoadingState()
            : auth.hasPermission(RolePermission.adviseStudents)
            ? _AssignedStudents(key: ValueKey(scope))
            : HorusEmptyState(
                icon: LucideIcons.lockKeyhole,
                title: t.resource_errors.forbidden,
              ),
      ),
    );
  }
}

class _AssignedStudents extends ConsumerStatefulWidget {
  const _AssignedStudents({super.key});

  @override
  ConsumerState<_AssignedStudents> createState() => _AssignedStudentsState();
}

class _AssignedStudentsState extends ConsumerState<_AssignedStudents> {
  AdvisorStudent? _student;

  @override
  Widget build(BuildContext context) {
    final student = _student;
    if (student == null) {
      return ref
          .watch(advisorStudentsProvider)
          .when(
            skipLoadingOnRefresh: false,
            loading: () => const HorusLoadingState(),
            error: (_, _) => HorusErrorState(
              message: t.academic.error,
              onRetry: () => ref.invalidate(advisorStudentsProvider),
            ),
            data: (students) => students.isEmpty
                ? HorusEmptyState(
                    title: t.enrollment.no_students_found,
                    icon: LucideIcons.users,
                  )
                : ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final advisee = students[index];
                      return ListTile(
                        title: Text(advisee.fullName),
                        trailing: const Icon(LucideIcons.bookOpen),
                        onTap: () => setState(() => _student = advisee),
                      );
                    },
                  ),
          );
    }

    final plan = assignedAdvisorActionPlanProvider(student.id);
    return Column(
      children: [
        Row(
          children: [
            BackButton(onPressed: () => setState(() => _student = null)),
            Expanded(
              child: Text(
                t.academic.action_plan_title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(student.fullName),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ref
              .watch(plan)
              .when(
                skipLoadingOnRefresh: false,
                loading: () => const HorusLoadingState(),
                error: (error, _) =>
                    error is AppException &&
                        error.kind == AppErrorKind.forbidden
                    ? HorusEmptyState(
                        title: t.resource_errors.forbidden,
                        icon: LucideIcons.lockKeyhole,
                      )
                    : HorusErrorState(
                        message: t.academic.error,
                        onRetry: () => ref.invalidate(plan),
                      ),
                data: (records) => records.isEmpty
                    ? HorusEmptyState(
                        title: t.academic.no_data,
                        icon: LucideIcons.route,
                      )
                    : RecordedActionPlan(
                        records: records,
                        onEditNote: (record) => showHorusDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => AdvisorPlanNoteEditor(
                            item: record,
                            scope: ref.read(authenticatedUiScopeProvider),
                          ),
                        ),
                      ),
              ),
        ),
      ],
    );
  }
}
