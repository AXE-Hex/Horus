import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/features/academic/data/models/exam_planning_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

bool canManageExamPlanning(AuthState auth) =>
    auth.isReady &&
    auth.hasPermission(RolePermission.manageSchedules) &&
    auth.profile?.collegeId != null &&
    auth.profile!.roles.any(
      (role) =>
          role == UserRole.dean ||
          role == UserRole.departmentHead ||
          role == UserRole.professor,
    );

final examPlanningRepositoryProvider = Provider<ExamPlanningRepository>(
  (ref) => ExamPlanningRepository(ref.watch(supabaseClientProvider)),
);

final examPlanningTermsProvider =
    FutureProvider.autoDispose<List<ExamPlanningTerm>>((ref) {
      ref.watch(authenticatedUiScopeProvider);
      if (!canManageExamPlanning(ref.watch(authControllerProvider))) {
        return Future.value(const <ExamPlanningTerm>[]);
      }
      return ref.watch(examPlanningRepositoryProvider).terms();
    });

typedef ExamPlanningScope = ({String collegeId, String semesterId});

final examPlanningWorkspaceProvider = FutureProvider.autoDispose
    .family<ExamPlanningWorkspace, ExamPlanningScope>((ref, scope) {
      ref.watch(authenticatedUiScopeProvider);
      final auth = ref.watch(authControllerProvider);
      if (!canManageExamPlanning(auth) ||
          auth.profile!.collegeId != scope.collegeId) {
        throw StateError('Exam planning scope unavailable');
      }
      return ref.watch(examPlanningRepositoryProvider).workspace(scope);
    }, retry: (attempt, error) => null);

class ExamPlanningRepository {
  ExamPlanningRepository(this._client);
  final SupabaseClient _client;

  Future<List<ExamPlanningTerm>> terms() async {
    final rows = await _client
        .from('semesters')
        .select('id,code,name_en,name_ar,start_date,end_date,is_current')
        .eq('is_active', true)
        .order('start_date', ascending: false);
    return List.unmodifiable(
      rows.map((row) => ExamPlanningTerm.fromRow(DbRow(row))),
    );
  }

  Future<ExamPlanningWorkspace> workspace(ExamPlanningScope scope) async {
    final actor = _client.auth.currentUser?.id;
    if (actor == null) throw StateError('Exam planning requires identity');
    final plan = await _client.rpc(
      'get_academic_exam_planning_review',
      params: {
        'p_college_id': scope.collegeId,
        'p_semester_id': scope.semesterId,
      },
    );
    final rooms = await _client.rpc(
      'get_schedule_builder_rooms',
      params: {'p_college_id': scope.collegeId},
    );
    if (_client.auth.currentUser?.id != actor) {
      throw StateError('Exam planning identity changed');
    }
    return ExamPlanningWorkspace.fromRows(
      DbRow(plan, context: 'exam planning'),
      (rooms as List).map((row) => ExamPlanningRoom.fromRow(DbRow(row))),
    );
  }

  Future<void> save({
    required ExamPlanningGroup group,
    required PlannedExamType type,
    required DateTime date,
    required String start,
    required String end,
    required String roomId,
  }) async {
    final dateValue =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    await _client.rpc(
      'save_academic_exam_group_draft',
      params: {
        'p_group_id': group.groupId,
        'p_course_id': group.courseId,
        'p_exam_type': type.dbValue,
        'p_exam_date': dateValue,
        'p_start_time': start,
        'p_end_time': end,
        'p_room_id': roomId,
      },
    );
  }

  Future<void> review(
    ExamPlanningDraft draft, {
    required String action,
    String? comment,
  }) async {
    await _client.rpc(
      'review_academic_exam_group_draft',
      params: {
        'p_draft_id': draft.id,
        'p_action': action,
        'p_expected_updated_at': draft.revision,
        'p_comment': comment,
      },
    );
  }
}
