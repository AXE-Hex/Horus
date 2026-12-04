import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/theme/style_provider.dart';
import 'package:horus/features/academic/data/models/academic_records.dart';
import 'package:horus/features/academic/presentation/providers/semester_provider.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/features/enrollment/data/models/registration_capacity.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/models/tuition_registration_receipt.dart';
import 'package:horus/features/enrollment/presentation/widgets/registration_receipt_panel.dart';
import 'package:horus/features/enrollment/presentation/widgets/registration_weekly_preview.dart';
import 'package:horus/features/enrollment/data/repositories/registration_repository.dart';
import 'package:horus/features/enrollment/domain/registration_rules.dart';
import 'package:horus/features/enrollment/presentation/providers/registration_preview_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/shared/presentation/widgets/glass_container.dart';
import 'package:horus/features/shared/presentation/widgets/glass_scaffold.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class RegistrationScreen extends ConsumerWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(authenticatedUiScopeProvider);
    final ready = ref.watch(
      authControllerProvider.select((auth) => auth.isReady),
    );
    final semester = scope.context != null
        ? ref.watch(currentSemesterProvider)
        : const AsyncLoading<AcademicSemester?>();
    final current = semester.value;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (scope.context != null && current != null)
          ExcludeFocus(
            excluding: !ready,
            child: Offstage(
              offstage: !ready,
              child: _RegistrationEditor(
                key: ValueKey((scope, current.id)),
                scope: scope,
                semester: current,
              ),
            ),
          ),
        if (!ready || current == null)
          Scaffold(
            appBar: AppBar(
              title: Text(t.registration.title),
              leading: BackButton(onPressed: context.backToHorus),
            ),
            body: !ready || semester.isLoading
                ? const HorusLoadingState()
                : HorusErrorState(
                    message: semester.hasError
                        ? t
                              .ui
                              .registration
                              .registration_could_not_be_loaded_try_again
                        : t
                              .ui
                              .registration
                              .registration_schedule_is_not_configured,
                    onRetry: () => ref.invalidate(currentSemesterProvider),
                  ),
          ),
      ],
    );
  }
}

class _RegistrationEditor extends ConsumerStatefulWidget {
  const _RegistrationEditor({
    super.key,
    required this.scope,
    required this.semester,
  });

  final AuthenticatedUiScope scope;
  final AcademicSemester semester;

  @override
  ConsumerState<_RegistrationEditor> createState() =>
      _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<_RegistrationEditor> {
  bool get _scopeIsCurrent =>
      mounted &&
      ref.read(authenticatedUiScopeProvider) == widget.scope &&
      ref.read(currentSemesterProvider).value?.id == widget.semester.id;

  final Set<String> _selectedCourseIds = {};
  Timer? _clock;
  late final AppLifecycleListener _lifecycle;
  Timer? _capacityDelay;
  Timer? _windowRefreshDelay;
  bool _resumeTimetablePending = false;
  StreamSubscription<int>? _windowSubscription;
  int _capacityRevision = 0;
  StreamSubscription<List<RegistrationCapacity>>? _capacitySubscription;
  String? _semesterId;
  String? _semesterCode;
  List<Course> _courses = [];
  List<RegistrationGroupChoice> _groups = [];
  Map<String, bool> _prerequisiteLocks = {};
  Map<String, List<CoursePrerequisite>> _missingPrerequisites = {};
  String? _groupId;
  String? _sectionId;

  bool _loading = true;
  bool _confirming = false;
  RegistrationConfirmationStatus? _confirmationStatus;
  TuitionRegistrationReceipt? _receipt;
  bool _submissionCheckRequired = false;
  bool _checkingReceipt = false;
  DateTime? _lastReceiptCheck;
  bool get _selectionLocked =>
      _registered || _confirmationStatus != null || _submissionCheckRequired;
  bool _registered = false;
  bool _reviewing = false;
  bool _choosingPaidSchedule = false;
  bool get _courseFirst => _status?.courseFirstRegistration == true;
  String? _error;
  RegistrationCapacity? _liveCapacity;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_selectionLocked) {
        final last = _lastReceiptCheck;
        if (last == null ||
            DateTime.now().difference(last) >= const Duration(seconds: 20)) {
          unawaited(_reconcileReceipt());
        }
      } else {
        setState(() {});
      }
    });
    _lifecycle = AppLifecycleListener(onResume: _reconcileAfterResume);
    _load();
  }

  @override
  void dispose() {
    _clock?.cancel();
    _lifecycle.dispose();
    _capacityDelay?.cancel();
    _capacitySubscription?.cancel();
    _windowRefreshDelay?.cancel();
    _windowSubscription?.cancel();
    super.dispose();
  }

  NotifierProvider<RegistrationPreviewController, RegistrationPreviewState>
  get _previewProvider => registrationPreviewProvider((
    identity: widget.scope,
    semesterId: widget.semester.id,
  ));

  RegistrationPreviewState get _preview => ref.read(_previewProvider);
  RegistrationWindowStatus? get _status => _preview.status;
  List<Map<String, dynamic>> get _timetable => _preview.timetable;

  RegistrationPreviewController get _previewController =>
      ref.read(_previewProvider.notifier);

  DateTime? get _estimatedServerNow => _previewController.estimatedServerNow;

  RegistrationPreviewSelection? get _previewSelection {
    final semester = _semesterId;
    if (semester == null) return null;
    final courseIds = _selectedCourseIds.toList()..sort();
    return (
      semesterId: semester,
      groupId: _groupId,
      sectionId: _sectionId,
      courseIdsKey: courseIds.join(','),
    );
  }

  bool get _priorityOpen {
    final now = _estimatedServerNow;
    final status = _status;
    return status != null &&
        status.status != 'unconfigured' &&
        now != null &&
        status.priorityOpensAt != null &&
        status.registrationClosesAt != null &&
        RegistrationRules.priorityWindowIsOpen(
          now: now,
          opensAt: status.priorityOpensAt!,
          closesAt: status.registrationClosesAt!,
        );
  }

  RegistrationGroupChoice? get _selectedGroup {
    for (final group in _groups) {
      if (group.id == _groupId) return group;
    }
    return null;
  }

  RegistrationSectionChoice? get _selectedSection {
    for (final section in _selectedGroup?.sections ?? const []) {
      if (section.id == _sectionId) return section;
    }
    return null;
  }

  List<Course> get _selectedCourses => _courses
      .where((course) => _selectedCourseIds.contains(course.id))
      .toList();

  int get _selectedCredits =>
      _selectedCourses.fold(0, (sum, course) => sum + course.credits);

  bool get _validCredits {
    final preview = _preview;
    return !preview.refreshing &&
        preview.error == null &&
        (preview.status?.allowsCreditLoad(_selectedCredits) ?? false);
  }

  int get _availableSeats =>
      _liveCapacity?.availableSeats ?? _selectedSection?.availableSeats ?? 0;

  int get _registeredCount =>
      _liveCapacity?.registeredCount ?? _selectedSection?.registeredCount ?? 0;

  int get _sectionCapacity =>
      _liveCapacity?.capacity ?? _selectedSection?.capacity ?? 0;

  bool get _capacityAvailable => _availableSeats > 0;

  bool get _timetableConflict {
    final items = [..._timetable]
      ..sort((a, b) {
        final day = (a['day'] as String? ?? '').compareTo(
          b['day'] as String? ?? '',
        );
        if (day != 0) return day;
        return (a['start_time'] as String? ?? '').compareTo(
          b['start_time'] as String? ?? '',
        );
      });
    for (var i = 0; i < items.length; i++) {
      for (var j = i + 1; j < items.length; j++) {
        if (items[i]['day'] != items[j]['day']) break;
        if (RegistrationRules.overlaps(
          firstStart: items[i]['start_time'] as String,
          firstEnd: items[i]['end_time'] as String,
          secondStart: items[j]['start_time'] as String,
          secondEnd: items[j]['end_time'] as String,
        )) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final semester = widget.semester;
      if (!_scopeIsCurrent) return;
      final userId = ref.read(authControllerProvider).user?.id;
      if (userId == null) {
        throw const SystemException(code: 'REGISTRATION-IDENTITY');
      }
      final repo = ref.read(registrationRepositoryProvider);
      final registered = await repo.hasStudentRegistration(
        studentId: userId,
        semesterId: semester.id,
        semesterCode: semester.code,
      );
      if (!_scopeIsCurrent) return;
      // The authoritative order is checked before exposing editable fields.
      final receipt = await repo.fetchMyTuitionRegistrationReceipt(semester.id);
      if (!_scopeIsCurrent) return;
      _lastReceiptCheck = DateTime.now();
      if (registered || receipt != null) {
        setState(() {
          _semesterId = semester.id;
          _semesterCode = semester.code;
          _receipt = receipt;
          _confirmationStatus = receipt?.status;
          _registered = registered || (receipt?.registrationConfirmed ?? false);
          _reviewing = false;
          _submissionCheckRequired = false;
          _loading = false;
        });
        return;
      }
      final courses = await repo.fetchScheduledCourses(semester.id);
      if (!_scopeIsCurrent) return;
      final missingPrerequisites = await repo.getUnsatisfiedPrerequisites(
        userId,
        courses,
      );
      if (!_scopeIsCurrent) return;
      final prerequisiteLocks = {
        for (final course in courses)
          course.id: (missingPrerequisites[course.id] ?? []).isNotEmpty,
      };
      final status = await repo.fetchMyRegistrationStatus(semester.id);
      if (!_scopeIsCurrent) return;
      final groups = status.courseFirstRegistration
          ? <RegistrationGroupChoice>[]
          : await repo.fetchRegistrationGroups(semester.id);
      if (!_scopeIsCurrent) return;
      setState(() {
        _semesterId = semester.id;
        _semesterCode = semester.code;
        _courses = courses;
        _prerequisiteLocks = prerequisiteLocks;
        _missingPrerequisites = missingPrerequisites;
        _groups = groups;
        _confirmationStatus = null;
        _receipt = null;
        _registered = false;
        _submissionCheckRequired = false;
        _groupId = groups.isEmpty ? null : groups.first.id;
        _sectionId = groups.isEmpty || groups.first.sections.isEmpty
            ? null
            : groups.first.sections.first.id;
        _loading = false;
      });
      _previewController.initialize(_previewSelection!, status);
      _listenToCapacity();
      _listenToWindowChanges();
    } catch (error) {
      if (!_scopeIsCurrent) return;
      setState(() {
        _error = error is AppException
            ? error.message
            : t.ui.registration.registration_could_not_be_loaded_try_again;
        _loading = false;
      });
    }
  }

  void _schedulePreview() {
    final selection = _previewSelection;
    if (selection == null || !_scopeIsCurrent) return;
    _previewController.schedule(selection);
  }

  Future<void> _refreshTimetableAndWindow({bool forceTimetable = false}) async {
    final selection = _previewSelection;
    if (selection == null || !_scopeIsCurrent) return;
    await _previewController.revalidate(
      selection,
      forceTimetable: forceTimetable,
    );
  }

  void _reconcileAfterResume() {
    if (!_scopeIsCurrent || _loading) return;
    unawaited(_reconcileReceipt());
    if (!_selectionLocked) _queueWindowRefresh(reconcileTimetable: true);
  }

  Future<void> _reconcileReceipt() async {
    if (!_scopeIsCurrent ||
        _checkingReceipt ||
        _loading ||
        !ref.read(authControllerProvider).isReady) {
      return;
    }
    _checkingReceipt = true;
    _lastReceiptCheck = DateTime.now();
    try {
      final receipt = await ref
          .read(registrationRepositoryProvider)
          .fetchMyTuitionRegistrationReceipt(widget.semester.id);
      if (!_scopeIsCurrent) return;
      if (receipt != null) {
        setState(() {
          _receipt = receipt;
          _confirmationStatus = receipt.status;
          _registered = receipt.registrationConfirmed;
          if (!receipt.scheduleSelectionRequired) _choosingPaidSchedule = false;
          _reviewing = false;
          _submissionCheckRequired = false;
          _error = null;
        });
        if (!_choosingPaidSchedule) {
          _capacityDelay?.cancel();
          _capacitySubscription?.cancel();
          _windowRefreshDelay?.cancel();
          _windowSubscription?.cancel();
        }
      } else if (_submissionCheckRequired &&
          _confirmationStatus == null &&
          !_registered) {
        // A definite, authenticated no-order response permits editing again.
        setState(() => _submissionCheckRequired = false);
      }
      // Never unlock a previously confirmed order on an absent response.
    } catch (error) {
      if (_scopeIsCurrent && _selectionLocked) {
        setState(
          () => _error = error is AppException
              ? error.message
              : t.ui.registration.registration_details_could_not_be_refreshed,
        );
      }
    } finally {
      _checkingReceipt = false;
    }
  }

  void _listenToWindowChanges() {
    _windowSubscription?.cancel();
    final actor = ref.read(authControllerProvider);
    final userId = actor.user?.id;
    final collegeId = actor.profile?.collegeId;
    if (userId == null || collegeId == null || _registered) return;
    _windowSubscription = ref
        .read(registrationRepositoryProvider)
        .watchRegistrationWindowChanges(
          userId: userId,
          collegeId: collegeId,
          semesterId: widget.semester.id,
        )
        .listen(
          (_) => _queueWindowRefresh(),
          onError: (Object error) {
            if (kDebugMode) {
              debugPrint('Registration window Realtime: ${error.runtimeType}');
            }
          },
        );
  }

  void _queueWindowRefresh({bool reconcileTimetable = false}) {
    _windowRefreshDelay?.cancel();
    if (!_scopeIsCurrent || _selectionLocked || _previewSelection == null) {
      return;
    }
    _resumeTimetablePending |= reconcileTimetable;
    _windowRefreshDelay = Timer(
      RegistrationPreviewController.selectionDebounce,
      () {
        final selection = _previewSelection;
        if (!_scopeIsCurrent || _selectionLocked || selection == null) return;
        // Let the latest selection finish; do not reuse a possibly older
        // in-flight status response for a newer server change.
        if (_preview.refreshing) {
          _queueWindowRefresh();
          return;
        }
        final reconcile = _resumeTimetablePending;
        _resumeTimetablePending = false;
        unawaited(
          _previewController.revalidateWindow(
            selection,
            reconcileTimetable: reconcile,
          ),
        );
      },
    );
  }

  void _toggleCourse(Course course) {
    if (_selectionLocked ||
        _confirming ||
        _prerequisiteLocks[course.id] == true) {
      return;
    }
    setState(() {
      if (!_selectedCourseIds.add(course.id)) {
        _selectedCourseIds.remove(course.id);
      }
    });
    _schedulePreview();
  }

  Future<void> _confirm() async {
    if (_confirming ||
        _selectionLocked ||
        !_validCredits ||
        !_priorityOpen ||
        (!_courseFirst &&
            (!_capacityAvailable ||
                _timetableConflict ||
                _timetable.isEmpty)) ||
        _selectedCourseIds.isEmpty) {
      return;
    }
    if (!_scopeIsCurrent || !ref.read(authControllerProvider).isReady) return;
    final semesterId = _semesterId;
    final group = _selectedGroup;
    final section = _selectedSection;
    if (semesterId == null ||
        (!_courseFirst && (group == null || section == null))) {
      return;
    }
    setState(() {
      _confirming = true;
      _error = null;
    });
    try {
      final repo = ref.read(registrationRepositoryProvider);
      final ids = _selectedCourseIds.toList(growable: false);
      final outcome = _courseFirst
          ? await repo.beginCourseFirstRegistration(
              semesterId: semesterId,
              courseIds: ids,
            )
          : await repo.confirmStudentRegistration(
              semesterId: semesterId,
              groupId: group!.id,
              sectionId: section!.id,
              courseIds: ids,
            );
      if (!_scopeIsCurrent) return;
      setState(() {
        _confirmationStatus = outcome;
        _registered = outcome == RegistrationConfirmationStatus.registered;
        _reviewing = false;
        _submissionCheckRequired = false;
      });
      await _reconcileReceipt();
      if (!_scopeIsCurrent ||
          outcome != RegistrationConfirmationStatus.registered) {
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.ui.registration.registration_confirmed_and_locked),
        ),
      );
    } catch (error) {
      if (!_scopeIsCurrent) return;
      setState(() {
        _error = error is AppException
            ? error.message
            : t
                  .ui
                  .registration
                  .registration_could_not_be_completed_refresh_and_review_your;
      });
      // If a network failure occurred after the server accepted the request,
      // do not offer another submission until the order has been checked.
      setState(() {
        _submissionCheckRequired = true;
        _reviewing = false;
      });
      await _reconcileReceipt();
    } finally {
      if (_scopeIsCurrent) setState(() => _confirming = false);
    }
  }

  void _selectGroup(String? id) {
    if ((_selectionLocked && !_choosingPaidSchedule) ||
        _confirming ||
        _groupId == id) {
      return;
    }
    RegistrationGroupChoice? group;
    for (final candidate in _groups) {
      if (candidate.id == id) group = candidate;
    }
    setState(() {
      _groupId = id;
      _sectionId = !_choosingPaidSchedule && group?.sections.isNotEmpty == true
          ? group!.sections.first.id
          : null;
    });
    _listenToCapacity(debounce: true);
    _schedulePreview();
  }

  void _selectSection(String? id) {
    if ((_selectionLocked && !_choosingPaidSchedule) ||
        _confirming ||
        _sectionId == id) {
      return;
    }
    setState(() => _sectionId = id);
    _listenToCapacity(debounce: true);
    _schedulePreview();
  }

  void _listenToCapacity({bool debounce = false}) {
    _capacityDelay?.cancel();
    _capacitySubscription?.cancel();
    _capacitySubscription = null;
    _liveCapacity = null;
    final revision = ++_capacityRevision;
    final sectionId = _sectionId;
    if (sectionId == null) return;

    void subscribe() {
      if (!_scopeIsCurrent || _capacityRevision != revision) return;
      _capacitySubscription = ref
          .read(registrationRepositoryProvider)
          .watchSectionAvailability(sectionId)
          .listen(
            (rows) {
              if (!_scopeIsCurrent || _capacityRevision != revision) return;
              final row = rows.firstOrNull;
              if (row == null) {
                if (_liveCapacity != null) setState(() => _liveCapacity = null);
                return;
              }
              if (row.sectionId != sectionId) return;
              final current = _liveCapacity;
              if (current != null) {
                if (row.isOlderThan(current)) return;
                if (row.registeredCount == current.registeredCount &&
                    row.capacity == current.capacity) {
                  _liveCapacity = row;
                  return;
                }
              }
              setState(() => _liveCapacity = row);
            },
            onError: (Object error) {
              if (kDebugMode &&
                  _scopeIsCurrent &&
                  _capacityRevision == revision) {
                debugPrint(
                  'S1 capacity Realtime stream error: ${error.runtimeType}',
                );
              }
            },
          );
    }

    if (debounce) {
      _capacityDelay = Timer(
        RegistrationPreviewController.selectionDebounce,
        subscribe,
      );
    } else {
      subscribe();
    }
  }

  String _remaining(DateTime? target) {
    final now = _estimatedServerNow;
    if (target == null || now == null) {
      return '00:00:00';
    }
    return RegistrationRules.formatCountdown(target.difference(now));
  }

  String _windowLabel() {
    final status = _status;
    if (status == null ||
        status.status == 'unconfigured' ||
        status.maximumCredits == null) {
      return t.ui.registration.registration_schedule_is_not_configured;
    }
    if (status.status == 'closed' ||
        (_estimatedServerNow?.isAfter(
              status.registrationClosesAt ?? DateTime(1),
            ) ??
            false)) {
      return t.ui.registration.registration_closed;
    }
    if (!_priorityOpen) {
      final remaining = _remaining(status.priorityOpensAt);
      return status.priorityApplies
          ? t.ui.formats.priority_opens_in(value: remaining)
          : t.ui.formats.registration_opens_in(value: remaining);
    }
    return t.ui.registration.registration_open;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_previewProvider);
    final isGlass = ref.watch(styleControllerProvider).value == AppStyle.glass;
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final page = CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          leading: IconButton(
            tooltip: t.shared.back,
            icon: const Icon(LucideIcons.arrowLeft),
            onPressed: () => context.backToHorus(),
          ),
          title: Text(t.registration.title),
        ),
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: _loading
                    ? const Padding(
                        padding: EdgeInsets.all(52),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : _error != null && _semesterId == null
                    ? _messageCard(_error!, isGlass, retry: _load)
                    : _choosingPaidSchedule
                    ? _buildPaidSchedule(isGlass, isArabic)
                    : _selectionLocked
                    ? RegistrationReceiptPanel(
                        receipt: _receipt,
                        status: _confirmationStatus,
                        registered: _registered,
                        needsVerification: _submissionCheckRequired,
                        semesterName: isArabic
                            ? widget.semester.nameAr ?? widget.semester.nameEn
                            : widget.semester.nameEn,
                        error: _error,
                        onRefresh: _reconcileReceipt,
                        onChooseTimetable: _openPaidSchedule,
                        isArabic: isArabic,
                      )
                    : _reviewing
                    ? _buildReview(isGlass, isArabic)
                    : _buildSelection(isGlass, isArabic),
              ),
            ),
          ),
        ),
      ],
    );
    return isGlass ? GlassScaffold(body: page) : Scaffold(body: page);
  }

  Future<void> _openPaidSchedule() async {
    final receipt = _receipt;
    if (!_scopeIsCurrent ||
        _loading ||
        _confirming ||
        receipt == null ||
        !receipt.scheduleSelectionRequired ||
        receipt.invoiceStatus != 'paid' ||
        receipt.courses.isEmpty) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(registrationRepositoryProvider);
      final groups = await repo.fetchPaidRegistrationGroups(widget.semester.id);
      if (!_scopeIsCurrent) return;
      final ids = receipt.courses.map((c) => c.id).toList(growable: false);
      final status = await repo.fetchMyRegistrationStatus(
        widget.semester.id,
        courseIds: ids,
      );
      if (!_scopeIsCurrent) return;
      if (_registered ||
          _receipt?.scheduleSelectionRequired != true ||
          _receipt?.invoiceStatus != 'paid') {
        setState(() => _loading = false);
        return;
      }
      _capacityDelay?.cancel();
      _capacitySubscription?.cancel();
      setState(() {
        _groups = groups;
        _groupId = null;
        _sectionId = null;
        _liveCapacity = null;
        _selectedCourseIds
          ..clear()
          ..addAll(ids);
        _choosingPaidSchedule = true;
        _loading = false;
      });
      _previewController.initialize(_previewSelection!, status);
    } catch (error) {
      if (!_scopeIsCurrent) return;
      setState(() {
        _loading = false;
        _error = error is AppException
            ? error.message
            : t.ui.registration.registration_details_could_not_be_refreshed;
      });
    }
  }

  Future<void> _confirmPaidSchedule() async {
    final group = _groupId;
    final section = _sectionId;
    if (!_scopeIsCurrent ||
        !_choosingPaidSchedule ||
        _confirming ||
        _receipt?.scheduleSelectionRequired != true ||
        _receipt?.invoiceStatus != 'paid' ||
        group == null ||
        section == null ||
        _preview.refreshing ||
        _preview.error != null ||
        !_capacityAvailable ||
        _timetableConflict ||
        _timetable.isEmpty) {
      return;
    }
    setState(() {
      _confirming = true;
      _error = null;
    });
    try {
      final outcome = await ref
          .read(registrationRepositoryProvider)
          .confirmPaidRegistrationTimetable(
            semesterId: widget.semester.id,
            groupId: group,
            sectionId: section,
          );
      if (!_scopeIsCurrent) return;
      if (outcome == RegistrationConfirmationStatus.registered) {
        setState(() {
          _confirmationStatus = outcome;
          _registered = true;
          _choosingPaidSchedule = false;
        });
      }
      await _reconcileReceipt();
    } catch (error) {
      if (!_scopeIsCurrent) return;
      await _reconcileReceipt();
      if (!_scopeIsCurrent || _registered) return;
      setState(
        () => _error = error is AppException
            ? error.message
            : t
                  .ui
                  .registration
                  .registration_could_not_be_completed_refresh_and_review_your,
      );
    } finally {
      if (_scopeIsCurrent) setState(() => _confirming = false);
    }
  }

  Widget _buildPaidSchedule(bool isGlass, bool isArabic) {
    final group = _selectedGroup;
    final ready =
        !_confirming &&
        !_preview.refreshing &&
        _preview.error == null &&
        _groupId != null &&
        _sectionId != null &&
        _capacityAvailable &&
        !_timetableConflict &&
        _timetable.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(t.ui.registration.weekly_timetable, isGlass),
        _line(t.invoices.paid, isGlass, icon: LucideIcons.receipt),
        for (final course
            in _receipt?.courses ?? const <TuitionRegistrationCourse>[])
          _line(
            '${course.code} · ${isArabic ? course.nameAr ?? course.nameEn : course.nameEn}',
            isGlass,
            icon: LucideIcons.bookOpen,
          ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        DropdownButtonFormField<String>(
          initialValue: _groupId,
          decoration: InputDecoration(
            labelText: t.ui.schedule_builder.main_group,
          ),
          items: _groups
              .map((g) => DropdownMenuItem(value: g.id, child: Text(g.name)))
              .toList(),
          onChanged: _confirming ? null : _selectGroup,
        ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        DropdownButtonFormField<String>(
          key: ValueKey(_groupId),
          initialValue: _sectionId,
          decoration: InputDecoration(labelText: t.enrollment.section),
          items: (group?.sections ?? const <RegistrationSectionChoice>[])
              .map(
                (section) => DropdownMenuItem(
                  value: section.id,
                  child: Text('${section.name} — ${section.availableSeats}'),
                ),
              )
              .toList(),
          onChanged: _confirming || group == null ? null : _selectSection,
        ),
        ..._previewFeedback(isGlass),
        if (_timetable.isNotEmpty)
          RegistrationWeeklyPreview(rows: _timetable, isArabic: isArabic)
        else
          _line(
            t
                .ui
                .registration
                .no_published_timetable_is_available_for_this_combination_yet,
            isGlass,
            icon: LucideIcons.calendarDays,
          ),
        if (_timetableConflict)
          _inlineError(
            t
                .ui
                .registration
                .published_timetable_conflict_registration_is_blocked_contact_academic_affairs,
            isGlass,
          ),
        if (_error != null) _inlineError(_error!, isGlass),
        const SizedBox(height: AppSpacing.sectionSpacing),
        FilledButton.icon(
          onPressed: ready ? _confirmPaidSchedule : null,
          icon: const Icon(LucideIcons.clipboardCheck),
          label: Text(t.ui.registration.submit_registration),
        ),
        OutlinedButton(
          onPressed: _confirming
              ? null
              : () {
                  _capacityDelay?.cancel();
                  _capacitySubscription?.cancel();
                  setState(() => _choosingPaidSchedule = false);
                },
          child: Text(t.shared.back),
        ),
        OutlinedButton(
          onPressed: _confirming ? null : _openPaidSchedule,
          child: Text(t.shared.retry),
        ),
      ],
    );
  }

  Widget _buildSelection(bool isGlass, bool isArabic) {
    final status = _status;
    final group = _selectedGroup;
    final section = _selectedSection;
    final fg = isGlass
        ? AppColors.white
        : Theme.of(context).colorScheme.onSurface;
    final statusSection = [
      _statusCard(isGlass, fg),
      ..._previewFeedback(isGlass),
      if (_confirmationNotice case final notice?)
        _confirmationStatusCard(notice, isGlass),
      if (_error != null) _inlineError(_error!, isGlass),
      const SizedBox(height: AppSpacing.fieldSpacing),
    ];
    if (_courses.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...statusSection,
          _line(
            t.courses.no_courses_available,
            isGlass,
            icon: LucideIcons.bookOpen,
          ),
        ],
      );
    }

    final selectedIdList = _selectedCourseIds.toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...statusSection,
        _sectionTitle(t.ui.registration.choose_courses, isGlass),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900 ? 2 : 1;
            final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: AppSpacing.gridSpacing,
              runSpacing: 4,
              children: [
                for (final course in _courses)
                  SizedBox(
                    width: width,
                    child: _courseCard(course, isGlass, isArabic),
                  ),
              ],
            );
          },
        ),
        if (!_courseFirst && _groups.isNotEmpty) ...[
          const SizedBox(height: 14),
          _sectionTitle(
            t.ui.registration.one_group_for_all_selected_courses,
            isGlass,
          ),
          DropdownButtonFormField<String>(
            initialValue: _groupId,
            decoration: InputDecoration(
              labelText: t.ui.schedule_builder.main_group,
            ),
            items: _groups
                .map((g) => DropdownMenuItem(value: g.id, child: Text(g.name)))
                .toList(),
            onChanged: _selectionLocked || _confirming ? null : _selectGroup,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _sectionId,
            decoration: InputDecoration(labelText: t.enrollment.section),
            items: (group?.sections ?? const [])
                .map(
                  (s) => DropdownMenuItem(
                    value: s.id,
                    child: Text(
                      s.id == _sectionId
                          ? '${s.name} — $_registeredCount/$_sectionCapacity'
                          : '${s.name} — ${s.registeredCount}/${s.capacity}',
                    ),
                  ),
                )
                .toList(),
            onChanged: _selectionLocked || _confirming ? null : _selectSection,
          ),
          if (section != null) ...[
            const SizedBox(height: 8),
            _line(
              t.ui.formats.remaining_seats(value: (_availableSeats).toString()),
              isGlass,
              icon: LucideIcons.users,
              color: _availableSeats == 0
                  ? HorusSemanticColors.of(context).danger
                  : null,
            ),
          ],
        ],
        const SizedBox(height: AppSpacing.fieldSpacing),
        _line(
          t.ui.formats.selected_credits(
            value1: _selectedCredits.toString(),
            value2: (status?.maximumCredits ?? '—').toString(),
            minimum: (status?.minimumCredits ?? '—').toString(),
          ),
          isGlass,
          icon: LucideIcons.bookOpen,
        ),
        if (status?.maximumCredits case final max? when max > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LinearProgressIndicator(
              value: (_selectedCredits / max).clamp(0.0, 1.0).toDouble(),
              semanticsLabel: t.ui.formats.selected_credits(
                value1: _selectedCredits.toString(),
                value2: max.toString(),
                minimum: (status?.minimumCredits ?? '—').toString(),
              ),
              color: _selectedCredits > max
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
          ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        if (!_courseFirst) ...[
          _sectionTitle(t.ui.registration.live_timetable_preview, isGlass),
          if (_selectedCourseIds.isEmpty)
            _line(
              t.ui.registration.select_courses_to_preview_the_timetable,
              isGlass,
              icon: LucideIcons.calendarDays,
            )
          else if (_timetable.isEmpty)
            _line(
              t
                  .ui
                  .registration
                  .no_published_timetable_is_available_for_this_combination_yet,
              isGlass,
              icon: LucideIcons.calendarDays,
              color: AppColors.gold500,
            )
          else
            RegistrationWeeklyPreview(rows: _timetable, isArabic: isArabic),
          if (_timetableConflict)
            _inlineError(
              t
                  .ui
                  .registration
                  .published_timetable_conflict_registration_is_blocked_contact_academic_affairs,
              isGlass,
            ),
        ],
        const SizedBox(height: AppSpacing.sectionSpacing),
        FilledButton.icon(
          onPressed:
              !_validCredits ||
                  _selectedCourseIds.isEmpty ||
                  (!_courseFirst &&
                      (group == null ||
                          section == null ||
                          !_capacityAvailable ||
                          _timetable.isEmpty ||
                          _timetableConflict))
              ? null
              : () => setState(() => _reviewing = true),
          icon: const Icon(LucideIcons.clipboardCheck),
          label: Text(t.ui.registration.review_registration),
        ),
        if (selectedIdList.isNotEmpty &&
            status != null &&
            !status.canConfirm &&
            !_priorityOpen)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              status.priorityApplies && status.status == 'priority_not_open'
                  ? t
                        .ui
                        .registration
                        .confirmation_is_locked_until_the_server_authorized_priority_window
                  : _windowLabel(),
              textAlign: TextAlign.center,
              style: TextStyle(color: fg.withValues(alpha: .65)),
            ),
          ),
      ],
    );
  }

  Iterable<Widget> _previewFeedback(bool isGlass) sync* {
    final preview = _preview;
    if (preview.refreshing && !preview.backgroundRefresh) {
      yield Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: LinearProgressIndicator(
          semanticsLabel: t.ui.registration.refreshing_registration_details,
        ),
      );
    }
    if (preview.error case final error?) {
      yield _inlineError(
        error is AppException
            ? error.message
            : t.ui.registration.registration_details_could_not_be_refreshed,
        isGlass,
      );
      yield TextButton(
        onPressed: () => _refreshTimetableAndWindow(forceTimetable: true),
        child: Text(t.shared.retry),
      );
    }
  }

  String? get _confirmationNotice => switch (_confirmationStatus) {
    RegistrationConfirmationStatus.pendingPayment =>
      t.ui.registration.awaiting_tuition_payment,
    RegistrationConfirmationStatus.paidPendingRegistration =>
      t.ui.registration.paid_registration_pending,
    RegistrationConfirmationStatus.paymentReview =>
      t.ui.registration.tuition_payment_under_review,
    RegistrationConfirmationStatus.holdExpired =>
      t.ui.registration.registration_hold_expired,
    RegistrationConfirmationStatus.registered || null => null,
  };

  Widget _confirmationStatusCard(String notice, bool isGlass) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      liveRegion: true,
      child: _line(notice, isGlass, icon: LucideIcons.receipt),
    ),
  );

  Widget _buildReview(bool isGlass, bool isArabic) {
    final status = _status;
    final group = _selectedGroup;
    final section = _selectedSection;
    final canSubmit =
        _priorityOpen &&
        _validCredits &&
        (_courseFirst ||
            (group != null &&
                section != null &&
                _capacityAvailable &&
                !_timetableConflict &&
                _timetable.isNotEmpty)) &&
        _selectedCourses.isNotEmpty &&
        !_confirming &&
        !_selectionLocked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(t.ui.registration.review_before_confirming, isGlass),
        _statusCard(
          isGlass,
          isGlass ? AppColors.white : Theme.of(context).colorScheme.onSurface,
        ),
        ..._previewFeedback(isGlass),
        _line(
          t.ui.formats.semester_label(value: (_semesterCode ?? '—').toString()),
          isGlass,
          icon: LucideIcons.calendar,
        ),
        if (!_courseFirst)
          _line(
            t.ui.formats.selected_group_section(
              value1: (group?.name ?? '—').toString(),
              value2: (section?.name ?? '—').toString(),
            ),
            isGlass,
            icon: LucideIcons.users,
          ),
        _line(
          t.ui.formats.allowed_credits(
            minimum: (status?.minimumCredits ?? '—').toString(),
            maximum: (status?.maximumCredits ?? '—').toString(),
            selected: _selectedCredits.toString(),
          ),
          isGlass,
          icon: LucideIcons.bookOpen,
        ),
        if (!_courseFirst)
          _line(
            t.ui.formats.capacity_remaining(
              value1: (_registeredCount).toString(),
              value2: (_sectionCapacity).toString(),
              value3: (_availableSeats).toString(),
            ),
            isGlass,
            icon: LucideIcons.users,
          ),
        const SizedBox(height: 12),
        for (final course in _selectedCourses)
          _line(
            _courseFirst
                ? '${course.code} · ${isArabic ? (course.nameAr ?? course.name) : course.name} · ${t.ui.formats.credit_hours(value: course.credits.toString())}'
                : t.ui.formats.course_registration_summary(
                    value1: (course.code).toString(),
                    value2:
                        (isArabic
                                ? (course.nameAr ?? course.name)
                                : course.name)
                            .toString(),
                    value3: (course.credits).toString(),
                    value4: (group?.name).toString(),
                    value5: (section?.name).toString(),
                  ),
            isGlass,
            icon: LucideIcons.bookOpen,
          ),
        const SizedBox(height: 14),
        if (!_courseFirst) ...[
          _sectionTitle(t.ui.registration.weekly_timetable, isGlass),
          RegistrationWeeklyPreview(rows: _timetable, isArabic: isArabic),
        ],
        if (_error != null) _inlineError(_error!, isGlass),
        const SizedBox(height: 18),
        if (_confirmationNotice case final notice?)
          _confirmationStatusCard(notice, isGlass),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _confirming
                    ? null
                    : () => setState(() => _reviewing = false),
                child: Text(t.ui.registration.back_to_edit),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: canSubmit ? _confirm : null,
                icon: _confirming
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(LucideIcons.lockKeyhole),
                label: Text(
                  _confirming
                      ? t.ui.registration.confirming
                      : t.ui.registration.submit_registration,
                ),
              ),
            ),
          ],
        ),
        if (!canSubmit)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              _priorityOpen
                  ? t
                        .ui
                        .registration
                        .resolve_the_credit_capacity_or_timetable_requirement_before_confirmation
                  : _windowLabel(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.gold500),
            ),
          ),
      ],
    );
  }

  String _formatWindowDateTime(DateTime? timestamp) {
    if (timestamp == null) return '—';
    final local = timestamp.toLocal();
    return t.ui.formats.registration_window_date_time(
      date: MaterialLocalizations.of(context).formatCompactDate(local),
      time: TimeOfDay.fromDateTime(local).format(context),
    );
  }

  Widget _statusCard(bool isGlass, Color foreground) {
    final status = _status;
    final open = status?.maximumCredits != null && _priorityOpen;
    final stateColor = open
        ? HorusSemanticColors.of(context).success
        : AppColors.gold500;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassContainer(
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    open ? LucideIcons.circleCheck : LucideIcons.clock3,
                    color: stateColor,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _windowLabel(),
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        color: stateColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _compactLine(
                t.ui.registration.your_gpa,
                status?.officialCumulativeGpa?.toStringAsFixed(2) ??
                    t.ui.registration.pending_publication,
                foreground,
              ),
              if (status?.priorityApplies != false)
                _compactLine(
                  t.ui.registration.priority_tier,
                  status?.priorityTier == null
                      ? '—'
                      : t.ui.formats.priority_tier(
                          value: (status!.priorityTier).toString(),
                        ),
                  foreground,
                ),
              _compactLine(
                t.ui.registration.opens,
                _formatWindowDateTime(status?.priorityOpensAt),
                foreground,
              ),
              _compactLine(
                t.ui.registration.closes,
                _formatWindowDateTime(status?.registrationClosesAt),
                foreground,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _courseCard(Course course, bool isGlass, bool isArabic) {
    final locked = _prerequisiteLocks[course.id] == true;
    final selected = _selectedCourseIds.contains(course.id);
    final fg = isGlass
        ? AppColors.white
        : Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassContainer(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: AppColors.transparent,
          child: CheckboxListTile(
            value: selected,
            onChanged: locked || _selectionLocked || _confirming
                ? null
                : (_) => _toggleCourse(course),
            title: Text(
              '${course.code} — ${isArabic ? (course.nameAr ?? course.name) : course.name}',
              style: GoogleFonts.outfit(color: fg, fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.ui.formats.credit_hours(value: (course.credits).toString()),
                  style: TextStyle(color: fg.withValues(alpha: .7)),
                ),
                if (locked)
                  ...(_missingPrerequisites[course.id] ?? []).map(
                    (p) => Text(
                      t.ui.formats.prerequisite_required(
                        value1: (p.code).toString(),
                        value2: (isArabic ? (p.nameAr ?? p.nameEn) : p.nameEn)
                            .toString(),
                      ),
                      style: const TextStyle(color: AppColors.gold500),
                    ),
                  ),
              ],
            ),
            secondary: Icon(
              locked ? LucideIcons.lockKeyhole : LucideIcons.bookOpen,
              color: locked ? AppColors.gold500 : fg,
            ),
            activeColor: isGlass
                ? AppColors.white
                : Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _compactLine(String label, String value, Color color) => Padding(
    padding: const EdgeInsets.only(top: 5),
    child: Row(
      children: [
        SizedBox(
          width: 118,
          child: Text(
            label,
            style: TextStyle(color: color.withValues(alpha: .65)),
          ),
        ),
        Expanded(
          child: Text(value, style: TextStyle(color: color)),
        ),
      ],
    ),
  );

  Widget _sectionTitle(String text, bool isGlass) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isGlass
            ? AppColors.white
            : Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );

  Widget _line(String text, bool isGlass, {IconData? icon, Color? color}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GlassContainer(
          borderRadius: BorderRadius.circular(12),
          child: ListTile(
            dense: true,
            leading: icon == null ? null : Icon(icon, color: color),
            title: Text(
              text,
              style: TextStyle(
                color:
                    color ??
                    (isGlass
                        ? AppColors.white
                        : Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ),
        ),
      );

  Widget _inlineError(String text, bool isGlass) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: HorusSemanticColors.of(context).danger.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: HorusSemanticColors.of(context).danger.withValues(alpha: .45),
      ),
    ),
    child: Text(
      text,
      style: TextStyle(color: HorusSemanticColors.of(context).danger),
    ),
  );

  Widget _messageCard(
    String text,
    bool isGlass, {
    IconData icon = LucideIcons.info,
    VoidCallback? retry,
  }) => GlassContainer(
    borderRadius: BorderRadius.circular(18),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, size: 42),
          const SizedBox(height: 14),
          Text(text, textAlign: TextAlign.center),
          if (retry != null)
            TextButton(onPressed: retry, child: Text(t.students.retry)),
        ],
      ),
    ),
  );
}
