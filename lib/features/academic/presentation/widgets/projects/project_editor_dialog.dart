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

class ProjectEditorDialog extends ConsumerStatefulWidget {
  const ProjectEditorDialog({
    super.key,
    required this.scope,
    required this.options,
    this.project,
  });
  final AcademicProjectScope scope;
  final ProjectCreationOptions options;
  final AcademicProject? project;

  @override
  ConsumerState<ProjectEditorDialog> createState() =>
      _ProjectEditorDialogState();
}

class _DeliveryInput {
  _DeliveryInput(
    this.id, {
    String title = '',
    this.kind = 'text',
    this.required = true,
    this.fileConstraints,
  }) : title = TextEditingController(text: title);
  final String id;
  final TextEditingController title;
  String kind;
  bool required;
  final ProjectFileConstraints? fileConstraints;
  void dispose() => title.dispose();
}

class _RubricInput {
  _RubricInput(this.id, {String title = '', String points = '10'})
    : title = TextEditingController(text: title),
      points = TextEditingController(text: points);
  final String id;
  final TextEditingController title, points;
  void dispose() {
    title.dispose();
    points.dispose();
  }
}

class _ProjectEditorDialogState extends ConsumerState<ProjectEditorDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _titleEn,
      _titleAr,
      _description,
      _requirements,
      _minimum,
      _maximum;
  late AcademicProjectKind _kind;
  late ProjectTeamScope _scope;
  late int _level;
  String? _department, _course, _program;
  late DateTime _opens, _teamDeadline, _submissionDeadline;
  final List<_DeliveryInput> _deliverables = [];
  final List<_RubricInput> _rubric = [];
  int _sequence = 0;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _titleEn = TextEditingController(text: p?.titleEn);
    _titleAr = TextEditingController(text: p?.titleAr);
    _description = TextEditingController(text: p?.description);
    _requirements = TextEditingController(text: p?.requirements);
    _minimum = TextEditingController(text: '${p?.minMembers ?? 1}');
    _maximum = TextEditingController(text: '${p?.maxMembers ?? 5}');
    _kind =
        p?.kind ??
        (widget.options.departments.isEmpty
            ? AcademicProjectKind.course
            : AcademicProjectKind.specialization);
    _scope = p?.scope ?? ProjectTeamScope.sameSection;
    _level = p?.studyLevel ?? widget.options.studyLevels.firstOrNull ?? 1;
    _department = p?.departmentId ?? widget.options.departments.firstOrNull?.id;
    _course = p?.courseId ?? widget.options.courses.firstOrNull?.id;
    _program = p?.programId;
    _opens = p?.opensAt.toLocal() ?? DateTime.now();
    _teamDeadline =
        p?.teamDeadline.toLocal() ?? _opens.add(const Duration(days: 7));
    _submissionDeadline =
        p?.submissionDeadline.toLocal() ?? _opens.add(const Duration(days: 14));
    for (final item in p?.deliverables ?? const <ProjectDeliverable>[]) {
      _deliverables.add(
        _DeliveryInput(
          item.id,
          title: item.title,
          kind: item.kind,
          required: item.required,
          fileConstraints: item.fileConstraints,
        ),
      );
    }
    for (final item in p?.rubric ?? const <ProjectRubricItem>[]) {
      _rubric.add(
        _RubricInput(item.id, title: item.title, points: '${item.points}'),
      );
    }
    _sequence = 100;
  }

  @override
  void dispose() {
    for (final controller in [
      _titleEn,
      _titleAr,
      _description,
      _requirements,
      _minimum,
      _maximum,
    ]) {
      controller.dispose();
    }
    for (final item in _deliverables) {
      item.dispose();
    }
    for (final item in _rubric) {
      item.dispose();
    }
    super.dispose();
  }

  String? get _effectiveDepartment => _kind == AcademicProjectKind.course
      ? widget.options.courses
            .where((item) => item.id == _course)
            .firstOrNull
            ?.departmentId
      : _department;

  List<ProjectOption> get _programs => widget.options.programs
      .where(
        (item) =>
            _kind == AcademicProjectKind.course ||
            item.departmentId == _effectiveDepartment,
      )
      .toList();

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? apText('required_field') : null;

  Future<void> _chooseDate(DateTime current, ValueChanged<DateTime> set) async {
    final now = DateTime.now();
    final first = DateTime(now.year - 1);
    final last = DateTime(now.year + 5);
    final initial = current.isBefore(first) || current.isAfter(last)
        ? now
        : current;
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;
    setState(
      () => set(DateTime(day.year, day.month, day.day, time.hour, time.minute)),
    );
  }

  Future<void> _save() async {
    if (_saving || !apScopeReady(ref, widget.scope.identity)) return;
    if (!_form.currentState!.validate()) return;
    final min = int.tryParse(_minimum.text);
    final max = int.tryParse(_maximum.text);
    final dep = _effectiveDepartment;
    if (min == null ||
        max == null ||
        min < 1 ||
        max < min ||
        max > 50 ||
        dep == null ||
        (_kind == AcademicProjectKind.course && _course == null) ||
        !_opens.isBefore(_teamDeadline) ||
        _teamDeadline.isAfter(_submissionDeadline)) {
      setState(() => _error = apText('invalid_configuration'));
      return;
    }
    final items = _deliverables
        .map(
          (item) => ProjectDeliverable(
            id: item.id,
            title: item.title.text.trim(),
            kind: item.kind,
            required: item.required,
            fileConstraints: item.kind == 'file' ? item.fileConstraints : null,
          ),
        )
        .toList();
    final rubric = _rubric
        .map(
          (item) => ProjectRubricItem(
            id: item.id,
            title: item.title.text.trim(),
            points: double.parse(item.points.text),
          ),
        )
        .toList();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(academicProjectRepositoryProvider)
          .save(
            ProjectDraft(
              id: widget.project?.id,
              departmentId: dep,
              semesterId: widget.scope.semesterId,
              courseId: _kind == AcademicProjectKind.course ? _course : null,
              programId: _programs.any((item) => item.id == _program)
                  ? _program
                  : null,
              studyLevel: _level,
              kind: _kind,
              titleEn: _titleEn.text,
              titleAr: _titleAr.text,
              description: _description.text,
              scope: _scope,
              minMembers: min,
              maxMembers: max,
              requirements: _requirements.text,
              deliverables: items,
              rubric: rubric,
              opensAt: _opens,
              teamDeadline: _teamDeadline,
              submissionDeadline: _submissionDeadline,
            ),
          );
      if (!mounted || !apScopeReady(ref, widget.scope.identity)) return;
      ref.invalidate(academicProjectsProvider(widget.scope));
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = apError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String key, {
    bool required = false,
    int lines = 1,
    bool number = false,
  }) => TextFormField(
    controller: controller,
    maxLines: lines,
    keyboardType: number
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    decoration: InputDecoration(
      labelText: apText(key),
      border: const OutlineInputBorder(),
    ),
    validator: required ? _required : null,
  );

  Widget _date(String key, DateTime value, ValueChanged<DateTime> set) =>
      OutlinedButton.icon(
        icon: const Icon(Icons.calendar_today_outlined),
        onPressed: () => _chooseDate(value, set),
        label: Text('${apText(key)}: ${apDate(context, value)}'),
      );

  @override
  Widget build(BuildContext context) {
    final identity = ref.watch(authenticatedUiScopeProvider);
    final ready = ref.watch(
      authControllerProvider.select((actor) => actor.isReady),
    );
    if (identity != widget.scope.identity || !ready) {
      return const SizedBox.shrink();
    }
    final options = widget.options;
    final selectedCourse = options.courses.any((item) => item.id == _course)
        ? _course
        : null;
    final selectedDepartment =
        options.departments.any((item) => item.id == _department)
        ? _department
        : null;
    final program = _programs.any((item) => item.id == _program)
        ? _program
        : '';
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      apText(
                        widget.project == null ? 'new_project' : 'edit_project',
                      ),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    tooltip: t.common.close,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _field(_titleEn, 'title_en', required: true),
                        const SizedBox(height: 12),
                        _field(_titleAr, 'title_ar', required: true),
                        const SizedBox(height: 12),
                        _field(_description, 'description', lines: 3),
                        const SizedBox(height: 12),
                        ProjectPanel(
                          title: apText('academic_scope'),
                          children: [
                            DropdownButtonFormField<AcademicProjectKind>(
                              initialValue: _kind,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: apText('project_kind'),
                              ),
                              items: [
                                for (final kind in AcademicProjectKind.values)
                                  if (kind == AcademicProjectKind.course
                                      ? options.courses.isNotEmpty
                                      : options.departments.isNotEmpty)
                                    DropdownMenuItem(
                                      value: kind,
                                      child: Text(apText('kind_${kind.name}')),
                                    ),
                              ],
                              onChanged: (value) => setState(() {
                                _kind = value!;
                                _program = null;
                              }),
                            ),
                            if (_kind == AcademicProjectKind.course)
                              DropdownButtonFormField<String>(
                                key: const ValueKey('project-course'),
                                initialValue: selectedCourse,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: apText('course'),
                                ),
                                items: [
                                  for (final item in options.courses)
                                    DropdownMenuItem(
                                      value: item.id,
                                      child: Text(
                                        item.label(apArabic),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                validator: _required,
                                onChanged: (value) =>
                                    setState(() => _course = value),
                              )
                            else
                              DropdownButtonFormField<String>(
                                key: const ValueKey('project-department'),
                                initialValue: selectedDepartment,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: apText('department'),
                                ),
                                items: [
                                  for (final item in options.departments)
                                    DropdownMenuItem(
                                      value: item.id,
                                      child: Text(
                                        item.label(apArabic),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                validator: _required,
                                onChanged: (value) => setState(() {
                                  _department = value;
                                  _program = null;
                                }),
                              ),
                            DropdownButtonFormField<String>(
                              key: ValueKey((
                                _kind,
                                _effectiveDepartment,
                                program,
                              )),
                              initialValue: program,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: apText('program'),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: '',
                                  child: Text(apText('all_programs')),
                                ),
                                for (final item in _programs)
                                  DropdownMenuItem(
                                    value: item.id,
                                    child: Text(
                                      item.label(apArabic),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                              onChanged: (value) => setState(
                                () => _program = value == '' ? null : value,
                              ),
                            ),
                            DropdownButtonFormField<int>(
                              initialValue: _level,
                              decoration: InputDecoration(
                                labelText: apText('study_level'),
                              ),
                              items: [
                                for (final level in options.studyLevels)
                                  DropdownMenuItem(
                                    value: level,
                                    child: Text('$level'),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _level = value!),
                            ),
                          ],
                        ),
                        ProjectPanel(
                          title: apText('team_rules'),
                          children: [
                            DropdownButtonFormField<ProjectTeamScope>(
                              initialValue: _scope,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: apText('team_scope'),
                              ),
                              items: [
                                for (final scope in ProjectTeamScope.values)
                                  DropdownMenuItem(
                                    value: scope,
                                    child: Text(apText(scope.wire)),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _scope = value!),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _field(
                                    _minimum,
                                    'min_members',
                                    required: true,
                                    number: true,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _field(
                                    _maximum,
                                    'max_members',
                                    required: true,
                                    number: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        ProjectPanel(
                          title: apText('deadlines'),
                          children: [
                            _date(
                              'opens_at',
                              _opens,
                              (value) => _opens = value,
                            ),
                            _date(
                              'team_deadline',
                              _teamDeadline,
                              (value) => _teamDeadline = value,
                            ),
                            _date(
                              'submission_deadline',
                              _submissionDeadline,
                              (value) => _submissionDeadline = value,
                            ),
                          ],
                        ),
                        _field(_requirements, 'requirements', lines: 5),
                        ProjectPanel(
                          title: apText('deliverables'),
                          children: [
                            for (final item in _deliverables)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  key: ValueKey(item.id),
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _field(
                                            item.title,
                                            'deliverable_title',
                                            required: true,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: apText('remove'),
                                          icon: const Icon(
                                            Icons.delete_outline,
                                          ),
                                          onPressed: () => setState(() {
                                            _deliverables.remove(item);
                                            item.dispose();
                                          }),
                                        ),
                                      ],
                                    ),
                                    DropdownButtonFormField<String>(
                                      initialValue: item.kind,
                                      isExpanded: true,
                                      decoration: InputDecoration(
                                        labelText: apText('deliverable_type'),
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: 'text',
                                          child: Text(apText('type_text')),
                                        ),
                                        DropdownMenuItem(
                                          value: 'link',
                                          child: Text(apText('type_link')),
                                        ),
                                        if (item.kind == 'file')
                                          DropdownMenuItem(
                                            value: 'file',
                                            child: Text(apText('type_file')),
                                          ),
                                      ],
                                      onChanged: (value) =>
                                          setState(() => item.kind = value!),
                                    ),
                                    CheckboxListTile(
                                      contentPadding: EdgeInsets.zero,
                                      value: item.required,
                                      title: Text(apText('required_field')),
                                      onChanged: (value) => setState(
                                        () => item.required = value!,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            TextButton.icon(
                              onPressed: _deliverables.length >= 30
                                  ? null
                                  : () => setState(
                                      () => _deliverables.add(
                                        _DeliveryInput(
                                          'deliverable_${++_sequence}',
                                        ),
                                      ),
                                    ),
                              icon: const Icon(Icons.add),
                              label: Text(apText('add_deliverable')),
                            ),
                          ],
                        ),
                        ProjectPanel(
                          title: apText('rubric'),
                          children: [
                            for (final item in _rubric)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  key: ValueKey(item.id),
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _field(
                                            item.title,
                                            'criterion',
                                            required: true,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: apText('remove'),
                                          icon: const Icon(
                                            Icons.delete_outline,
                                          ),
                                          onPressed: () => setState(() {
                                            _rubric.remove(item);
                                            item.dispose();
                                          }),
                                        ),
                                      ],
                                    ),
                                    TextFormField(
                                      controller: item.points,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      decoration: InputDecoration(
                                        labelText: apText('points'),
                                      ),
                                      validator: (value) {
                                        final score = double.tryParse(
                                          value ?? '',
                                        );
                                        return score == null ||
                                                !score.isFinite ||
                                                score <= 0 ||
                                                score > 10000
                                            ? apText('invalid_configuration')
                                            : null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            TextButton.icon(
                              onPressed: _rubric.length >= 30
                                  ? null
                                  : () => setState(
                                      () => _rubric.add(
                                        _RubricInput(
                                          'criterion_${++_sequence}',
                                        ),
                                      ),
                                    ),
                              icon: const Icon(Icons.add),
                              label: Text(apText('add_criterion')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(apText('save_draft')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
