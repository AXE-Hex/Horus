import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/enrollment/data/repositories/advisor_repository.dart';
import 'package:horus/features/enrollment/presentation/providers/advisor_provider.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';

class AdvisorPlanNoteEditor extends ConsumerStatefulWidget {
  const AdvisorPlanNoteEditor({
    super.key,
    required this.item,
    required this.scope,
  });

  final ActionPlanItemRecord item;
  final AuthenticatedUiScope scope;

  @override
  ConsumerState<AdvisorPlanNoteEditor> createState() =>
      _AdvisorPlanNoteEditorState();
}

class _AdvisorPlanNoteEditorState extends ConsumerState<AdvisorPlanNoteEditor> {
  late final _note = TextEditingController(text: widget.item.notes);
  bool _saving = false;
  AppErrorKind? _error;

  bool get _sameScope =>
      mounted && ref.read(authenticatedUiScopeProvider) == widget.scope;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final revision = widget.item.advisorNoteRevision;
    if (_saving ||
        revision == null ||
        !_sameScope ||
        !ref
            .read(authControllerProvider)
            .hasPermission(RolePermission.adviseStudents)) {
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await ref
          .read(advisorRepositoryProvider)
          .saveAssignedPlanNote(
            studentId: widget.item.studentId,
            itemId: widget.item.id,
            expectedRevision: revision,
            note: _note.text.trim(),
          );
      if (!mounted || !_sameScope) return;
      _refreshPlan();
      Navigator.of(context).pop();
    } on AppException catch (error) {
      if (!_sameScope) return;
      if (error.kind == AppErrorKind.conflict ||
          error.kind == AppErrorKind.forbidden ||
          error.kind == AppErrorKind.unauthorized) {
        _refreshPlan();
      }
      setState(() {
        _error = error.kind;
        _saving = false;
      });
    }
  }

  void _refreshPlan() =>
      ref.invalidate(assignedAdvisorActionPlanProvider(widget.item.studentId));

  @override
  Widget build(BuildContext context) {
    final validScope =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.adviseStudents);
    final denied =
        !validScope ||
        _error == AppErrorKind.forbidden ||
        _error == AppErrorKind.unauthorized;
    final conflict = _error == AppErrorKind.conflict;

    return HorusDialog(
      title: Text(t.enrollment.edit_plan_note),
      content: denied
          ? Text(t.resource_errors.forbidden)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.enrollment.plan_note_visibility),
                const SizedBox(height: 12),
                TextField(
                  controller: _note,
                  readOnly: _saving || conflict,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: t.enrollment.notes_optional,
                    errorText: conflict
                        ? t.resource_errors.conflict
                        : _error == null
                        ? null
                        : t.academic.error,
                    errorMaxLines: 4,
                  ),
                ),
              ],
            ),
      actions: [
        TextButton(
          onPressed: _saving && !denied
              ? null
              : () => Navigator.of(context).pop(),
          child: Text(t.shared.cancel),
        ),
        if (!denied)
          FilledButton(
            onPressed: _saving || conflict ? null : _save,
            child: Text(t.shared.save),
          ),
      ],
    );
  }
}
