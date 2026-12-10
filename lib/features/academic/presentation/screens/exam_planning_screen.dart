import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/models/exam_planning_models.dart';
import 'package:horus/features/academic/data/repositories/exam_planning_repository.dart';
import 'package:horus/features/academic/presentation/providers/exam_planning_provider.dart';
import 'package:horus/features/academic/presentation/providers/exam_schedule_provider.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

part 'exam_planning_editor.dart';

String _typeLabel(PlannedExamType type) => switch (type) {
  PlannedExamType.midterm => t.course_workspace.exam_midterm,
  PlannedExamType.finalExam => t.course_workspace.exam_final,
};

String _statusLabel(ExamPlanningStatus status) => switch (status) {
  ExamPlanningStatus.draft => t.course_workspace.s2_grades.draft,
  ExamPlanningStatus.submitted => t.enrollment.pending_review,
  ExamPlanningStatus.returned => t.course_workspace.s2_grades.returned,
  ExamPlanningStatus.approved => t.enrollment.approved,
};

class ExamPlanningScreen extends ConsumerWidget {
  const ExamPlanningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final scope = ref.watch(authenticatedUiScopeProvider);
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.extracted.manage_schedules),
        leading: BackButton(onPressed: context.backToHorus),
      ),
      body: !canManageExamPlanning(auth) || scope.context == null
          ? Center(child: Text(t.resource_errors.forbidden))
          : _ExamPlanningTerms(
              key: ValueKey(scope),
              collegeId: auth.profile!.collegeId!,
            ),
    );
  }
}

class _ExamPlanningTerms extends ConsumerStatefulWidget {
  const _ExamPlanningTerms({super.key, required this.collegeId});
  final String collegeId;

  @override
  ConsumerState<_ExamPlanningTerms> createState() => _ExamPlanningTermsState();
}

class _ExamPlanningTermsState extends ConsumerState<_ExamPlanningTerms> {
  String? _termId;

  @override
  Widget build(BuildContext context) {
    return ref
        .watch(examPlanningTermsProvider)
        .when(
          loading: () => const HorusLoadingState(),
          error: (_, _) => HorusErrorState(
            message: t.enrollment.error_loading,
            onRetry: () => ref.invalidate(examPlanningTermsProvider),
          ),
          data: (terms) {
            if (terms.isEmpty) return Center(child: Text(t.academic.no_data));
            final term =
                terms.where((term) => term.id == _termId).firstOrNull ??
                terms.where((term) => term.isCurrent).firstOrNull ??
                terms.first;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey(term.id),
                  initialValue: term.id,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: t.enrollment.semester),
                  items: [
                    for (final item in terms)
                      DropdownMenuItem(
                        value: item.id,
                        child: Text(
                          t.$meta.locale.languageCode == 'ar'
                              ? item.nameAr ?? item.nameEn
                              : item.nameEn,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _termId = value),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: _ExamPlanningList(
                    key: ValueKey(term.id),
                    collegeId: widget.collegeId,
                    term: term,
                  ),
                ),
              ],
            );
          },
        );
  }
}

class _ExamPlanningList extends ConsumerStatefulWidget {
  const _ExamPlanningList({
    super.key,
    required this.collegeId,
    required this.term,
  });
  final String collegeId;
  final ExamPlanningTerm term;

  @override
  ConsumerState<_ExamPlanningList> createState() => _ExamPlanningListState();
}

class _ExamPlanningListState extends ConsumerState<_ExamPlanningList> {
  String _query = '';
  bool _busy = false;
  bool _error = false;

  ExamPlanningScope get _scope =>
      (collegeId: widget.collegeId, semesterId: widget.term.id);

  Future<void> _run(
    AuthenticatedUiScope actor,
    Future<void> Function(ExamPlanningRepository) operation,
  ) async {
    if (!mounted ||
        _busy ||
        actor != ref.read(authenticatedUiScopeProvider) ||
        !canManageExamPlanning(ref.read(authControllerProvider))) {
      return;
    }
    setState(() {
      _busy = true;
      _error = false;
    });
    try {
      await operation(ref.read(examPlanningRepositoryProvider));
    } catch (_) {
      if (mounted && actor == ref.read(authenticatedUiScopeProvider)) {
        setState(() => _error = true);
      }
    } finally {
      if (mounted && actor == ref.read(authenticatedUiScopeProvider)) {
        setState(() => _busy = false);
        ref.invalidate(examPlanningWorkspaceProvider(_scope));
        ref.invalidate(examScheduleProvider(widget.term.code));
      }
    }
  }

  Future<void> _edit(
    ExamPlanningGroup group,
    ExamPlanningWorkspace workspace,
    PlannedExamType type, [
    ExamPlanningDraft? draft,
  ]) async {
    final actor = ref.read(authenticatedUiScopeProvider);
    final values = await showDialog<_ExamEditorValues>(
      context: context,
      builder: (_) => _ExamPlanningEditor(
        term: widget.term,
        type: type,
        rooms: workspace.rooms
            .where((room) => room.fits(group.capacity))
            .toList(),
        draft: draft,
      ),
    );
    if (values == null || !mounted) return;
    await _run(
      actor,
      (repo) => repo.save(
        group: group,
        type: type,
        date: values.date,
        start: values.start,
        end: values.end,
        roomId: values.roomId,
      ),
    );
  }

  Future<void> _review(ExamPlanningDraft draft, String action) async {
    final actor = ref.read(authenticatedUiScopeProvider);
    String? comment;
    final label = switch (action) {
      'submit' => t.course_workspace.s2_grades.submit,
      'approve' => t.enrollment.approve,
      _ => t.course_workspace.s2_grades.returned,
    };
    if (action == 'return') {
      comment = await showDialog<String>(
        context: context,
        builder: (_) => const _ExamReturnComment(),
      );
      if (comment == null) return;
    } else {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(label),
          content: Text(_typeLabel(draft.type)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.shared.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.shared.confirm),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    if (!mounted) return;
    await _run(
      actor,
      (repo) => repo.review(draft, action: action, comment: comment),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(examPlanningWorkspaceProvider(_scope));
    return state.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: t.enrollment.error_loading,
        onRetry: () => ref.invalidate(examPlanningWorkspaceProvider(_scope)),
      ),
      data: (workspace) {
        final groups = workspace.groups
            .where(
              (group) => '${group.courseCode} ${group.groupName}'
                  .toLowerCase()
                  .contains(_query.toLowerCase()),
            )
            .toList(growable: false);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: t.academic.search,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
            if (_busy) const LinearProgressIndicator(),
            if (_error)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(
                  t.ui.schedule_builder.the_schedule_item_could_not_be_saved,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: groups.isEmpty
                  ? Center(child: Text(t.academic.no_data))
                  : ListView.separated(
                      itemCount: groups.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        return AppCard(
                          key: ValueKey((group.groupId, group.courseId)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                group.courseCode,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${t.academic.group_label}: ${group.groupName}',
                              ),
                              for (final type in group.missingTypes)
                                TextButton.icon(
                                  onPressed: _busy
                                      ? null
                                      : () => _edit(group, workspace, type),
                                  icon: const Icon(Icons.add),
                                  label: Text(_typeLabel(type)),
                                ),
                              for (final draft in group.drafts) ...[
                                const Divider(),
                                Text(_typeLabel(draft.type)),
                                Text(_statusLabel(draft.status)),
                                Text(
                                  MaterialLocalizations.of(
                                    context,
                                  ).formatMediumDate(draft.date),
                                ),
                                Text(
                                  '${draft.start} – ${draft.end}',
                                  textDirection: TextDirection.ltr,
                                ),
                                Text('${draft.building} · ${draft.roomName}'),
                                if (draft.published)
                                  Text(t.academic_projects.status_published),
                                if (draft.comment case final String comment)
                                  Text(comment),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    if (draft.canEdit(workspace.canApprove))
                                      OutlinedButton(
                                        onPressed: _busy
                                            ? null
                                            : () => _edit(
                                                group,
                                                workspace,
                                                draft.type,
                                                draft,
                                              ),
                                        child: Text(t.shared.edit),
                                      ),
                                    if (draft.canSubmit(workspace.canApprove))
                                      FilledButton(
                                        onPressed: _busy
                                            ? null
                                            : () => _review(draft, 'submit'),
                                        child: Text(
                                          t.course_workspace.s2_grades.submit,
                                        ),
                                      ),
                                    if (workspace.canApprove &&
                                        draft.status ==
                                            ExamPlanningStatus.submitted) ...[
                                      OutlinedButton(
                                        onPressed: _busy
                                            ? null
                                            : () => _review(draft, 'return'),
                                        child: Text(
                                          t.course_workspace.s2_grades.returned,
                                        ),
                                      ),
                                      FilledButton(
                                        onPressed: _busy
                                            ? null
                                            : () => _review(draft, 'approve'),
                                        child: Text(t.enrollment.approve),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
