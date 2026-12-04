import 'package:horus/features/academic/data/models/course_mapper.dart';
import 'dart:convert';
import 'package:horus/features/enrollment/data/repositories/registration_window_realtime.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/enrollment/data/models/registration_capacity.dart';
import 'package:horus/features/enrollment/data/models/registration_models.dart';
import 'package:horus/features/enrollment/data/models/tuition_registration_receipt.dart';
import 'package:horus/features/enrollment/domain/registration_group_draft.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final registrationRepositoryProvider = Provider((ref) {
  return RegistrationRepository(ref.watch(supabaseClientProvider));
});

class RegistrationRepository {
  final SupabaseClient _supabase;

  RegistrationRepository(this._supabase);

  Future<List<Course>> fetchScheduledCourses(String semesterId) async {
    try {
      final sectionRows = await _supabase
          .from('course_sections')
          .select('course_id')
          .eq('semester_id', semesterId);
      final ids = (sectionRows as List)
          .map(
            (row) => DbRow(
              row,
              context: 'course_sections',
            ).requiredString('course_id'),
          )
          .toSet()
          .toList();
      if (ids.isEmpty) return const [];
      final rows = await _supabase
          .from('courses')
          .select('''
            id,code,name_en,name_ar,description,credit_hours,department_id,is_active,
            course_prerequisites!course_prerequisites_course_id_fkey(
              minimum_grade,
              prerequisite_course:courses!course_prerequisites_prerequisite_course_id_fkey(
                id,code,name_en,name_ar
              )
            )
          ''')
          .inFilter('id', ids)
          .eq('is_active', true)
          .order('code');
      return (rows as List)
          .map((row) => CourseMapper.fromJson(Map<String, dynamic>.from(row)))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<RegistrationWindowStatus> fetchMyRegistrationStatus(
    String semesterId, {
    List<String> courseIds = const [],
  }) async {
    try {
      final result = await _supabase.rpc(
        'get_my_registration_status',
        params: {'p_semester_id': semesterId, 'p_course_ids': courseIds},
      );
      return RegistrationWindowStatus.fromJson(
        Map<String, dynamic>.from(result as Map),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<TuitionRegistrationReceipt?> fetchMyTuitionRegistrationReceipt(
    String semesterId,
  ) async {
    try {
      final result = await _supabase.rpc(
        'get_my_tuition_registration',
        params: {'p_semester_id': semesterId},
      );
      final row = DbRow(result, context: 'get_my_tuition_registration');
      if (row.requiredString('status') == 'not_submitted') return null;
      return TuitionRegistrationReceipt.fromRow(row);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<RegistrationConfirmationStatus?> fetchMyTuitionRegistrationStatus(
    String semesterId,
  ) async {
    try {
      final result = await _supabase.rpc(
        'get_my_tuition_registration',
        params: {'p_semester_id': semesterId},
      );
      final row = DbRow(result, context: 'get_my_tuition_registration');
      final status = row.requiredString('status');
      return status == 'not_submitted'
          ? null
          : RegistrationConfirmationStatus.fromWire(status);
    } on PostgrestException catch (error, stackTrace) {
      // Older servers do not expose this read-only RPC.
      if (error.code == 'PGRST202') return null;
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<RegistrationGroupChoice>> fetchRegistrationGroups(
    String semesterId,
  ) async {
    try {
      final groups = await _supabase
          .from('registration_groups')
          .select('id,semester_id,name,capacity')
          .eq('semester_id', semesterId)
          .order('name');
      final result = <RegistrationGroupChoice>[];
      for (final raw in groups as List) {
        final group = Map<String, dynamic>.from(raw);
        final groupId = group['id'] as String;
        final rows = await _supabase
            .from('registration_section_availability')
            .select(
              'section_id,group_id,section_name,capacity,registered_count,available_seats',
            )
            .eq('group_id', groupId)
            .order('section_name');
        final sections = (rows as List)
            .map(
              (row) => RegistrationSectionChoice.fromJson(
                Map<String, dynamic>.from(row),
              ),
            )
            .toList();
        result.add(RegistrationGroupChoice.fromJson(group, sections));
      }
      return result;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> fetchSelectedTimetable({
    required String semesterId,
    required String groupId,
    required String sectionId,
    required List<String> courseIds,
  }) async {
    if (courseIds.isEmpty) return const [];
    try {
      final rows = await _supabase
          .from('schedules')
          .select('''
            id,course_id,day,start_time,end_time,schedule_type,room,building,
            registration_group_id,registration_section_id,
            course:courses!inner(id,code,name_en,name_ar,professor_id,professor:profiles!courses_professor_id_fkey(full_name)),
            assigned_professor:profiles!schedules_professor_id_fkey(full_name),
            teaching_assistant:profiles!schedules_teaching_assistant_id_fkey(full_name)
          ''')
          .eq('semester_id', semesterId)
          .eq('registration_group_id', groupId)
          .inFilter('course_id', courseIds)
          .order('day')
          .order('start_time');
      return (rows as List)
          .where((raw) {
            final row = Map<String, dynamic>.from(raw);
            final selectedSection = row['registration_section_id'] as String?;
            return selectedSection == null || selectedSection == sectionId;
          })
          .map((row) => Map<String, dynamic>.from(row))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Stream<List<RegistrationCapacity>> watchSectionAvailability(
    String sectionId,
  ) => _supabase
      .from('registration_capacity_events')
      .stream(primaryKey: ['section_id'])
      .eq('section_id', sectionId)
      .map((rows) => rows.map(RegistrationCapacity.fromJson).toList());

  /// Changes are only invalidation signals; the registration RPC remains
  /// authoritative for eligibility, priority and the effective window.
  Stream<int> watchRegistrationWindowChanges({
    required String userId,
    required String collegeId,
    required String semesterId,
  }) => registrationWindowChanges(
    _supabase,
    userId: userId,
    collegeId: collegeId,
    semesterId: semesterId,
  );

  Future<RegistrationConfirmationStatus> confirmStudentRegistration({
    required String semesterId,
    required String groupId,
    required String sectionId,
    required List<String> courseIds,
  }) async {
    try {
      final result = await _supabase.rpc(
        'confirm_student_registration',
        params: {
          'p_semester_id': semesterId,
          'p_group_id': groupId,
          'p_section_id': sectionId,
          'p_course_ids': courseIds,
        },
      );
      final row = DbRow(result, context: 'confirm_student_registration');
      return RegistrationConfirmationStatus.fromWire(
        row.requiredString('status'),
      );
    } on PostgrestException catch (error, stackTrace) {
      final mapped = _registrationException(error);
      Error.throwWithStackTrace(mapped, stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<RegistrationConfirmationStatus> beginCourseFirstRegistration({
    required String semesterId,
    required List<String> courseIds,
  }) => _submitRegistrationPhase('begin_course_first_registration', {
    'p_semester_id': semesterId,
    'p_course_ids': courseIds,
  });

  Future<RegistrationConfirmationStatus> confirmPaidRegistrationTimetable({
    required String semesterId,
    required String groupId,
    required String sectionId,
  }) => _submitRegistrationPhase('confirm_paid_registration_timetable', {
    'p_semester_id': semesterId,
    'p_group_id': groupId,
    'p_section_id': sectionId,
  });

  Future<RegistrationConfirmationStatus> _submitRegistrationPhase(
    String rpc,
    Map<String, dynamic> params,
  ) async {
    try {
      final result = await _supabase.rpc(rpc, params: params);
      return RegistrationConfirmationStatus.fromWire(
        DbRow(result, context: rpc).requiredString('status'),
      );
    } on PostgrestException catch (error, stackTrace) {
      Error.throwWithStackTrace(_registrationException(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<RegistrationGroupChoice>> fetchPaidRegistrationGroups(
    String semesterId,
  ) async {
    try {
      final rows = await _supabase.rpc(
        'get_paid_registration_groups',
        params: {'p_semester_id': semesterId},
      );
      return (rows as List).map((raw) {
        final group = Map<String, dynamic>.from(raw as Map);
        final sections = (group['sections'] as List).map((section) {
          return RegistrationSectionChoice.fromJson(
            Map<String, dynamic>.from(section as Map),
          );
        }).toList();
        return RegistrationGroupChoice.fromJson(group, sections);
      }).toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> fetchPaidRegistrationTimetable({
    required String semesterId,
    required String groupId,
    required String sectionId,
  }) async {
    try {
      final rows = await _supabase.rpc(
        'get_paid_registration_timetable',
        params: {
          'p_semester_id': semesterId,
          'p_group_id': groupId,
          'p_section_id': sectionId,
        },
      );
      return (rows as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> fetchManagerCourses(
    String semesterId,
  ) async {
    try {
      final rows = await _supabase.rpc(
        'get_schedule_builder_courses',
        params: {'p_semester_id': semesterId},
      );
      return (rows as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> fetchManagerGroups(
    String semesterId,
  ) async {
    try {
      final rows = await _supabase.rpc(
        'get_schedule_builder_groups',
        params: {'p_semester_id': semesterId},
      );
      return (rows as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> fetchManagerSections(
    String groupId,
  ) async {
    try {
      final rows = await _supabase.rpc(
        'get_schedule_builder_sections',
        params: {'p_group_id': groupId},
      );
      return (rows as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> fetchTeachingAssistants(
    String courseId,
  ) async {
    try {
      final rows = await _supabase.rpc(
        'get_schedule_builder_teaching_assistants',
        params: {'p_course_id': courseId},
      );
      return (rows as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> fetchRegistrationPriorityBands(
    String collegeId,
  ) async {
    try {
      final rows = await _supabase.rpc(
        'get_registration_priority_bands',
        params: {'p_college_id': collegeId},
      );
      return (rows as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> setRegistrationPriorityBands({
    required String collegeId,
    required List<Map<String, Object>> bands,
  }) async {
    try {
      await _supabase.rpc(
        'set_registration_priority_bands',
        params: {'p_college_id': collegeId, 'p_bands': bands},
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> publishRegistrationPrioritySnapshot({
    required String semesterId,
    required String collegeId,
  }) async {
    try {
      await _supabase.rpc(
        'publish_registration_priority_snapshot',
        params: {'p_semester_id': semesterId, 'p_college_id': collegeId},
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> saveRegistrationWindow({
    required String semesterId,
    required String collegeId,
    String? departmentId,
    String? courseId,
    required DateTime opensAt,
    required DateTime closesAt,
  }) async {
    try {
      await _supabase.rpc(
        'save_registration_window',
        params: {
          'p_semester_id': semesterId,
          'p_college_id': collegeId,
          'p_department_id': departmentId,
          'p_course_id': courseId,
          'p_opens_at': opensAt.toUtc().toIso8601String(),
          'p_closes_at': closesAt.toUtc().toIso8601String(),
        },
      );
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'P0001' &&
          (error.message == 'conflict' ||
              error.message == 'registration_window_active_start_locked')) {
        Error.throwWithStackTrace(
          MappedAppException(
            kind: AppErrorKind.conflict,
            code: 'REGISTRATION-WINDOW-STARTED',
            message: t.ui.schedule_builder.registration_window_has_started,
            cause: error,
          ),
          stackTrace,
        );
      }
      if (error.code == 'P0001' && error.message == 'course_unavailable') {
        Error.throwWithStackTrace(
          MappedAppException(
            kind: AppErrorKind.conflict,
            code: 'REGISTRATION-WINDOW-PREREQUISITE',
            message: t.ui.schedule_builder.registration_window_prerequisite,
            cause: error,
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<String> createRegistrationGroup({
    required String semesterId,
    required String collegeId,
    required String name,
    required int capacity,
    required List<String> sectionNames,
    List<int>? sectionCapacities,
  }) async {
    try {
      return await _supabase.rpc(
            sectionCapacities == null
                ? 'create_registration_group'
                : 'create_registration_group_with_sections',
            params: {
              'p_semester_id': semesterId,
              'p_college_id': collegeId,
              'p_name': name,
              'p_capacity': capacity,
              'p_section_names': sectionNames,
              'p_section_capacities': ?sectionCapacities,
            },
          )
          as String;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<RegistrationGroupAllocation?> fetchGroupAllocations(
    String groupId,
  ) async {
    try {
      final result = await _supabase.rpc(
        'get_registration_group_allocations',
        params: {'p_group_id': groupId},
      );
      if (result == null) return null;
      final row = DbRow(result, context: 'registration group allocation');
      final sections = (row['sections'] as List).map(DbRow.new).toList();
      return RegistrationGroupAllocation(
        id: row.requiredString('id'),
        draft: RegistrationGroupDraft(
          name: row.requiredString('name'),
          capacity: row.requiredInt('capacity'),
          sections: sections.map(
            (section) => RegistrationSectionDraft(
              name: section.requiredString('name'),
              capacity: section.requiredInt('capacity'),
            ),
          ),
        ),
        sectionIds: sections.map((section) => section.requiredString('id')),
      );
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'PGRST202') return null;
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> updateGroupAllocations(
    RegistrationGroupAllocation original,
    RegistrationGroupDraft edited,
  ) async {
    try {
      await _supabase.rpc(
        'set_registration_group_allocations',
        params: {
          'p_group_id': original.id,
          'p_expected_capacity': original.draft.capacity,
          'p_capacity': edited.capacity,
          'p_section_ids': original.sectionIds,
          'p_expected_section_capacities': [
            for (final section in original.draft.sections) section.capacity,
          ],
          'p_section_capacities': [
            for (final section in edited.sections) section.capacity,
          ],
        },
      );
    } on PostgrestException catch (error, stackTrace) {
      if (error.message == 'capacity_below_occupancy') {
        throw ValidationException(
          code: 'GROUP-CAPACITY-OCCUPIED',
          message: t.registration_group_editor.capacity_below_occupancy,
        );
      }
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> fetchManagerSchedule(
    String groupId,
  ) async {
    try {
      final rows = await _supabase
          .from('schedules')
          .select(
            'id,course_id,day,start_time,end_time,schedule_type,room,building,registration_section_id,course:courses!inner(code,name_en)',
          )
          .eq('registration_group_id', groupId)
          .order('day')
          .order('start_time');
      return (rows as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<String>> previewScheduleConflicts({
    required String courseId,
    required String semesterId,
    required String groupId,
    required String? sectionId,
    required String day,
    required String startTime,
    required String endTime,
    required String professorId,
    String? teachingAssistantId,
    String? room,
    String? building,
  }) async {
    try {
      final result = await _supabase.rpc(
        'preview_schedule_conflicts',
        params: {
          'p_course_id': courseId,
          'p_semester_id': semesterId,
          'p_group_id': groupId,
          'p_section_id': sectionId,
          'p_day': day,
          'p_start_time': startTime,
          'p_end_time': endTime,
          'p_professor_id': professorId,
          'p_teaching_assistant_id': teachingAssistantId,
          'p_room': room,
          'p_building': building,
        },
      );
      return (result as List).map((cause) => cause.toString()).toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> previewScheduleTimeSlots({
    required String courseId,
    required String semesterId,
    required String groupId,
    required String? sectionId,
    required String day,
    required int durationMinutes,
    required String professorId,
    String? teachingAssistantId,
    String? room,
    String? building,
  }) async {
    try {
      final rows = await _supabase.rpc(
        'preview_schedule_time_slots',
        params: {
          'p_course_id': courseId,
          'p_semester_id': semesterId,
          'p_group_id': groupId,
          'p_section_id': sectionId,
          'p_day': day,
          'p_duration_minutes': durationMinutes,
          'p_professor_id': professorId,
          'p_teaching_assistant_id': teachingAssistantId,
          'p_room': room,
          'p_building': building,
        },
      );
      return (rows as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<String> saveScheduleSlot({
    String? scheduleId,
    required String courseId,
    required String semesterId,
    required String groupId,
    required String? sectionId,
    required String day,
    required String startTime,
    required String endTime,
    required String scheduleType,
    required String professorId,
    String? teachingAssistantId,
    String? room,
    String? building,
  }) async {
    try {
      return await _supabase.rpc(
            'save_schedule_slot',
            params: {
              'p_schedule_id': scheduleId,
              'p_course_id': courseId,
              'p_semester_id': semesterId,
              'p_group_id': groupId,
              'p_section_id': sectionId,
              'p_day': day,
              'p_start_time': startTime,
              'p_end_time': endTime,
              'p_schedule_type': scheduleType,
              'p_professor_id': professorId,
              'p_teaching_assistant_id': teachingAssistantId,
              'p_room': room,
              'p_building': building,
            },
          )
          as String;
    } on PostgrestException catch (error, stackTrace) {
      Error.throwWithStackTrace(_registrationException(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> deleteScheduleSlot(String scheduleId) async {
    try {
      await _supabase.rpc(
        'delete_schedule_slot',
        params: {'p_schedule_id': scheduleId},
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  RegistrationAppException _registrationException(PostgrestException error) {
    final failure = switch (error.message) {
      'registration_closed' => RegistrationFailure.registrationClosed,
      'priority_window_not_open' => RegistrationFailure.priorityWindowNotOpen,
      'prerequisite_missing' => RegistrationFailure.prerequisiteMissing,
      'below_minimum_credits' => RegistrationFailure.belowMinimumCredits,
      'above_maximum_credits' => RegistrationFailure.aboveMaximumCredits,
      'section_full' || 'group_full' => RegistrationFailure.sectionFull,
      'group_mismatch' => RegistrationFailure.groupMismatch,
      'section_mismatch' => RegistrationFailure.sectionMismatch,
      'schedule_conflict' => RegistrationFailure.scheduleConflict,
      'schedule_data_invalid' => RegistrationFailure.scheduleDataInvalid,
      'already_registered' => RegistrationFailure.alreadyRegistered,
      'course_unavailable' => RegistrationFailure.courseUnavailable,
      'unauthorized' => RegistrationFailure.unauthorized,
      'forbidden' => RegistrationFailure.forbidden,
      'conflict' => RegistrationFailure.conflict,
      _ => RegistrationFailure.unknown,
    };
    final details = switch (failure) {
      RegistrationFailure.priorityWindowNotOpen ||
      RegistrationFailure.belowMinimumCredits ||
      RegistrationFailure.aboveMaximumCredits => _failureDetails(error.details),
      _ => null,
    };
    final opensAtValue = details?['opens_at'];
    final opensAt =
        failure == RegistrationFailure.priorityWindowNotOpen &&
            opensAtValue is String
        ? DateTime.tryParse(opensAtValue)?.toUtc()
        : null;
    final kind = switch (failure) {
      RegistrationFailure.unauthorized => AppErrorKind.unauthorized,
      RegistrationFailure.forbidden => AppErrorKind.forbidden,
      RegistrationFailure.belowMinimumCredits ||
      RegistrationFailure.aboveMaximumCredits => AppErrorKind.validation,
      RegistrationFailure.registrationClosed ||
      RegistrationFailure.priorityWindowNotOpen ||
      RegistrationFailure.prerequisiteMissing ||
      RegistrationFailure.sectionFull ||
      RegistrationFailure.groupMismatch ||
      RegistrationFailure.sectionMismatch ||
      RegistrationFailure.scheduleConflict ||
      RegistrationFailure.scheduleDataInvalid ||
      RegistrationFailure.alreadyRegistered ||
      RegistrationFailure.courseUnavailable ||
      RegistrationFailure.conflict => AppErrorKind.conflict,
      RegistrationFailure.network => AppErrorKind.network,
      RegistrationFailure.unknown => AppErrorKind.unknown,
    };
    return RegistrationAppException(
      failure: failure,
      kind: kind,
      code: 'REG-${failure.name.toUpperCase()}',
      message: _safeFailureMessage(failure, details),
      opensAt: opensAt,
      cause: error,
    );
  }

  Map<String, dynamic>? _failureDetails(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is! String) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  String _safeFailureMessage(
    RegistrationFailure failure,
    Map<String, dynamic>? details,
  ) {
    final minimum = details?['minimum'];
    final maximum = details?['maximum'];
    if (failure == RegistrationFailure.belowMinimumCredits &&
        minimum is int &&
        minimum >= 0) {
      return t.registration_failures.belowPolicyMinimum(
        credits: minimum.toString(),
      );
    }
    if (failure == RegistrationFailure.aboveMaximumCredits &&
        maximum is int &&
        maximum >= 0) {
      return t.registration_failures.abovePolicyMaximum(
        credits: maximum.toString(),
      );
    }
    final key = failure == RegistrationFailure.scheduleDataInvalid
        ? RegistrationFailure.scheduleConflict.name
        : failure.name;
    return t['registration_failures.$key'];
  }

  Future<List<Course>> fetchCoursesBySemester(String semester) async {
    final response = await _supabase
        .from('courses')
        .select('''
          id,code,name_en,name_ar,description,credit_hours,department_id,is_active,
          course_prerequisites!course_prerequisites_course_id_fkey(
            minimum_grade,
            prerequisite_course:courses!course_prerequisites_prerequisite_course_id_fkey(
              id, code, name_en, name_ar
            )
          )
        ''')
        .eq('is_active', true);
    return (response as List)
        .map((json) => CourseMapper.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<String>> fetchAvailableSections(String semester) async {
    final response = await _supabase
        .from('course_sections')
        .select('name')
        .eq('semester', semester);

    final names = (response as List)
        .map((e) => DbRow(e, context: 'course_sections').requiredString('name'))
        .toSet()
        .toList();
    names.sort();
    return names;
  }

  Future<List<ScheduleOption>> fetchSectionsByCourse(
    String courseId,
    String semester,
  ) async {
    final response = await _supabase
        .from('schedules')
        .select(
          'id,course_id,day,start_time,end_time,semester,room,building,section_name,sub_section_name',
        )
        .eq('course_id', courseId)
        .eq('semester', semester);

    return (response as List)
        .map((row) => ScheduleOption.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<List<String>> fetchSubSections(
    String semester,
    String sectionName,
  ) async {
    final sectionsResp = await _supabase
        .from('course_sections')
        .select('id')
        .eq('semester', semester)
        .eq('name', sectionName);

    if ((sectionsResp as List).isEmpty) return [];

    final sectionIds = (sectionsResp as List)
        .map(
          (row) => DbRow(row, context: 'course_sections').requiredString('id'),
        )
        .toList();

    final subSectionsResp = await _supabase
        .from('course_sub_sections')
        .select('name')
        .inFilter('section_id', sectionIds);

    final names = (subSectionsResp as List)
        .map(
          (row) =>
              DbRow(row, context: 'course_sub_sections').requiredString('name'),
        )
        .toSet()
        .toList();
    names.sort();
    return names;
  }

  Future<StudentRegistration?> getStudentRegistration(
    String studentId,
    String semester,
  ) async {
    final response = await _supabase
        .from('student_registrations')
        .select(
          'id,student_id,semester,section_name,sub_section_name,registered_at',
        )
        .eq('student_id', studentId)
        .eq('semester', semester)
        .maybeSingle();

    if (response == null) return null;
    return StudentRegistration.fromJson(response);
  }

  Future<List<CompletedCourseGrade>> getTranscript(String studentId) async {
    final response = await _supabase
        .from('grades')
        .select('total, courses(code)')
        .eq('student_id', studentId)
        .eq('is_published', true);
    return (response as List)
        .map(
          (row) =>
              CompletedCourseGrade.fromJson(Map<String, dynamic>.from(row)),
        )
        .toList();
  }

  Future<Map<String, bool>> checkPrerequisites(
    String studentId,
    List<Course> courses,
  ) async {
    final missing = await getUnsatisfiedPrerequisites(studentId, courses);
    return {
      for (final course in courses)
        course.id: (missing[course.id] ?? const []).isNotEmpty,
    };
  }

  Future<Map<String, List<CoursePrerequisite>>> getUnsatisfiedPrerequisites(
    String studentId,
    List<Course> courses,
  ) async {
    final transcript = await getTranscript(studentId);
    final gradesByCourseCode = <String, double>{};
    for (final grade in transcript) {
      final code = grade.courseCode;
      final total = grade.total;
      if (code != null && total != null) {
        final previous = gradesByCourseCode[code];
        if (previous == null || total > previous) {
          gradesByCourseCode[code] = total;
        }
      }
    }

    return {
      for (final course in courses)
        course.id: course.prerequisites
            .where((prerequisite) {
              final grade = gradesByCourseCode[prerequisite.code];
              return grade == null || grade < prerequisite.minimumGrade;
            })
            .toList(growable: false),
    };
  }

  Future<void> registerStudent(
    String studentId,
    String semester,
    String sectionName,
    String subSectionName,
  ) async {
    await _supabase.from('student_registrations').upsert({
      'student_id': studentId,
      'semester': semester,
      'section_name': sectionName,
      'sub_section_name': subSectionName,
      'registered_at': DateTime.now().toIso8601String(),
    }, onConflict: 'student_id, semester');
  }

  Future<void> registerCourseSections(
    String studentId,
    String semester,
    List<RegistrationCourseSelection> registrations,
  ) async {
    await _supabase
        .from('student_course_registrations')
        .delete()
        .eq('student_id', studentId)
        .eq('semester', semester);

    if (registrations.isEmpty) return;

    await _supabase
        .from('student_course_registrations')
        .insert(
          registrations
              .map(
                (registration) => {
                  'student_id': studentId,
                  'course_id': registration.courseId,
                  'semester': semester,
                  'section_name': registration.sectionName,
                  'sub_section_name': registration.subSectionName,
                  'registered_at': DateTime.now().toIso8601String(),
                },
              )
              .toList(),
        );
  }

  Future<List<StudentCourseRegistration>> getStudentCourseRegistrations(
    String studentId,
    String semester,
  ) async {
    final response = await _supabase
        .from('student_course_registrations')
        .select('*, courses(*)')
        .eq('student_id', studentId)
        .eq('semester', semester);

    return (response as List)
        .map((json) => StudentCourseRegistration.fromJson(json))
        .toList();
  }

  /// Reads the canonical lock row used by `confirm_student_registration`.
  /// Older rows may lack `semester_id`; the semester code is the only safe
  /// compatibility key for those records.
  Future<bool> hasStudentRegistration({
    required String studentId,
    required String semesterId,
    required String semesterCode,
  }) async {
    try {
      final byId = await _supabase
          .from('student_registrations')
          .select('id')
          .eq('student_id', studentId)
          .eq('semester_id', semesterId)
          .limit(1);
      if ((byId as List).isNotEmpty) return true;

      final legacy = await _supabase
          .from('student_registrations')
          .select('id')
          .eq('student_id', studentId)
          .eq('semester', semesterCode)
          .limit(1);
      return (legacy as List).isNotEmpty;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }
}
