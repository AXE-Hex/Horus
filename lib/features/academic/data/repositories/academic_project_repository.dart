import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/features/academic/data/models/academic_project_mapper.dart';
import 'package:horus/features/academic/domain/academic_project.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final academicProjectRepositoryProvider = Provider<AcademicProjectRepository>(
  (ref) => AcademicProjectRepository(ref.watch(supabaseClientProvider)),
);

class AcademicProjectRepository {
  AcademicProjectRepository(this._client);
  final SupabaseClient _client;

  Future<T> _rpc<T>(
    String name,
    Map<String, dynamic> params,
    T Function(Object?) decode,
  ) async {
    try {
      return decode(await _client.rpc(name, params: params));
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<AcademicProject>> list(String semesterId, {int offset = 0}) =>
      _rpc('list_academic_projects', {
        'p_semester_id': semesterId,
        'p_limit': 50,
        'p_offset': offset,
      }, AcademicProjectMapper.projects);

  Future<ProjectCreationOptions> options(String semesterId) => _rpc(
    'get_academic_project_creation_options',
    {'p_semester_id': semesterId},
    AcademicProjectMapper.options,
  );

  Future<String> save(ProjectDraft draft) => _rpc(
    'save_academic_project',
    AcademicProjectMapper.draftToRpc(draft),
    (value) => value as String,
  );

  Future<String> lifecycle(String projectId, String action) => _rpc(
    'set_academic_project_lifecycle',
    {'p_project_id': projectId, 'p_action': action},
    (value) => value as String,
  );

  Future<List<ProjectInvitation>> invitations() => _rpc(
    'get_my_academic_project_invitations',
    {},
    AcademicProjectMapper.invitations,
  );

  Future<List<ProjectTeam>> teams(String projectId, {int offset = 0}) => _rpc(
    'get_academic_project_teams',
    {'p_project_id': projectId, 'p_limit': 50, 'p_offset': offset},
    AcademicProjectMapper.teams,
  );

  Future<String> createTeam(String projectId, String name) => _rpc(
    'create_academic_project_team',
    {'p_project_id': projectId, 'p_name': name.trim()},
    (value) => value as String,
  );

  Future<String> invite(String teamId, String studentNumber) => _rpc(
    'invite_academic_project_student',
    {'p_team_id': teamId, 'p_student_number': studentNumber.trim()},
    (value) => DbRow(value).requiredString('status'),
  );

  Future<String> respond(String invitationId, bool accept) => _rpc(
    'respond_academic_project_invitation',
    {'p_invitation_id': invitationId, 'p_accept': accept},
    (value) => value as String,
  );

  Future<String> manageTeam(String teamId, String action, {String? targetId}) =>
      _rpc('manage_academic_project_team', {
        'p_team_id': teamId,
        'p_action': action,
        'p_target_id': targetId,
      }, (value) => value as String);

  Future<String> submit(String teamId, Map<String, String> answers) => _rpc(
    'submit_academic_project',
    {'p_team_id': teamId, 'p_answers': answers},
    (value) => value as String,
  );

  Future<List<ProjectSubmission>> submissions(String teamId) => _rpc(
    'get_academic_project_submissions',
    {'p_team_id': teamId},
    AcademicProjectMapper.submissions,
  );

  Future<void> review(
    String submissionId,
    Map<String, double> scores,
    String feedback,
  ) => _rpc<void>('review_academic_project_submission', {
    'p_submission_id': submissionId,
    'p_scores': scores,
    'p_feedback': feedback,
  }, (_) {});

  /// Notifications are an invalidation signal; never trust their contents
  /// as the authoritative team membership or invitation state.
  Stream<String?> watchChanges(String userId) {
    if (_client.auth.currentUser?.id != userId) return const Stream.empty();
    RealtimeChannel? channel;
    var cancelled = false;
    var joined = false;
    late final StreamController<String?> stream;
    void emit(String? projectId) {
      if (!cancelled &&
          !stream.isClosed &&
          _client.auth.currentUser?.id == userId) {
        stream.add(projectId);
      }
    }

    stream = StreamController<String?>(
      onListen: () {
        channel = _client
            .channel(
              'academic_project_changes_${userId}_${identityHashCode(stream)}',
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: 'notifications',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'user_id',
                value: userId,
              ),
              callback: (payload) {
                final metadata = payload.newRecord['metadata'];
                if (metadata is Map && metadata['project_id'] is String) {
                  emit(metadata['project_id'] as String);
                }
              },
            )
            .subscribe((status, _) {
              if (status == RealtimeSubscribeStatus.subscribed) {
                if (joined) emit(null);
                joined = true;
              }
            });
      },
      onCancel: () async {
        cancelled = true;
        final current = channel;
        channel = null;
        if (current != null) await _client.removeChannel(current);
        unawaited(stream.close());
      },
    );
    return stream.stream;
  }
}
