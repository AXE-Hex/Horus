import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/core/i18n/schedule_labels.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/style_provider.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/features/academic/presentation/widgets/registration_group_editor.dart';
import 'package:horus/features/enrollment/data/repositories/registration_repository.dart';
import 'package:horus/features/enrollment/domain/registration_group_draft.dart';
import 'package:horus/features/shared/presentation/widgets/glass_scaffold.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ScheduleBuilderScreen extends ConsumerWidget {
  const ScheduleBuilderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actor = ref.watch(authControllerProvider);
    final scope = ref.watch(authenticatedUiScopeProvider);
    final authorized =
        actor.isReady && actor.hasPermission(RolePermission.manageSchedules);
    final pending = actor.isLoading;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (scope.context != null && (authorized || pending))
          ExcludeFocus(
            excluding: !authorized,
            child: Offstage(
              offstage: !authorized,
              child: _ScheduleBuilderEditor(key: ValueKey(scope)),
            ),
          ),
        if (!authorized)
          HorusPageScaffold(
            applyPagePadding: false,
            body: Column(
              children: [
                AppBar(
                  title: Text(t.academic.schedule_builder),
                  leading: BackButton(onPressed: context.backToHorus),
                ),
                Expanded(
                  child: Center(
                    child: pending
                        ? const CircularProgressIndicator()
                        : Text(
                            t
                                .ui
                                .schedule_builder
                                .schedule_builder_could_not_be_loaded,
                          ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ScheduleBuilderEditor extends ConsumerStatefulWidget {
  const _ScheduleBuilderEditor({super.key});

  @override
  ConsumerState<_ScheduleBuilderEditor> createState() =>
      _ScheduleBuilderScreenState();
}

class _ScheduleBuilderScreenState extends ConsumerState<_ScheduleBuilderEditor>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final _room = TextEditingController();
  final _building = TextEditingController();
  final List<TextEditingController> _bandThresholds = [];
  final List<TextEditingController> _bandOffsets = [];
  String? _semesterId;
  List<Map<String, dynamic>> _courses = [];
  List<Map<String, dynamic>> _groups = [];
  List<Map<String, dynamic>> _sections = [];
  List<Map<String, dynamic>> _tas = [];
  List<Map<String, dynamic>> _schedule = [];
  String? _courseId;
  String? _groupId;
  RegistrationGroupAllocation? _groupAllocation;
  String? _sectionId;
  String? _taId;
  String _day = 'monday';
  String _start = '09:00';
  int _durationMinutes = 60;
  List<Map<String, dynamic>> _timeSlots = [];
  String _type = 'lecture';
  List<String>? _conflicts;
  DateTime? _opensAt;
  DateTime? _closesAt;
  bool _loading = true;
  bool _saving = false;
  bool _savingWindow = false;
  String? _error;
  int _groupContextVersion = 0;
  int _courseContextVersion = 0;
  int _conflictVersion = 0;

  static const _days = [
    'sunday',
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
  ];
  ProfileModel? get _profile => ref.read(authControllerProvider).profile;
  UserRole get _role => ref.read(authControllerProvider).role;
  bool get _isDean => _role == UserRole.dean;
  bool get _isProfessor => _role == UserRole.professor;
  String? get _collegeId => _profile?.collegeId;
  Map<String, dynamic>? get _course =>
      _courses.where((c) => c['id'] == _courseId).firstOrNull;
  Map<String, dynamic>? get _group =>
      _groups.where((g) => g['id'] == _groupId).firstOrNull;
  String? get _professorId => _course?['professor_id'] as String?;
  bool get _canSave =>
      !_saving &&
      _conflicts != null &&
      _conflicts!.isEmpty &&
      _semesterId != null &&
      _courseId != null &&
      _groupId != null &&
      _professorId != null;

  String get _endTime {
    final parts = _start.split(':');
    final startMinutes = int.parse(parts[0]) * 60 + int.parse(parts[1]);
    final endMinutes = startMinutes + _durationMinutes;
    return '${(endMinutes ~/ 60).toString().padLeft(2, '0')}:${(endMinutes % 60).toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _room.dispose();
    _building.dispose();
    for (final controller in [..._bandThresholds, ..._bandOffsets]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final semester = await ref.read(currentSemesterProvider.future);
      if (semester == null) {
        throw const SystemException(code: 'SCHEDULE-SEMESTER');
      }
      final repo = ref.read(registrationRepositoryProvider);
      final results = await Future.wait([
        repo.fetchManagerCourses(semester.id),
        repo.fetchManagerGroups(semester.id),
      ]);
      if (!mounted) return;
      setState(() {
        _semesterId = semester.id;
        _courses = results[0];
        _groups = results[1];
        _courseId = _courses.isEmpty ? null : _courses.first['id'] as String;
        _groupId = _groups.isEmpty ? null : _groups.first['id'] as String;
        _loading = false;
      });
      await _loadGroupContext();
      await _loadCourseContext();
      await _loadPriorityBands();
      await _refreshConflicts();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error is AppException
            ? error.message
            : t.ui.schedule_builder.schedule_builder_could_not_be_loaded;
      });
    }
  }

  Future<bool> _loadGroupContext() async {
    final id = _groupId;
    final version = ++_groupContextVersion;
    if (id == null) return false;
    bool current() =>
        mounted && id == _groupId && version == _groupContextVersion;

    final repo = ref.read(registrationRepositoryProvider);
    final allocation = _isDean
        ? repo.fetchGroupAllocations(id).onError((_, _) => null)
        : Future<RegistrationGroupAllocation?>.value();
    try {
      final values = await Future.wait([
        repo.fetchManagerSections(id),
        repo.fetchManagerSchedule(id),
      ]);
      final edit = await allocation;
      if (!current()) return false;
      setState(() {
        _sections = values[0];
        _schedule = values[1];
        _groupAllocation = edit;
        if (!_sections.any((section) => section['id'] == _sectionId)) {
          _sectionId = null;
        }
      });
      return true;
    } catch (error) {
      if (current()) {
        setState(
          () => _error = error is AppException
              ? error.message
              : t.ui.schedule_builder.schedule_builder_could_not_be_loaded,
        );
      }
      return false;
    }
  }

  Future<void> _loadCourseContext() async {
    final id = _courseId;
    final version = ++_courseContextVersion;
    bool current() =>
        mounted && id == _courseId && version == _courseContextVersion;
    if (id == null) return;
    try {
      final tas = await ref
          .read(registrationRepositoryProvider)
          .fetchTeachingAssistants(id);
      if (!current()) return;
      setState(() {
        _tas = tas;
        if (!_tas.any((ta) => ta['profile_id'] == _taId)) _taId = null;
        _conflicts = null;
      });
      await _refreshConflicts();
    } catch (_) {
      if (current()) {
        setState(() {
          _tas = [];
          _taId = null;
        });
      }
    }
  }

  Future<void> _loadPriorityBands() async {
    if (!_isDean || _collegeId == null) return;
    try {
      final bands = await ref
          .read(registrationRepositoryProvider)
          .fetchRegistrationPriorityBands(_collegeId!);
      if (!mounted) return;
      for (final controller in [..._bandThresholds, ..._bandOffsets]) {
        controller.dispose();
      }
      setState(() {
        _bandThresholds
          ..clear()
          ..addAll(
            bands.map((b) => TextEditingController(text: '${b['min_gpa']}')),
          );
        _bandOffsets
          ..clear()
          ..addAll(
            bands.map(
              (b) => TextEditingController(
                text: '${((b['opens_after_seconds'] as num).toInt() ~/ 60)}',
              ),
            ),
          );
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppException
              ? error.message
              : t.ui.schedule_builder.priority_policy_is_unavailable,
        );
      }
    }
  }

  Future<void> _refreshConflicts() async {
    final version = ++_conflictVersion;
    bool current() => mounted && version == _conflictVersion;
    final course = _course;
    final group = _group;
    final semesterId = _semesterId;
    final professor = _professorId;
    if (course == null ||
        group == null ||
        semesterId == null ||
        professor == null) {
      if (current()) {
        setState(() {
          _timeSlots = [];
          _conflicts = null;
        });
      }
      return;
    }
    try {
      final result = await ref
          .read(registrationRepositoryProvider)
          .previewScheduleTimeSlots(
            courseId: course['id'] as String,
            semesterId: semesterId,
            groupId: group['id'] as String,
            sectionId: _sectionId,
            day: _day,
            durationMinutes: _durationMinutes,
            professorId: professor,
            teachingAssistantId: _taId,
            room: _room.text.trim().isEmpty ? null : _room.text.trim(),
            building: _building.text.trim().isEmpty
                ? null
                : _building.text.trim(),
          );
      if (current()) {
        final selected = result
            .where((row) => row['start_time'] == '$_start:00')
            .firstOrNull;
        setState(() {
          _timeSlots = result;
          _conflicts = selected == null
              ? [t.ui.schedule_builder.choose_an_available_time_slot]
              : _conflictList(selected['conflicts']);
        });
      }
    } catch (error) {
      if (current()) {
        setState(() {
          _conflicts = [t.ui.schedule_builder.unable_to_verify_this_time_slot];
          _error = error is AppException
              ? error.message
              : t.ui.schedule_builder.unable_to_verify_this_time_slot;
        });
      }
    }
  }

  Future<void> _saveSlot() async {
    if (!_canSave) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(registrationRepositoryProvider)
          .saveScheduleSlot(
            courseId: _courseId!,
            semesterId: _semesterId!,
            groupId: _groupId!,
            sectionId: _sectionId,
            day: _day,
            startTime: '$_start:00',
            endTime: '$_endTime:00',
            scheduleType: _type,
            professorId: _professorId!,
            teachingAssistantId: _taId,
            room: _room.text.trim(),
            building: _building.text.trim(),
          );
      await _loadGroupContext();
      if (mounted) {
        setState(() {
          _conflicts = null;
          _error = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppException
              ? error.message
              : t.ui.schedule_builder.the_schedule_item_could_not_be_saved,
        );
      }
      await _refreshConflicts();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteSlot(String id) async {
    try {
      await ref.read(registrationRepositoryProvider).deleteScheduleSlot(id);
      await _loadGroupContext();
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppException
              ? error.message
              : t.ui.schedule_builder.the_schedule_item_could_not_be_removed,
        );
      }
    }
  }

  Future<void> _chooseDateTime(bool opens) async {
    final now = DateTime.now();
    final original = opens ? _opensAt : _closesAt;
    final date = await showDatePicker(
      context: context,
      initialDate: original ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        original ?? now.add(const Duration(hours: 1)),
      ),
    );
    if (time == null || !mounted) return;
    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (opens) {
        _opensAt = selected;
      } else {
        _closesAt = selected;
      }
    });
  }

  Future<void> _saveWindow() async {
    if (_savingWindow || !ref.read(authControllerProvider).isReady) return;
    final scope = ref.read(authenticatedUiScopeProvider);
    bool isCurrent() =>
        mounted && ref.read(authenticatedUiScopeProvider) == scope;

    final profile = _profile;
    final course = _course;
    if (_semesterId == null ||
        profile?.collegeId == null ||
        _opensAt == null ||
        _closesAt == null ||
        _opensAt!.isAfter(_closesAt!) ||
        _opensAt!.isAtSameMomentAs(_closesAt!)) {
      setState(
        () => _error =
            t.ui.schedule_builder.choose_a_valid_opening_and_closing_time,
      );
      return;
    }
    setState(() {
      _savingWindow = true;
      _error = null;
    });
    try {
      final String? departmentScope;
      if (_isDean) {
        departmentScope = null;
      } else if (_isProfessor) {
        departmentScope = course == null
            ? null
            : course['department_id']?.toString();
      } else {
        departmentScope = profile!.departmentId;
      }
      await ref
          .read(registrationRepositoryProvider)
          .saveRegistrationWindow(
            semesterId: _semesterId!,
            collegeId: profile!.collegeId!,
            departmentId: departmentScope,
            courseId: _isProfessor ? _courseId : null,
            opensAt: _opensAt!,
            closesAt: _closesAt!,
          );
      if (!mounted || !isCurrent()) return;
      setState(() => _error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.ui.schedule_builder.registration_window_saved),
        ),
      );
    } catch (error) {
      if (isCurrent()) {
        setState(
          () => _error = error is AppException
              ? error.message
              : t
                    .ui
                    .schedule_builder
                    .the_registration_window_could_not_be_saved,
        );
      }
    } finally {
      if (isCurrent()) setState(() => _savingWindow = false);
    }
  }

  Future<void> _saveBands() async {
    final college = _collegeId;
    if (college == null ||
        _bandThresholds.length != 5 ||
        _bandOffsets.length != 5) {
      return;
    }
    try {
      final bands = List.generate(
        5,
        (i) => <String, Object>{
          'tier': i + 1,
          'min_gpa': double.parse(_bandThresholds[i].text),
          'opens_after_seconds': int.parse(_bandOffsets[i].text) * 60,
        },
      );
      await ref
          .read(registrationRepositoryProvider)
          .setRegistrationPriorityBands(collegeId: college, bands: bands);
      if (!mounted) return;
      setState(() => _error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.ui.schedule_builder.gpa_priority_policy_saved),
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppException
              ? error.message
              : t
                    .ui
                    .schedule_builder
                    .priority_policy_was_not_saved_check_gpa_and_offsets,
        );
      }
    }
  }

  Future<void> _publishSnapshot() async {
    if (_semesterId == null || _collegeId == null) return;
    try {
      await ref
          .read(registrationRepositoryProvider)
          .publishRegistrationPrioritySnapshot(
            semesterId: _semesterId!,
            collegeId: _collegeId!,
          );
      if (!mounted) return;
      setState(() => _error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t.ui.schedule_builder.registration_priority_snapshot_published,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppException
              ? error.message
              : t
                    .ui
                    .schedule_builder
                    .the_priority_snapshot_could_not_be_published,
        );
      }
    }
  }

  Future<void> _createGroup() async {
    final actor = ref.read(authControllerProvider);
    final identity = ref.read(authenticatedUiScopeProvider);
    final semesterId = _semesterId;
    final collegeId = _collegeId;
    if (!_isDean ||
        semesterId == null ||
        collegeId == null ||
        !actor.isReady ||
        identity.context == null) {
      return;
    }
    bool current() =>
        mounted &&
        ref.read(authenticatedUiScopeProvider) == identity &&
        ref.read(authControllerProvider).isReady;

    final result = await showDialog<String>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (_) => RegistrationGroupEditor(
        identity: identity,
        onCreate: (draft) {
          if (!current()) {
            throw const SecurityException(code: 'GROUP-SCOPE', message: null);
          }
          final even = RegistrationGroupDraft.evenAllocation(
            draft.capacity,
            draft.sections.length,
          );
          final capacities = [
            for (final section in draft.sections) section.capacity!,
          ];
          final usesEvenSplit =
              even != null &&
              capacities.indexed.every((entry) => even[entry.$1] == entry.$2);
          return ref
              .read(registrationRepositoryProvider)
              .createRegistrationGroup(
                semesterId: semesterId,
                collegeId: collegeId,
                name: draft.name.trim(),
                capacity: draft.capacity!,
                sectionNames: [
                  for (final section in draft.sections) section.name.trim(),
                ],
                sectionCapacities: usesEvenSplit ? null : capacities,
              );
        },
      ),
    );
    if (!mounted || result == null || !current()) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.registration_group_editor.created)),
    );
    await _reloadGroups(semesterId, current);
  }

  Future<void> _editGroupAllocations(
    RegistrationGroupAllocation allocation,
  ) async {
    final identity = ref.read(authenticatedUiScopeProvider);
    final semesterId = _semesterId;
    bool current() =>
        mounted &&
        _groupId == allocation.id &&
        ref.read(authenticatedUiScopeProvider) == identity &&
        ref.read(authControllerProvider).isReady;

    if (semesterId == null || identity.context == null || !current()) return;
    final result = await showDialog<String>(
      context: context,
      useRootNavigator: false,
      builder: (_) => RegistrationGroupEditor(
        identity: identity,
        existing: allocation.draft,
        onCreate: (draft) async {
          if (!current()) {
            throw const SecurityException(code: 'GROUP-SCOPE', message: null);
          }
          await ref
              .read(registrationRepositoryProvider)
              .updateGroupAllocations(allocation, draft);
          return allocation.id;
        },
      ),
    );
    if (!mounted || result == null || !current()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.registration_group_editor.allocations_saved)),
    );
    await _reloadGroups(semesterId, current);
  }

  Future<void> _reloadGroups(String semesterId, bool Function() current) async {
    try {
      final groups = await ref
          .read(registrationRepositoryProvider)
          .fetchManagerGroups(semesterId);
      if (!current()) return;
      setState(() {
        _groups = groups;
        _error = null;
      });
      await _loadGroupContext();
    } catch (error) {
      if (current()) {
        setState(
          () => _error = error is AppException
              ? error.message
              : t.ui.schedule_builder.schedule_builder_could_not_be_loaded,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGlass = ref.watch(styleControllerProvider).value == AppStyle.glass;
    final foreground = isGlass
        ? AppColors.white
        : Theme.of(context).colorScheme.onSurface;
    final page = _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null && _semesterId == null
        ? HorusErrorState(message: _error!, onRetry: _load)
        : NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                pinned: true,
                forceElevated: innerBoxIsScrolled,
                leading: IconButton(
                  tooltip: t.shared.back,
                  icon: const BackButtonIcon(),
                  onPressed: () => context.backToHorus(),
                ),
                title: Text(t.academic.schedule_builder),
              ),
              SliverToBoxAdapter(
                child: Material(
                  color: AppColors.transparent,
                  child: TabBar(
                    controller: _tabs,
                    tabs: [
                      Tab(text: t.ui.schedule_builder.timetable),
                      Tab(text: t.ui.schedule_builder.registration_access),
                    ],
                  ),
                ),
              ),
            ],
            body: SafeArea(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _builderTab(isGlass, foreground),
                  _accessTab(isGlass, foreground),
                ],
              ),
            ),
          );
    final framedPage = _loading || (_error != null && _semesterId == null)
        ? Column(
            children: [
              AppBar(
                title: Text(t.academic.schedule_builder),
                leading: BackButton(onPressed: context.backToHorus),
              ),
              Expanded(child: page),
            ],
          )
        : page;
    return isGlass
        ? GlassScaffold(body: framedPage)
        : HorusPageScaffold(applyPagePadding: false, body: framedPage);
  }

  Widget _builderTab(bool isGlass, Color fg) => ListView(
    padding: const EdgeInsets.all(AppSpacing.cardPadding),
    children: [
      if (_error != null) _errorCard(_error!),
      if (_isDean && _collegeId != null)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sectionSpacing),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              onPressed: _createGroup,
              icon: const Icon(LucideIcons.plus),
              label: Text(t.ui.schedule_builder.create_main_group),
            ),
          ),
        ),
      _field(
        t.ui.schedule_builder.course,
        isGlass,
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          initialValue: _courseId,
          items: _courses
              .map(
                (c) => DropdownMenuItem(
                  value: c['id'] as String,
                  child: Text(
                    '${c['code']} · ${c['name_en']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _courseId = value;
              _taId = null;
              _conflicts = null;
            });
            _loadCourseContext();
          },
        ),
      ),
      _field(
        t.ui.schedule_builder.main_group,
        isGlass,
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          initialValue: _groupId,
          items: _groups
              .map(
                (g) => DropdownMenuItem(
                  value: g['id'] as String,
                  child: Text(
                    '${g['name']} (${g['capacity']})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) async {
            if (value == _groupId) return;
            setState(() {
              _groupId = value;
              _sectionId = null;
              _groupAllocation = null;
              _sections = [];
              _schedule = [];
              _timeSlots = [];
              _conflictVersion++;
              _conflicts = null;
            });
            if (await _loadGroupContext() && mounted && _groupId == value) {
              await _refreshConflicts();
            }
          },
        ),
      ),
      if (_groupAllocation case final allocation?)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => _editGroupAllocations(allocation),
            icon: const Icon(Icons.edit_outlined),
            label: Text(t.registration_group_editor.edit_allocations),
          ),
        ),
      _field(
        t.ui.schedule_builder.section_sub_section,
        isGlass,
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          key: ValueKey(('schedule-section', _groupId)),
          initialValue: _sectionId ?? '',
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(
                t.ui.schedule_builder.all_sections_main_group_meeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ..._sections.map(
              (section) => DropdownMenuItem(
                value: section['id'] as String,
                child: Text(
                  t.ui.formats.section_seats(
                    value1: (section['name']).toString(),
                    value2: (section['capacity']).toString(),
                  ),
                ),
              ),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _sectionId = value == null || value.isEmpty ? null : value;
              _conflicts = null;
            });
            _refreshConflicts();
          },
        ),
      ),
      Row(
        children: [
          Expanded(
            child: _field(
              t.ui.schedule_builder.day,
              isGlass,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                itemHeight: null,
                initialValue: _day,
                items: _days
                    .map(
                      (d) => DropdownMenuItem(
                        value: d,
                        child: Text(scheduleDayLabel(d)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _day = v;
                      _conflicts = null;
                    });
                    _refreshConflicts();
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _field(
              t.ui.schedule_builder.activity,
              isGlass,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                itemHeight: null,
                initialValue: _type,
                items: [
                  DropdownMenuItem(
                    value: 'lecture',
                    child: Text(t.academic.lecture),
                  ),
                  DropdownMenuItem(
                    value: 'lab',
                    child: Text(t.ui.schedule_builder.lab),
                  ),
                  DropdownMenuItem(
                    value: 'tutorial',
                    child: Text(t.ui.schedule_builder.tutorial),
                  ),
                  DropdownMenuItem(
                    value: 'online',
                    child: Text(t.schedule.status_online),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
              ),
            ),
          ),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: _field(
              t.academic.duration,
              isGlass,
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                itemHeight: null,
                initialValue: '$_durationMinutes',
                items: const [30, 60, 90, 120, 180, 240]
                    .map(
                      (minutes) => DropdownMenuItem(
                        value: '$minutes',
                        child: Text(
                          t.ui.formats.duration_minutes(
                            value: (minutes).toString(),
                          ),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _durationMinutes = int.parse(v);
                      _conflicts = null;
                    });
                    _refreshConflicts();
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _field(
              t.ui.schedule_builder.available_time_slot,
              isGlass,
              child: DropdownButtonFormField<String>(
                key: const ValueKey('schedule-time-slot'),
                isExpanded: true,
                itemHeight: null,
                initialValue:
                    _timeSlots.any(
                      (slot) => _shortTime(slot['start_time']) == _start,
                    )
                    ? _start
                    : null,
                selectedItemBuilder: (context) => _timeSlots
                    .map(
                      (slot) => Text(
                        '${_shortTime(slot['start_time'])}–${_shortTime(slot['end_time'])}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                    .toList(),
                items: _timeSlots.map((slot) {
                  final start = _shortTime(slot['start_time']);
                  final end = _shortTime(slot['end_time']);
                  final conflicts = _conflictList(slot['conflicts']);
                  final available = conflicts.isEmpty;
                  final description = available
                      ? '$start–$end'
                      : '$start–$end · ${conflicts.join('; ')}';
                  return DropdownMenuItem<String>(
                    value: start,
                    enabled: available,
                    child: Text(
                      description,
                      style: TextStyle(
                        color: available
                            ? null
                            : HorusSemanticColors.of(context).danger,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _start = v;
                      _conflicts = null;
                    });
                    _refreshConflicts();
                  }
                },
              ),
            ),
          ),
        ],
      ),
      if (_timeSlots.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            t.ui.formats.selected_time(
              value1: (_start).toString(),
              value2: (_endTime).toString(),
            ),
          ),
        ),
      _field(
        t.roles.names.teaching_assistant,
        isGlass,
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          initialValue: _taId ?? '',
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(t.ui.schedule_builder.none),
            ),
            ..._tas.map(
              (ta) => DropdownMenuItem(
                value: ta['profile_id'] as String,
                child: Text(
                  ta['full_name'] as String? ??
                      t.roles.names.teaching_assistant,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: (v) {
            setState(() {
              _taId = v == null || v.isEmpty ? null : v;
              _conflicts = null;
            });
            _refreshConflicts();
          },
        ),
      ),
      TextField(
        controller: _building,
        decoration: InputDecoration(
          labelText: t.ui.schedule_builder.building_campus,
        ),
        onChanged: (_) => _refreshConflicts(),
      ),
      TextField(
        controller: _room,
        decoration: InputDecoration(
          labelText: t.ui.schedule_builder.room_hall_lab,
        ),
        onChanged: (_) => _refreshConflicts(),
      ),
      const SizedBox(height: 12),
      if (_course != null && _groups.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(t.academic.no_groups),
        )
      else if (_conflicts == null &&
          _course != null &&
          _group != null &&
          _semesterId != null &&
          _professorId != null)
        const LinearProgressIndicator(),
      if (_conflicts?.isNotEmpty == true) ...[
        for (final conflict in _conflicts!) _conflictCard(conflict),
      ] else if (_conflicts?.isEmpty == true)
        ListTile(
          leading: Icon(
            LucideIcons.circleCheck,
            color: HorusSemanticColors.of(context).success,
          ),
          title: Text(t.ui.schedule_builder.this_time_slot_is_available),
        ),
      FilledButton.icon(
        onPressed: _canSave ? _saveSlot : null,
        icon: const Icon(LucideIcons.calendarPlus),
        label: Text(
          _saving
              ? t.ui.schedule_builder.saving
              : t.ui.schedule_builder.add_timetable_activity,
        ),
      ),
      const SizedBox(height: 22),
      Text(
        t.ui.schedule_builder.published_timetable,
        style: GoogleFonts.outfit(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
      for (final slot in _schedule) _scheduleCard(slot, isGlass),
    ],
  );

  String _registrationDateTimeLabel(DateTime value) {
    final locale = MaterialLocalizations.of(context);
    final localTime = value.toLocal();
    final date = locale.formatShortDate(localTime);
    final time = locale.formatTimeOfDay(
      TimeOfDay.fromDateTime(localTime),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return '$date $time';
  }

  Widget _accessTab(bool isGlass, Color fg) => ListView(
    padding: const EdgeInsets.all(AppSpacing.cardPadding),
    children: [
      if (_error != null) _errorCard(_error!),
      Text(
        t.ui.schedule_builder.registration_window,
        style: GoogleFonts.outfit(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        _isDean
            ? t.ui.schedule_builder.college_wide_window
            : _isProfessor
            ? t.ui.schedule_builder.window_for_your_assigned_course
            : t.ui.schedule_builder.department_window,
        style: TextStyle(color: fg.withValues(alpha: .7)),
      ),
      _field(
        t.ui.schedule_builder.window_scope_course,
        isGlass,
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          initialValue: _isProfessor ? _courseId : '',
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(t.ui.schedule_builder.applicable_scope),
            ),
            ..._courses.map(
              (course) => DropdownMenuItem(
                value: course['id'] as String,
                child: Text('${course['code']} · ${course['name_en']}'),
              ),
            ),
          ],
          onChanged: _isProfessor
              ? (value) => setState(() => _courseId = value)
              : null,
        ),
      ),
      OutlinedButton.icon(
        onPressed: _savingWindow ? null : () => _chooseDateTime(true),
        icon: const Icon(LucideIcons.clock),
        label: Text(
          _opensAt == null
              ? t.ui.schedule_builder.choose_opening_time
              : t.ui.formats.opens_at(
                  value: _registrationDateTimeLabel(_opensAt!),
                ),
        ),
      ),
      OutlinedButton.icon(
        onPressed: _savingWindow ? null : () => _chooseDateTime(false),
        icon: const Icon(LucideIcons.clock),
        label: Text(
          _closesAt == null
              ? t.ui.schedule_builder.choose_closing_time
              : t.ui.formats.closes_at(
                  value: _registrationDateTimeLabel(_closesAt!),
                ),
        ),
      ),
      FilledButton.icon(
        onPressed: _savingWindow ? null : _saveWindow,
        icon: _savingWindow
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(LucideIcons.save),
        label: Text(t.ui.schedule_builder.save_registration_window),
      ),
      const SizedBox(height: AppSpacing.sectionSpacing),
      if (_isDean && _collegeId != null) ...[
        Text(
          t.ui.schedule_builder.college_gpa_priority_bands,
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: fg,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _bandThresholds.length; i++)
          Row(
            children: [
              SizedBox(
                width: 72,
                child: Text(
                  t.ui.formats.priority_tier(value: (i + 1).toString()),
                  style: TextStyle(color: fg),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _bandThresholds[i],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: t.ui.schedule_builder.minimum_gpa,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _bandOffsets[i],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: t.ui.schedule_builder.opens_after_min,
                  ),
                ),
              ),
            ],
          ),
        FilledButton.icon(
          onPressed: _saveBands,
          icon: const Icon(LucideIcons.slidersHorizontal),
          label: Text(t.ui.schedule_builder.save_gpa_policy),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _publishSnapshot,
          icon: const Icon(LucideIcons.camera),
          label: Text(t.ui.schedule_builder.publish_semester_gpa_snapshot),
        ),
        Text(
          t
              .ui
              .schedule_builder
              .publish_once_at_the_approved_cutoff_before_opening_registration,
        ),
      ],
    ],
  );

  Widget _field(String label, bool isGlass, {required Widget child}) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isGlass
                ? AppColors.onMedia70
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        child,
      ],
    ),
  );

  Widget _scheduleCard(Map<String, dynamic> slot, bool isGlass) {
    final course = slot['course'] is Map
        ? Map<String, dynamic>.from(slot['course'] as Map)
        : const <String, dynamic>{};
    final section = _sections
        .where((s) => s['id'] == slot['registration_section_id'])
        .firstOrNull;
    return Card(
      color: isGlass ? AppColors.white.withValues(alpha: .08) : null,
      child: ListTile(
        title: Text(
          '${course['code'] ?? ''} · ${course['name_en'] ?? ''}  ${section == null ? t.ui.schedule_builder.all_group : section['name']}',
        ),
        subtitle: Text(
          '${scheduleDayLabel(slot['day'])}  ${_shortTime(slot['start_time'])}–${_shortTime(slot['end_time'])}  ·  ${scheduleActivityLabel(slot['schedule_type'])}  ·  ${slot['building'] ?? ''} ${slot['room'] ?? ''}',
        ),
        trailing: IconButton(
          icon: Icon(
            LucideIcons.trash2,
            color: HorusSemanticColors.of(context).danger,
          ),
          onPressed: () => _deleteSlot(slot['id'] as String),
        ),
      ),
    );
  }

  String _shortTime(dynamic time) =>
      time is String && time.length >= 5 ? time.substring(0, 5) : '—';

  List<String> _conflictList(dynamic value) => value is List
      ? value.map((cause) => cause.toString()).toList()
      : const [];

  Widget _conflictCard(String reason) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    decoration: BoxDecoration(
      color: HorusSemanticColors.of(context).danger.withValues(alpha: .12),
      border: Border.all(color: HorusSemanticColors.of(context).danger),
      borderRadius: BorderRadius.circular(12),
    ),
    child: ListTile(
      leading: Icon(
        LucideIcons.circleX,
        color: HorusSemanticColors.of(context).danger,
      ),
      title: Text(
        t.ui.formats.unavailable_time(
          value1: (_start).toString(),
          value2: (_endTime).toString(),
        ),
        style: TextStyle(color: HorusSemanticColors.of(context).danger),
      ),
      subtitle: Text(
        reason.replaceAll(':', ' · '),
        style: TextStyle(color: HorusSemanticColors.of(context).danger),
      ),
    ),
  );

  Widget _errorCard(String message) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: HorusSemanticColors.of(context).danger.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      message,
      style: TextStyle(color: HorusSemanticColors.of(context).danger),
    ),
  );
}
