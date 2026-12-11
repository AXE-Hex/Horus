import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';
import 'package:horus/features/academic/data/repositories/course_material_audience_repository.dart';
import 'package:horus/features/academic/domain/course_material_audience.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

typedef _ChoiceQuery = ({
  String courseId,
  CourseMaterialAudience audience,
  String search,
  int offset,
  AuthenticatedUiScope scope,
});

final _recipientChoices = FutureProvider.autoDispose
    .family<List<CourseMaterialAudienceChoice>, _ChoiceQuery>((
      ref,
      request,
    ) async {
      if (ref.watch(authenticatedUiScopeProvider) != request.scope ||
          !ref
              .watch(authControllerProvider)
              .hasPermission(RolePermission.uploadMaterials)) {
        return const [];
      }
      final choices = await ref
          .watch(courseMaterialAudienceRepositoryProvider)
          .listChoices(
            courseId: request.courseId,
            audience: request.audience,
            search: request.search,
            offset: request.offset,
          );
      return ref.mounted &&
              ref.read(authenticatedUiScopeProvider) == request.scope
          ? choices
          : const [];
    }, retry: (_, _) => null);

final _multipleStudentAudience = FutureProvider.autoDispose
    .family<bool, ({String courseId, AuthenticatedUiScope scope})>((
      ref,
      request,
    ) async {
      if (ref.watch(authenticatedUiScopeProvider) != request.scope) {
        return false;
      }
      final supported = await ref
          .watch(courseMaterialAudienceRepositoryProvider)
          .canCreateForStudents(courseId: request.courseId);
      return supported &&
          ref.mounted &&
          ref.read(authenticatedUiScopeProvider) == request.scope;
    }, retry: (_, _) => null);

class CourseMaterialFolderForm extends ConsumerStatefulWidget {
  const CourseMaterialFolderForm({
    super.key,
    required this.courseId,
    required this.parentId,
    required this.scope,
    this.legacyFolder,
    this.editingFolder,
  }) : assert(
         legacyFolder == null || (parentId == null && editingFolder == null),
       );

  final String courseId;
  final String? parentId;
  final AuthenticatedUiScope scope;
  final CourseMaterialFolder? legacyFolder;
  final CourseMaterialFolder? editingFolder;

  @override
  ConsumerState<CourseMaterialFolderForm> createState() =>
      _CourseMaterialFolderFormState();
}

class _CourseMaterialFolderFormState
    extends ConsumerState<CourseMaterialFolderForm> {
  final _searchInput = TextEditingController();
  String _name = '';
  String _search = '';
  CourseMaterialAudience? _audience;
  final _recipients = <CourseMaterialAudienceChoice>[];
  int _offset = 0;
  bool _saving = false;
  bool _failed = false;

  bool get _inherited => widget.parentId != null;
  bool get _requiresSubject =>
      _audience != null && _audience != CourseMaterialAudience.course;
  bool get _canSelectMultipleStudents =>
      !_inherited &&
      widget.legacyFolder == null &&
      _audience == CourseMaterialAudience.student;
  bool get _valid {
    if (widget.editingFolder case final folder?) {
      return _name.isNotEmpty && _name != folder.name;
    }
    return (widget.legacyFolder != null || _name.isNotEmpty) &&
        (_inherited ||
            (_audience != null &&
                (!_requiresSubject || _recipients.isNotEmpty)));
  }

  bool get _current =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      ref
          .read(authControllerProvider)
          .hasPermission(RolePermission.uploadMaterials);

  @override
  void initState() {
    super.initState();
    _name = widget.editingFolder?.name ?? '';
  }

  @override
  void dispose() {
    _searchInput.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_valid || !_current) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      final legacy = widget.legacyFolder;
      if (widget.editingFolder case final folder?) {
        await ref
            .read(academicDraftFolderRepositoryProvider)
            .renameFolder(
              courseId: widget.courseId,
              folder: folder,
              newName: _name,
            );
      } else if (legacy != null) {
        await ref
            .read(courseMaterialAudienceRepositoryProvider)
            .assignLegacyAudience(
              courseId: widget.courseId,
              folderId: legacy.id,
              audience: _audience!,
              subjectId: _recipients.singleOrNull?.id,
            );
      } else if (_recipients.length > 1) {
        await ref
            .read(courseMaterialAudienceRepositoryProvider)
            .createFolderForStudents(
              courseId: widget.courseId,
              name: _name,
              studentIds: _recipients.map((recipient) => recipient.id).toList(),
            );
      } else {
        await ref
            .read(courseMaterialAudienceRepositoryProvider)
            .createFolder(
              courseId: widget.courseId,
              parentId: widget.parentId,
              name: _name,
              audience: _inherited ? null : _audience,
              subjectId: _inherited ? null : _recipients.singleOrNull?.id,
            );
      }
      if (mounted && _current) Navigator.of(context).pop(true);
    } on AppException {
      if (_current) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _submitSearch() {
    setState(() {
      _search = _searchInput.text.trim();
      _offset = 0;
    });
  }

  String _audienceLabel(CourseMaterialAudience choice) => switch (choice) {
    CourseMaterialAudience.course =>
      t.course_workspace.material_audience_course,
    CourseMaterialAudience.section =>
      t.course_workspace.material_choose_section,
    CourseMaterialAudience.group => t.course_workspace.material_choose_group,
    CourseMaterialAudience.student =>
      t.course_workspace.material_choose_student,
  };

  @override
  Widget build(BuildContext context) {
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == widget.scope &&
        ref
            .watch(authControllerProvider)
            .hasPermission(RolePermission.uploadMaterials);
    final legacy = widget.legacyFolder;
    final editing = widget.editingFolder;
    final actionLabel = editing != null
        ? t.course_workspace.rename_draft
        : legacy != null
        ? t.course_workspace.material_assign_audience
        : t.course_workspace.new_folder;
    final allowsMultiple =
        allowed &&
        _canSelectMultipleStudents &&
        ref
                .watch(
                  _multipleStudentAudience((
                    courseId: widget.courseId,
                    scope: widget.scope,
                  )),
                )
                .asData
                ?.value ==
            true;
    return PopScope(
      canPop: !_saving,
      child: HorusPageScaffold(
        maxContentWidth: AppLayout.formWidth,
        appBar: AppBar(
          title: Text(actionLabel),
          automaticallyImplyLeading: false,
          leading: _saving ? null : const BackButton(),
        ),
        body: allowed
            ? Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        if (legacy != null) ...[
                          Text(
                            legacy.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            t.course_workspace.material_legacy_audience_note,
                          ),
                        ] else
                          TextFormField(
                            initialValue: editing?.name,
                            enabled: !_saving,
                            autofocus: true,
                            maxLength: 120,
                            decoration: InputDecoration(
                              labelText: t.course_workspace.folder_name,
                            ),
                            onChanged: (value) =>
                                setState(() => _name = value.trim()),
                            onFieldSubmitted: (_) => _submit(),
                          ),
                        const SizedBox(height: AppSpacing.sm),
                        if (editing == null && _inherited)
                          Text(t.course_workspace.material_inherited_audience)
                        else if (editing == null)
                          DropdownButtonFormField<CourseMaterialAudience>(
                            isExpanded: true,
                            isDense: false,
                            itemHeight: null,
                            initialValue: _audience,
                            decoration: InputDecoration(
                              labelText: t.course_workspace.material_audience,
                            ),
                            items: [
                              for (final choice
                                  in CourseMaterialAudience.values)
                                DropdownMenuItem(
                                  value: choice,
                                  child: Text(_audienceLabel(choice)),
                                ),
                            ],
                            onChanged: _saving
                                ? null
                                : (choice) => setState(() {
                                    _audience = choice;
                                    _searchInput.clear();
                                    _search = '';
                                    _recipients.clear();
                                    _offset = 0;
                                  }),
                          ),
                        if (!_inherited && _requiresSubject) ...[
                          const SizedBox(height: AppSpacing.md),
                          if (_recipients.isNotEmpty) ...[
                            if (allowsMultiple)
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  t.course_workspace
                                      .material_selected_recipients(
                                        count: _recipients.length.toString(),
                                      ),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  for (final recipient in _recipients)
                                    InputChip(
                                      label: Text(recipient.label),
                                      deleteButtonTooltipMessage: t
                                          .course_workspace
                                          .material_clear_recipient,
                                      onDeleted: _saving
                                          ? null
                                          : () => setState(
                                              () =>
                                                  _recipients.remove(recipient),
                                            ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                          TextField(
                            enabled: !_saving,
                            controller: _searchInput,
                            maxLength: 120,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              labelText:
                                  t.course_workspace.material_recipient_search,
                              suffixIcon: IconButton(
                                onPressed: _saving ? null : _submitSearch,
                                tooltip: t
                                    .course_workspace
                                    .material_recipient_search,
                                icon: const Icon(Icons.search),
                              ),
                            ),
                            onSubmitted: (_) => _submitSearch(),
                          ),
                          _choices(allowsMultiple),
                        ],
                      ],
                    ),
                  ),
                  if (_saving) const LinearProgressIndicator(),
                  if (_failed)
                    Text(
                      legacy == null && editing == null
                          ? t.course_workspace.folder_save_failed
                          : t.course_workspace.file_action_failed,
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton(
                      onPressed: _valid && !_saving ? _submit : null,
                      child: Text(actionLabel),
                    ),
                  ),
                ],
              )
            : Center(child: Text(t.resource_errors.forbidden)),
      ),
    );
  }

  Widget _choices(bool allowsMultiple) {
    final audience = _audience!;
    final selectedIds = _recipients.map((recipient) => recipient.id).toSet();
    final request = _recipientChoices((
      courseId: widget.courseId,
      audience: audience,
      search: _search,
      offset: _offset,
      scope: widget.scope,
    ));
    return ref
        .watch(request)
        .when(
          loading: () => const HorusLoadingState(inline: true),
          error: (_, _) => HorusErrorState(
            message: t.course_workspace.file_action_failed,
            onRetry: () => ref.invalidate(request),
          ),
          data: (choices) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (choices.isEmpty)
                Text(t.course_workspace.material_no_matching_recipients)
              else
                DropdownButtonFormField<String>(
                  key: ValueKey((
                    audience,
                    _offset,
                    _search,
                    _recipients.length,
                    _recipients.lastOrNull?.id,
                  )),
                  isExpanded: true,
                  isDense: false,
                  itemHeight: null,
                  decoration: InputDecoration(
                    labelText: _audienceLabel(audience),
                  ),
                  items: [
                    for (final choice in choices)
                      DropdownMenuItem(
                        value: choice.id,
                        enabled:
                            !allowsMultiple || !selectedIds.contains(choice.id),
                        child: Text(
                          choice.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (id) {
                          if (id == null) return;
                          final recipient = choices.firstWhere(
                            (choice) => choice.id == id,
                          );
                          setState(() {
                            if (!allowsMultiple) _recipients.clear();
                            if (!_recipients.any(
                              (item) => item.id == recipient.id,
                            )) {
                              _recipients.add(recipient);
                            }
                          });
                        },
                ),
              if (_offset > 0 ||
                  choices.length == CourseMaterialAudienceRepository.pageSize)
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    if (_offset > 0)
                      TextButton(
                        onPressed: _saving ? null : () => _page(-1),
                        child: Text(t.extracted.previous),
                      ),
                    if (choices.length ==
                        CourseMaterialAudienceRepository.pageSize)
                      TextButton(
                        onPressed: _saving ? null : () => _page(1),
                        child: Text(t.extracted.next),
                      ),
                  ],
                ),
            ],
          ),
        );
  }

  void _page(int direction) => setState(() {
    _offset += direction * CourseMaterialAudienceRepository.pageSize;
  });
}
