import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/features/academic/presentation/providers/professor_provider.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/academic/domain/course.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/widgets/app_text_field.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';

typedef _CourseUploadScope = ({AuthenticatedUiScope actor, int revision});

final _uploadCoursesProvider = FutureProvider.autoDispose<List<Course>>((ref) {
  final actor = ref.watch(authControllerProvider);
  if (!actor.isReady) return const [];
  return ref
      .watch(academicRepositoryProvider)
      .getCoursesByProfessor(actor.user!.id);
});

class CourseFileUploadDialog extends ConsumerStatefulWidget {
  const CourseFileUploadDialog({super.key, this.courseId, this.courseCode});

  final String? courseId;
  final String? courseCode;
  @override
  ConsumerState<CourseFileUploadDialog> createState() =>
      _CourseFileUploadDialogState();
}

class _CourseFileUploadDialogState
    extends ConsumerState<CourseFileUploadDialog> {
  final _title = TextEditingController();
  XFile? _file;
  String? _courseId;
  String? _error;
  bool _busy = false;
  int _draftRevision = 0;

  _CourseUploadScope get _draftScope =>
      (actor: ref.read(authenticatedUiScopeProvider), revision: _draftRevision);

  bool _ownsDraft(_CourseUploadScope owner) =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == owner.actor &&
      _draftRevision == owner.revision;

  void _clearDraft() {
    _draftRevision++;
    _title.clear();
    _file = null;
    _courseId = widget.courseId;
    _error = null;
    _busy = false;
  }

  @override
  void didUpdateWidget(covariant CourseFileUploadDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.courseId != widget.courseId) _clearDraft();
  }

  @override
  void initState() {
    super.initState();
    _courseId = widget.courseId;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    if (!mounted || _busy || !ref.read(authControllerProvider).isReady) return;
    final owner = _draftScope;
    try {
      final file = await openFile();
      if (file == null || !_ownsDraft(owner)) return;
      final error = await _fileSelectionError(file);
      if (!_ownsDraft(owner)) return;
      setState(() {
        _file = error == null ? file : null;
        _error = error;
      });
    } catch (_) {
      if (_ownsDraft(owner)) setState(() => _error = t.academic.error);
    }
  }

  Future<String?> _fileSelectionError(XFile file) async {
    if (SharedFileUpload.courseFileFormat(file.name) == null) {
      return t.academic.upload_file_type_error;
    }
    final length = await file.length();
    if (length == 0 || length > SharedFileUpload.maxCourseFileBytes) {
      return t.academic.upload_file_size_error;
    }
    return null;
  }

  Future<void> _upload() async {
    if (!mounted) return;
    final owner = _draftScope;
    final actor = ref.read(authControllerProvider);
    final user = actor.user;
    if (_busy ||
        !actor.isReady ||
        user == null ||
        _file == null ||
        _courseId == null ||
        _title.text.trim().isEmpty) {
      return;
    }
    final file = _file!;
    final courseId = _courseId!;
    final title = _title.text;
    final repository = ref.read(professorRepositoryProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final bytes = await file.readAsBytes();
      if (!_ownsDraft(owner) || !ref.read(authControllerProvider).isReady) {
        return;
      }
      await repository.uploadSharedFile(
        professorId: user.id,
        courseId: courseId,
        title: title,
        bytes: bytes,
        fileName: file.name,
      );
      if (!_ownsDraft(owner)) return;
      ref.invalidate(professorProfileProvider);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (_ownsDraft(owner)) {
        setState(() => _error = t.resource_errors.upload_failed);
      }
    } finally {
      if (_ownsDraft(owner)) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authenticatedUiScopeProvider, (previous, next) {
      if (previous != null && previous != next) setState(_clearDraft);
    });
    final ready = ref.watch(
      authControllerProvider.select((actor) => actor.isReady),
    );
    return PopScope(
      canPop: !_busy,
      child: ready
          ? _buildUploadDialog(context)
          : HorusDialog(
              title: Text(t.academic.upload_new_file),
              content: HorusLoadingState(label: t.shared.loading),
              actions: [
                TextButton(
                  onPressed: _busy ? null : () => Navigator.pop(context),
                  child: Text(t.academic.cancel),
                ),
              ],
            ),
    );
  }

  Widget _buildUploadDialog(BuildContext context) {
    final coursePicker = widget.courseId == null;
    final courses = coursePicker ? ref.watch(_uploadCoursesProvider) : null;
    final theme = Theme.of(context);
    return HorusDialog(
      title: Text(t.academic.upload_new_file),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (coursePicker)
                courses!.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => Text(t.academic.error),
                  data: (items) => items.isEmpty
                      ? Text(t.academic.no_data)
                      : DropdownButtonFormField<String>(
                          initialValue:
                              items.any((course) => course.id == _courseId)
                              ? _courseId
                              : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: t.academic.courses,
                          ),
                          items: [
                            for (final course in items)
                              DropdownMenuItem(
                                value: course.id,
                                child: Text(
                                  course.code,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: _busy
                              ? null
                              : (value) => setState(() => _courseId = value),
                        ),
                )
              else
                InputDecorator(
                  decoration: InputDecoration(labelText: t.academic.courses),
                  child: Text(widget.courseCode ?? t.academic.courses),
                ),
              const SizedBox(height: AppSpacing.fieldSpacing),
              HorusTextField(
                label: t.academic.file_title,
                controller: _title,
                enabled: !_busy,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.fieldSpacing),
              OutlinedButton.icon(
                onPressed: _busy ? null : _pickFile,
                icon: const Icon(Icons.attach_file),
                label: Text(
                  _file?.name ?? t.academic.file_will_be_uploaded_to_cloud,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              if (_busy) const LinearProgressIndicator(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(t.academic.cancel),
        ),
        HorusButton(
          expandToFill: false,
          isLoading: _busy,
          onPressed:
              _busy ||
                  _file == null ||
                  _courseId == null ||
                  _title.text.trim().isEmpty
              ? null
              : _upload,
          text: t.academic.upload,
        ),
      ],
    );
  }
}
