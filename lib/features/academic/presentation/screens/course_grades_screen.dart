import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/models/s2_grade_workspace.dart';
import 'package:horus/features/academic/data/repositories/s2_grading_repository.dart';
import 'package:horus/features/academic/presentation/providers/s2_grading_provider.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

part 'course_grades_scope_dialog.dart';

class CourseGradesScreen extends ConsumerWidget {
  const CourseGradesScreen({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(authenticatedUiScopeProvider);
    final actor = ref.watch(authControllerProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (scope.context != null)
          ExcludeFocus(
            excluding: !actor.isReady,
            child: Offstage(
              offstage: !actor.isReady,
              child: _CourseGradesEditor(
                key: ValueKey((scope, courseId)),
                scope: scope,
                courseId: courseId,
              ),
            ),
          ),
        if (!actor.isReady) const HorusLoadingState(),
      ],
    );
  }
}

class _CourseGradesEditor extends ConsumerStatefulWidget {
  const _CourseGradesEditor({
    super.key,
    required this.scope,
    required this.courseId,
  });

  final AuthenticatedUiScope scope;
  final String courseId;

  @override
  ConsumerState<_CourseGradesEditor> createState() =>
      _CourseGradesScreenState();
}

class _CourseGradesScreenState extends ConsumerState<_CourseGradesEditor> {
  bool get _scopeIsCurrent =>
      mounted && ref.read(authenticatedUiScopeProvider) == widget.scope;

  bool get _mayMutate =>
      _scopeIsCurrent && ref.read(authControllerProvider).isReady;

  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String?> _drafts = {};
  String? _selectedAttemptId;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _cellKey(String attemptId, String componentId) =>
      '$attemptId::$componentId';

  TextEditingController _controllerFor(
    S2GradeStudent student,
    S2GradeComponent component,
  ) {
    final key = _cellKey(student.attemptId, component.id);
    return _controllers.putIfAbsent(key, () {
      final value = student.marks[component.id];
      return TextEditingController(
        text: _drafts.containsKey(key)
            ? _drafts[key] ?? ''
            : value == null
            ? ''
            : s2CentsText(value),
      );
    });
  }

  void _setDraft(
    S2GradeStudent student,
    S2GradeComponent component,
    String value,
  ) {
    _drafts[_cellKey(student.attemptId, component.id)] = value;
  }

  Future<bool> _saveMarks(
    S2GradeWorkspace workspace, {
    String? attemptId,
  }) async {
    if (!_mayMutate) return false;
    final entries = <S2GradeMarkInput>[];
    for (final student in workspace.students) {
      if (attemptId != null && student.attemptId != attemptId) continue;
      for (final component in workspace.components) {
        final key = _cellKey(student.attemptId, component.id);
        if (!_drafts.containsKey(key)) continue;
        final value = _drafts[key];
        final cents = value == null || value.trim().isEmpty
            ? null
            : s2ParseCents(value);
        if (value != null && value.trim().isNotEmpty && cents == null) {
          _showMessage(t.course_workspace.s2_grades.invalid_precision);
          return false;
        }
        if (cents != null && cents > component.maximumCents) {
          _showMessage(t.course_workspace.s2_grades.invalid_number);
          return false;
        }
        entries.add(
          S2GradeMarkInput(
            attemptId: student.attemptId,
            componentId: component.id,
            value: value,
          ),
        );
      }
    }
    if (entries.isEmpty) return true;
    if (entries.length > 500) {
      _showMessage(t.course_workspace.s2_grades.batch_too_large);
      return false;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(s2GradingRepositoryProvider)
          .saveMarkBatch(contextId: workspace.contextId, entries: entries);
      if (!_scopeIsCurrent) return false;
      for (final entry in entries) {
        final key = _cellKey(entry.attemptId, entry.componentId);
        _drafts.remove(key);
        _controllers[key]?.text = entry.value ?? '';
      }
      ref.invalidate(
        s2GradeWorkspaceProvider('${widget.courseId}|${workspace.semesterId}'),
      );
      _showMessage(t.course_workspace.s2_grades.marks_saved);
      return true;
    } on S2GradeInputException {
      _showMessage(t.course_workspace.s2_grades.invalid_precision);
      return false;
    } catch (_) {
      _showMessage(t.course_workspace.s2_grades.server_error);
      return false;
    } finally {
      if (_scopeIsCurrent) setState(() => _busy = false);
    }
  }

  Future<void> _toggleAbsence(
    S2GradeWorkspace workspace,
    S2GradeStudent student,
    S2GradeComponent component,
    bool absent,
  ) async {
    if (!_mayMutate) return;
    setState(() => _busy = true);
    try {
      final repository = ref.read(s2GradingRepositoryProvider);
      if (absent) {
        await repository.recordAbsence(
          contextId: workspace.contextId,
          attemptId: student.attemptId,
          componentId: component.id,
        );
      } else {
        await repository.clearAbsence(
          contextId: workspace.contextId,
          attemptId: student.attemptId,
          componentId: component.id,
        );
      }
      if (!_scopeIsCurrent) return;
      ref.invalidate(
        s2GradeWorkspaceProvider('${widget.courseId}|${workspace.semesterId}'),
      );
    } catch (_) {
      _showMessage(t.course_workspace.s2_grades.server_error);
    } finally {
      if (_scopeIsCurrent) setState(() => _busy = false);
    }
  }

  Future<void> _submit(S2GradeWorkspace workspace) async {
    if (!_mayMutate || _busy || !workspace.canSubmit) return;
    final copy = t.course_workspace.s2_grades;
    final confirmed = await _showGradeDialog<bool>(
      context: context,
      scope: widget.scope,
      builder: (context) => AlertDialog(
        title: Text(copy.submit),
        content: Text(copy.submit_confirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(copy.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(copy.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !_mayMutate || _busy) return;
    if (_drafts.isNotEmpty && !await _saveMarks(workspace)) return;
    if (!_mayMutate) return;
    setState(() => _busy = true);
    try {
      await ref.read(s2GradingRepositoryProvider).submit(workspace.contextId);
      if (!_scopeIsCurrent) return;
      _drafts.clear();
      ref.invalidate(
        s2GradeWorkspaceProvider('${widget.courseId}|${workspace.semesterId}'),
      );
      _showMessage(copy.submitted_ok);
    } catch (_) {
      _showMessage(copy.server_error);
    } finally {
      if (_scopeIsCurrent) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted || !_scopeIsCurrent) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _studentName(S2GradeStudent student) {
    final arabic = t.$meta.locale.languageCode == 'ar';
    return arabic && student.nameAr?.trim().isNotEmpty == true
        ? student.nameAr!
        : student.nameEn;
  }

  String _componentName(S2GradeComponent component) {
    final arabic = t.$meta.locale.languageCode == 'ar';
    return arabic ? component.labelAr : component.labelEn;
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final copy = t.course_workspace.s2_grades;
    final canTeachGrades = auth.hasPermission(RolePermission.manageGrades);
    final canBeTa = auth.hasPermission(RolePermission.manageAttendance);
    if (!canTeachGrades && !canBeTa) {
      if (auth.hasPermission(RolePermission.enrollCourses)) {
        return HorusEmptyState(
          icon: Icons.lock_outline,
          title: t.course_workspace.grades,
          subtitle: copy.future_student,
        );
      }
      return HorusEmptyState(
        icon: Icons.lock_outline,
        title: copy.permission_denied,
      );
    }
    final semester = ref.watch(currentSemesterProvider);
    return semester.when(
      loading: () => const HorusLoadingState(),
      error: (_, _) => HorusErrorState(
        message: copy.load_error,
        onRetry: () => ref.invalidate(currentSemesterProvider),
      ),
      data: (term) {
        if (term == null) {
          return HorusEmptyState(
            icon: Icons.event_busy_outlined,
            title: copy.not_configured,
          );
        }
        final key = '${widget.courseId}|${term.id}';
        final workspace = ref.watch(s2GradeWorkspaceProvider(key));
        return workspace.when(
          loading: () => const HorusLoadingState(),
          error: (error, _) => HorusErrorState(
            message: _safeError(error, copy),
            onRetry: () => ref.invalidate(s2GradeWorkspaceProvider(key)),
          ),
          data: (value) {
            if (value == null) {
              return HorusEmptyState(
                icon: Icons.grade_outlined,
                title: copy.no_context,
                subtitle: copy.intro,
              );
            }
            _syncControllers(value);
            return _workspace(context, value, copy);
          },
        );
      },
    );
  }

  void _syncControllers(S2GradeWorkspace workspace) {
    for (final student in workspace.students) {
      for (final component in workspace.components) {
        final key = _cellKey(student.attemptId, component.id);
        final controller = _controllers[key];
        if (controller == null || _drafts.containsKey(key)) continue;
        final mark = student.marks[component.id];
        final current = mark == null ? '' : s2CentsText(mark);
        if (controller.text != current) controller.text = current;
      }
    }
  }

  String _safeError(Object error, dynamic copy) {
    final source = error.toString().toLowerCase();
    if (source.contains('42501') || source.contains('permission')) {
      return copy.permission_denied as String;
    }
    return copy.load_error as String;
  }

  Widget _workspace(
    BuildContext context,
    S2GradeWorkspace workspace,
    dynamic copy,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 720) {
        return _compactWorkspace(context, workspace, copy);
      }
      return _wideWorkspace(context, workspace, copy);
    },
  );

  Widget _wideWorkspace(
    BuildContext context,
    S2GradeWorkspace workspace,
    dynamic copy,
  ) => ListView(
    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
    children: [
      _statusHeader(context, workspace, copy),
      if (workspace.isLead) _structure(context, workspace, copy),
      _preview(context, workspace, copy),
      _desktopMarks(context, workspace, copy),
      if (workspace.canSubmit)
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.icon(
            onPressed: _busy ? null : () => _submit(workspace),
            icon: const Icon(Icons.send_outlined),
            label: Text(
              workspace.workflowState == 'RETURNED'
                  ? copy.resubmit as String
                  : copy.submit as String,
            ),
          ),
        ),
    ],
  );

  Widget _compactWorkspace(
    BuildContext context,
    S2GradeWorkspace workspace,
    dynamic copy,
  ) => ListView(
    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
    children: [
      _statusHeader(context, workspace, copy),
      if (workspace.isLead) _structure(context, workspace, copy),
      _preview(context, workspace, copy),
      if (workspace.students.isEmpty)
        HorusEmptyState(icon: Icons.people_outline, title: copy.no_students)
      else ...[
        DropdownButtonFormField<String>(
          key: ValueKey(_selectedAttemptId ?? 'first'),
          initialValue:
              workspace.students.any((s) => s.attemptId == _selectedAttemptId)
              ? _selectedAttemptId
              : workspace.students.first.attemptId,
          isExpanded: true,
          decoration: InputDecoration(labelText: copy.select_student as String),
          items: [
            for (final student in workspace.students)
              DropdownMenuItem(
                value: student.attemptId,
                child: Text(
                  _studentName(student),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) => setState(() => _selectedAttemptId = value),
        ),
        const SizedBox(height: AppSpacing.md),
        _studentEditor(
          context,
          workspace,
          workspace.students.firstWhere(
            (s) => s.attemptId == _selectedAttemptId,
            orElse: () => workspace.students.first,
          ),
          copy,
        ),
        if (workspace.canSubmit)
          FilledButton.icon(
            onPressed: _busy ? null : () => _submit(workspace),
            icon: const Icon(Icons.send_outlined),
            label: Text(
              workspace.workflowState == 'RETURNED'
                  ? copy.resubmit as String
                  : copy.submit as String,
            ),
          ),
      ],
    ],
  );

  Widget _statusHeader(
    BuildContext context,
    S2GradeWorkspace workspace,
    dynamic copy,
  ) {
    final theme = Theme.of(context);
    final state = switch (workspace.workflowState) {
      'DRAFT' => copy.draft as String,
      'RETURNED' => copy.returned as String,
      'SUBMITTED' => copy.submitted as String,
      'PUBLISHED' => copy.published as String,
      _ => copy.locked as String,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.course_workspace.grades, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(copy.intro as String, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            label: '${copy.status}: $state',
            child: Chip(
              avatar: Icon(
                workspace.editable ? Icons.edit_outlined : Icons.lock_outline,
              ),
              label: Text(state),
            ),
          ),
          if (!workspace.editable)
            Text(copy.locked as String, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _structure(
    BuildContext context,
    S2GradeWorkspace workspace,
    dynamic copy,
  ) {
    final theme = Theme.of(context);
    final total = workspace.structureTotalCents;
    final color = total == 10000
        ? theme.colorScheme.tertiary
        : total < 10000
        ? theme.colorScheme.secondary
        : theme.colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(copy.structure as String, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${copy.total}: ${s2CentsText(total)} / 100.00',
                style: theme.textTheme.titleMedium?.copyWith(color: color),
              ),
            ],
          ),
          if (total != 10000)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
              child: Text(
                total < 10000
                    ? copy.incomplete as String
                    : copy.invalid as String,
                style: theme.textTheme.bodySmall?.copyWith(color: color),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          for (final component in workspace.components)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: HorusCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${_componentName(component)} · ${s2CentsText(component.maximumCents)}',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        if (workspace.editable) ...[
                          IconButton(
                            tooltip: copy.edit as String,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: _busy
                                ? null
                                : () => _editComponent(
                                    context,
                                    workspace,
                                    component,
                                    copy,
                                  ),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: copy.remove as String,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: _busy
                                ? null
                                : () => _deleteComponent(
                                    workspace,
                                    component,
                                    copy,
                                  ),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ],
                    ),
                    if (workspace.editable)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _manageTaAccess(
                                  context,
                                  workspace,
                                  component,
                                  copy,
                                ),
                          icon: const Icon(Icons.group_add_outlined),
                          label: Text(copy.manage_ta_access as String),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (workspace.editable)
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _editComponent(context, workspace, null, copy),
              icon: const Icon(Icons.add),
              label: Text(copy.add_component as String),
            ),
        ],
      ),
    );
  }

  Widget _preview(
    BuildContext context,
    S2GradeWorkspace workspace,
    dynamic copy,
  ) {
    if (!workspace.isLead || workspace.preview.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: HorusCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(copy.preview as String, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              copy.gpa_preview_notice as String,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final row in workspace.preview)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Text(
                  '${_studentName(workspace.students.firstWhere(
                    (s) => s.attemptId == row.attemptId,
                    orElse: () => S2GradeStudent(attemptId: row.attemptId, studentId: row.studentId, nameEn: row.studentId, nameAr: null, marks: const {}, finalExamAbsent: false),
                  ))} · ${row.totalCents == null ? copy.not_entered : s2CentsText(row.totalCents!)} · ${_previewStatus(row, copy)}',
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _previewStatus(S2GradePreview row, dynamic copy) =>
      switch (row.status) {
        'INCOMPLETE' => copy.incomplete as String,
        'ABS' => copy.abs_status as String,
        'RESULT_PRECEDENCE_REQUIRED' => copy.not_classified as String,
        'READY' || 'FR' => row.resultCode ?? copy.ready as String,
        _ => copy.invalid as String,
      };

  Widget _desktopMarks(
    BuildContext context,
    S2GradeWorkspace workspace,
    dynamic copy,
  ) {
    if (workspace.students.isEmpty) {
      return HorusEmptyState(
        icon: Icons.people_outline,
        title: copy.no_students as String,
      );
    }
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(copy.student_marks as String, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(copy.student as String)),
              for (final component in workspace.components)
                DataColumn(
                  label: Text(
                    '${_componentName(component)}\n${s2CentsText(component.maximumCents)}',
                  ),
                ),
              if (workspace.isLead &&
                  workspace.components.any((c) => c.kind == 'FINAL_EXAM'))
                DataColumn(label: Text(copy.absent as String)),
              DataColumn(label: Text(copy.save as String)),
            ],
            rows: [
              for (final student in workspace.students)
                DataRow(
                  cells: [
                    DataCell(
                      SizedBox(
                        width: 180,
                        child: Text(
                          _studentName(student),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    for (final component in workspace.components)
                      DataCell(
                        _markField(
                          context,
                          workspace,
                          student,
                          component,
                          copy,
                          width: 100,
                        ),
                      ),
                    if (workspace.isLead &&
                        workspace.components.any((c) => c.kind == 'FINAL_EXAM'))
                      DataCell(
                        Semantics(
                          label: '${_studentName(student)}, ${copy.absent}',
                          child: Checkbox(
                            value: student.finalExamAbsent,
                            onChanged: _busy || !workspace.editable
                                ? null
                                : (value) {
                                    final finalComponent = workspace.components
                                        .firstWhere(
                                          (c) => c.kind == 'FINAL_EXAM',
                                        );
                                    _toggleAbsence(
                                      workspace,
                                      student,
                                      finalComponent,
                                      value ?? false,
                                    );
                                  },
                          ),
                        ),
                      ),
                    DataCell(
                      IconButton(
                        tooltip: copy.save_marks as String,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: _busy || !workspace.editable
                            ? null
                            : () => _saveMarks(
                                workspace,
                                attemptId: student.attemptId,
                              ),
                        icon: const Icon(Icons.save_outlined),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.icon(
            onPressed: _busy || !workspace.editable
                ? null
                : () => _saveMarks(workspace),
            icon: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(copy.save_marks as String),
          ),
        ),
      ],
    );
  }

  Widget _studentEditor(
    BuildContext context,
    S2GradeWorkspace workspace,
    S2GradeStudent student,
    dynamic copy,
  ) => Column(
    children: [
      for (final component in workspace.components)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: HorusCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _componentName(component),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text('${copy.maximum}: ${s2CentsText(component.maximumCents)}'),
                const SizedBox(height: AppSpacing.sm),
                _markField(context, workspace, student, component, copy),
                if (workspace.isLead &&
                    component.kind == 'FINAL_EXAM' &&
                    workspace.editable)
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      student.finalExamAbsent
                          ? copy.abs_status as String
                          : copy.absent as String,
                    ),
                    value: student.finalExamAbsent,
                    onChanged: _busy
                        ? null
                        : (value) => _toggleAbsence(
                            workspace,
                            student,
                            component,
                            value,
                          ),
                  ),
              ],
            ),
          ),
        ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FilledButton.icon(
          onPressed: _busy || !workspace.editable
              ? null
              : () => _saveMarks(workspace, attemptId: student.attemptId),
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: Text(copy.save_marks as String),
        ),
      ),
    ],
  );

  Widget _markField(
    BuildContext context,
    S2GradeWorkspace workspace,
    S2GradeStudent student,
    S2GradeComponent component,
    dynamic copy, {
    double? width,
  }) {
    final controller = _controllerFor(student, component);
    final isAbsFinal =
        student.finalExamAbsent && component.kind == 'FINAL_EXAM';
    final enabled = workspace.editable && !isAbsFinal && !_busy;
    return Semantics(
      label:
          '${_studentName(student)}, ${_componentName(component)}, ${copy.maximum}: ${s2CentsText(component.maximumCents)}',
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final text = value.text.trim();
          final cents = text.isEmpty ? null : s2ParseCents(text);
          final precisionInvalid = text.isNotEmpty && cents == null;
          final boundsInvalid = cents != null && cents > component.maximumCents;
          final input = TextField(
            controller: controller,
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            textAlign: TextAlign.start,
            onChanged: (value) => _setDraft(student, component, value),
            decoration: InputDecoration(
              labelText: _componentName(component),
              hintText: copy.not_entered as String,
              suffixText: '/ ${s2CentsText(component.maximumCents)}',
              errorText: precisionInvalid
                  ? copy.invalid_precision as String
                  : boundsInvalid
                  ? copy.invalid_number as String
                  : null,
            ),
          );
          return width == null ? input : SizedBox(width: width, child: input);
        },
      ),
    );
  }

  Future<void> _editComponent(
    BuildContext context,
    S2GradeWorkspace workspace,
    S2GradeComponent? component,
    dynamic copy,
  ) async {
    final keyController = TextEditingController(text: component?.key ?? '');
    final enController = TextEditingController(text: component?.labelEn ?? '');
    final arController = TextEditingController(text: component?.labelAr ?? '');
    final maxController = TextEditingController(
      text: component == null ? '' : s2CentsText(component.maximumCents),
    );
    final orderController = TextEditingController(
      text: '${component?.displayOrder ?? workspace.components.length}',
    );
    try {
      var kind = component?.kind ?? 'STANDARD';
      final result = await _showGradeDialog<bool>(
        context: context,
        scope: widget.scope,
        builder: (context) => StatefulBuilder(
          builder: (context, dialogSetState) => AlertDialog(
            title: Text(
              component == null
                  ? copy.add_component as String
                  : copy.update_component as String,
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: keyController,
                    decoration: InputDecoration(
                      labelText: copy.component_key as String,
                    ),
                  ),
                  TextField(
                    controller: enController,
                    decoration: InputDecoration(
                      labelText: copy.component_en as String,
                    ),
                  ),
                  TextField(
                    controller: arController,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      labelText: copy.component_ar as String,
                    ),
                  ),
                  TextField(
                    controller: maxController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: copy.maximum as String,
                    ),
                  ),
                  TextField(
                    controller: orderController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: copy.order as String,
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: kind,
                    decoration: InputDecoration(labelText: copy.kind as String),
                    items: [
                      DropdownMenuItem(
                        value: 'STANDARD',
                        child: Text(copy.standard as String),
                      ),
                      DropdownMenuItem(
                        value: 'FINAL_EXAM',
                        child: Text(copy.final_exam as String),
                      ),
                    ],
                    onChanged: (value) =>
                        dialogSetState(() => kind = value ?? 'STANDARD'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(copy.cancel as String),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(copy.save as String),
              ),
            ],
          ),
        ),
      );
      if (result != true || !_mayMutate) {
        return;
      }
      final maximum = s2ParseCents(maxController.text);
      final order = int.tryParse(orderController.text);
      if (keyController.text.trim().isEmpty ||
          enController.text.trim().isEmpty ||
          arController.text.trim().isEmpty ||
          maximum == null ||
          maximum <= 0 ||
          maximum > 10000 ||
          order == null ||
          order < 0) {
        _showMessage(copy.invalid_number as String);
        return;
      }
      setState(() => _busy = true);
      try {
        final repository = ref.read(s2GradingRepositoryProvider);
        if (component == null) {
          await repository.createComponent(
            contextId: workspace.contextId,
            key: keyController.text.trim(),
            labelEn: enController.text.trim(),
            labelAr: arController.text.trim(),
            kind: kind,
            maximumCents: maximum,
            displayOrder: order,
          );
        } else {
          await repository.updateComponent(
            contextId: workspace.contextId,
            component: component,
            key: keyController.text.trim(),
            labelEn: enController.text.trim(),
            labelAr: arController.text.trim(),
            kind: kind,
            maximumCents: maximum,
            displayOrder: order,
          );
        }
        if (!_scopeIsCurrent) return;
        ref.invalidate(
          s2GradeWorkspaceProvider(
            '${widget.courseId}|${workspace.semesterId}',
          ),
        );
        _showMessage(copy.structure_saved as String);
      } catch (_) {
        _showMessage(copy.server_error as String);
      } finally {
        if (_scopeIsCurrent) setState(() => _busy = false);
      }
    } finally {
      keyController.dispose();
      enController.dispose();
      arController.dispose();
      maxController.dispose();
      orderController.dispose();
    }
  }

  Future<void> _deleteComponent(
    S2GradeWorkspace workspace,
    S2GradeComponent component,
    dynamic copy,
  ) async {
    final confirmed = await _showGradeDialog<bool>(
      context: context,
      scope: widget.scope,
      builder: (context) => AlertDialog(
        title: Text(copy.delete_component as String),
        content: Text(_componentName(component)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(copy.cancel as String),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(copy.remove as String),
          ),
        ],
      ),
    );
    if (confirmed != true || !_mayMutate) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(s2GradingRepositoryProvider)
          .deleteComponent(workspace.contextId, component.id);
      if (!_scopeIsCurrent) return;
      ref.invalidate(
        s2GradeWorkspaceProvider('${widget.courseId}|${workspace.semesterId}'),
      );
    } catch (_) {
      _showMessage(copy.server_error as String);
    } finally {
      if (_scopeIsCurrent) setState(() => _busy = false);
    }
  }

  Future<void> _manageTaAccess(
    BuildContext context,
    S2GradeWorkspace workspace,
    S2GradeComponent component,
    dynamic copy,
  ) async {
    final selected = component.taGrants.map((grant) => grant.taId).toSet();
    final result = await _showGradeDialog<Set<String>>(
      context: context,
      scope: widget.scope,
      builder: (context) => StatefulBuilder(
        builder: (context, dialogSetState) => AlertDialog(
          title: Text(copy.manage_ta_access as String),
          content: SizedBox(
            width: 480,
            child: workspace.taAssignments.isEmpty
                ? Text(copy.no_assigned_tas as String)
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final ta in workspace.taAssignments)
                          CheckboxListTile(
                            value: selected.contains(ta.taId),
                            title: Text(_taName(ta)),
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (checked) => dialogSetState(() {
                              if (checked == true) {
                                selected.add(ta.taId);
                              } else {
                                selected.remove(ta.taId);
                              }
                            }),
                          ),
                      ],
                    ),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(copy.cancel as String),
            ),
            FilledButton(
              onPressed: workspace.taAssignments.isEmpty
                  ? null
                  : () => Navigator.pop(context, Set<String>.from(selected)),
              child: Text(copy.save as String),
            ),
          ],
        ),
      ),
    );
    if (result == null || !_mayMutate) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(s2GradingRepositoryProvider)
          .setComponentTaGrants(
            contextId: workspace.contextId,
            componentId: component.id,
            taIds: result.toList(growable: false),
          );
      if (!_scopeIsCurrent) return;
      ref.invalidate(
        s2GradeWorkspaceProvider('${widget.courseId}|${workspace.semesterId}'),
      );
      _showMessage(copy.ta_access_saved as String);
    } catch (_) {
      _showMessage(copy.server_error as String);
    } finally {
      if (_scopeIsCurrent) setState(() => _busy = false);
    }
  }

  String _taName(S2GradeTaAssignment ta) {
    final arabic = t.$meta.locale.languageCode == 'ar';
    return arabic && ta.nameAr?.trim().isNotEmpty == true
        ? ta.nameAr!
        : ta.nameEn;
  }
}
