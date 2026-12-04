import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/data/repositories/academic_project_repository.dart';
import 'package:horus/features/academic/domain/academic_project.dart';
import 'package:horus/features/academic/presentation/providers/academic_project_provider.dart';
import 'package:horus/features/academic/presentation/widgets/projects/project_ui.dart';

class ProjectSubmissionPanel extends ConsumerStatefulWidget {
  const ProjectSubmissionPanel({
    super.key,
    required this.identity,
    required this.project,
    required this.team,
    required this.onChanged,
  });
  final AuthenticatedUiScope identity;
  final AcademicProject project;
  final ProjectTeam team;
  final VoidCallback onChanged;

  @override
  ConsumerState<ProjectSubmissionPanel> createState() =>
      _ProjectSubmissionPanelState();
}

class _ProjectSubmissionPanelState
    extends ConsumerState<ProjectSubmissionPanel> {
  bool _busy = false;
  AcademicProjectSubmissionScope get _scope =>
      (identity: widget.identity, teamId: widget.team.id);
  bool get _current => mounted && apScopeReady(ref, widget.identity);

  Future<void> _run(Future<void> Function() task) async {
    if (!_current || _busy) return;
    setState(() => _busy = true);
    try {
      await task();
      if (!_current) return;
      ref.invalidate(academicProjectSubmissionsProvider(_scope));
      widget.onChanged();
    } catch (error) {
      if (mounted && _current) apMessage(context, apError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit(ProjectSubmission? previous) async {
    if (!_current) return;
    final result = await showDialog<Map<String, String>>(
      context: context,
      useRootNavigator: false,
      builder: (_) => _ProjectAnswersDialog(
        identity: widget.identity,
        deliverables: widget.project.deliverables,
        previous: previous,
      ),
    );
    if (result == null || !_current) return;
    await _run(() async {
      await ref
          .read(academicProjectRepositoryProvider)
          .submit(widget.team.id, result);
    });
  }

  Future<void> _review(ProjectSubmission submission) async {
    if (!_current) return;
    final result =
        await showDialog<({Map<String, double> scores, String feedback})>(
          context: context,
          useRootNavigator: false,
          builder: (_) => _ProjectReviewDialog(
            identity: widget.identity,
            rubric: widget.project.rubric,
            submission: submission,
          ),
        );
    if (result == null || !_current) return;
    await _run(
      () => ref
          .read(academicProjectRepositoryProvider)
          .review(submission.id, result.scores, result.feedback),
    );
  }

  @override
  Widget build(BuildContext context) {
    final values = ref.watch(academicProjectSubmissionsProvider(_scope));
    final project = widget.project;
    final canSubmit =
        widget.team.leaderId == widget.identity.userId &&
        project.lifecycle == 'published' &&
        project.serverNow.isBefore(project.submissionDeadline);
    final requiredFile = project.deliverables.any(
      (item) => item.kind == 'file' && item.required,
    );
    final max = project.rubric.fold<double>(
      0,
      (sum, item) => sum + item.points,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(
          apText('submissions'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        values.when(
          skipLoadingOnRefresh: true,
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (items.isEmpty) Text(apText('no_submissions')),
              if (canSubmit)
                if (requiredFile)
                  Text(apText('file_not_available'))
                else
                  FilledButton.icon(
                    onPressed: _busy ? null : () => _submit(items.firstOrNull),
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      apText(items.isEmpty ? 'submit' : 'submit_revision'),
                    ),
                  ),
              for (final item in items)
                Card(
                  child: ExpansionTile(
                    title: Text('${apText('version')} ${item.version}'),
                    subtitle: Text(apDate(context, item.submittedAt)),
                    childrenPadding: const EdgeInsets.all(
                      AppSpacing.cardPadding,
                    ),
                    children: [
                      for (final answer in item.answers.entries)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            project.deliverables
                                    .where((d) => d.id == answer.key)
                                    .firstOrNull
                                    ?.title ??
                                answer.key,
                          ),
                          subtitle: SelectableText(answer.value),
                        ),
                      if (item.grade != null)
                        Text('${apText('grade')}: ${item.grade}/$max'),
                      if (item.feedback != null) SelectableText(item.feedback!),
                      if (project.canManage && project.lifecycle != 'cancelled')
                        OutlinedButton.icon(
                          onPressed: _busy ? null : () => _review(item),
                          icon: const Icon(Icons.fact_check_outlined),
                          label: Text(apText('review')),
                        ),
                    ],
                  ),
                ),
            ],
          ),
          loading: () => const Padding(
            padding: EdgeInsets.all(8),
            child: LinearProgressIndicator(),
          ),
          error: (error, _) => Row(
            children: [
              Expanded(child: Text(apError(error))),
              TextButton(
                onPressed: () =>
                    ref.invalidate(academicProjectSubmissionsProvider(_scope)),
                child: Text(t.shared.retry),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProjectAnswersDialog extends ConsumerStatefulWidget {
  const _ProjectAnswersDialog({
    required this.identity,
    required this.deliverables,
    this.previous,
  });
  final AuthenticatedUiScope identity;
  final List<ProjectDeliverable> deliverables;
  final ProjectSubmission? previous;
  @override
  ConsumerState<_ProjectAnswersDialog> createState() =>
      _ProjectAnswersDialogState();
}

class _ProjectAnswersDialogState extends ConsumerState<_ProjectAnswersDialog> {
  final _form = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    for (final item in widget.deliverables.where(
      (item) => item.kind != 'file',
    )) {
      _controllers[item.id] = TextEditingController(
        text: widget.previous?.answers[item.id],
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final identity = ref.watch(authenticatedUiScopeProvider);
    final ready = ref.watch(
      authControllerProvider.select((actor) => actor.isReady),
    );
    if (identity != widget.identity || !ready) return const SizedBox.shrink();
    return AlertDialog(
      title: Text(apText('submit')),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in widget.deliverables.where(
                  (item) => item.kind != 'file',
                ))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: _controllers[item.id],
                      maxLines: item.kind == 'text' ? 4 : 1,
                      keyboardType: item.kind == 'link'
                          ? TextInputType.url
                          : TextInputType.multiline,
                      decoration: InputDecoration(
                        labelText: item.title,
                        helperText: apText(
                          item.required ? 'required_field' : 'optional',
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final answer = value?.trim() ?? '';
                        if (answer.isEmpty) {
                          return item.required
                              ? apText('required_field')
                              : null;
                        }
                        if (item.kind == 'link') {
                          final uri = Uri.tryParse(answer);
                          if (uri == null ||
                              uri.scheme != 'https' ||
                              uri.host.isEmpty) {
                            return apText('https_required');
                          }
                        }
                        return null;
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.common.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate() ||
                !apScopeReady(ref, widget.identity)) {
              return;
            }
            Navigator.pop(context, <String, String>{
              for (final entry in _controllers.entries)
                if (entry.value.text.trim().isNotEmpty)
                  entry.key: entry.value.text.trim(),
            });
          },
          child: Text(t.common.confirm),
        ),
      ],
    );
  }
}

class _ProjectReviewDialog extends ConsumerStatefulWidget {
  const _ProjectReviewDialog({
    required this.identity,
    required this.rubric,
    required this.submission,
  });
  final AuthenticatedUiScope identity;
  final List<ProjectRubricItem> rubric;
  final ProjectSubmission submission;
  @override
  ConsumerState<_ProjectReviewDialog> createState() =>
      _ProjectReviewDialogState();
}

class _ProjectReviewDialogState extends ConsumerState<_ProjectReviewDialog> {
  final _form = GlobalKey<FormState>();
  final _scores = <String, TextEditingController>{};
  late final TextEditingController _feedback;

  @override
  void initState() {
    super.initState();
    _feedback = TextEditingController(text: widget.submission.feedback);
    for (final item in widget.rubric) {
      _scores[item.id] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _feedback.dispose();
    for (final controller in _scores.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final identity = ref.watch(authenticatedUiScopeProvider);
    final ready = ref.watch(
      authControllerProvider.select((actor) => actor.isReady),
    );
    if (identity != widget.identity || !ready) return const SizedBox.shrink();
    return AlertDialog(
      title: Text(apText('review')),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in widget.rubric)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: _scores[item.id],
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: item.title,
                        helperText: '0–${item.points}',
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final score = double.tryParse(value ?? '');
                        return score == null ||
                                !score.isFinite ||
                                score < 0 ||
                                score > item.points
                            ? apText('invalid_score')
                            : null;
                      },
                    ),
                  ),
                TextFormField(
                  controller: _feedback,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: apText('feedback'),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.common.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate() ||
                !apScopeReady(ref, widget.identity)) {
              return;
            }
            Navigator.pop(context, (
              scores: <String, double>{
                for (final entry in _scores.entries)
                  entry.key: double.parse(entry.value.text),
              },
              feedback: _feedback.text.trim(),
            ));
          },
          child: Text(t.common.save),
        ),
      ],
    );
  }
}
