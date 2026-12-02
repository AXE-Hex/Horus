import 'package:horus/core/data/db_row.dart';
import 'package:horus/features/academic/domain/academic_project.dart';

abstract final class AcademicProjectMapper {
  static List<AcademicProject> projects(Object? response) =>
      _readRows(response, _project);

  static List<ProjectInvitation> invitations(Object? response) =>
      _readRows(response, _invitation);

  static List<ProjectTeam> teams(Object? response) =>
      _readRows(response, _team);

  static List<ProjectSubmission> submissions(Object? response) =>
      _readRows(response, _submission);

  static ProjectCreationOptions options(Object? response) {
    final row = DbRow(response);
    return ProjectCreationOptions(
      departments: _readRows(row['departments'], _option),
      courses: _readRows(row['courses'], _option),
      programs: _readRows(row['programs'], _option),
      studyLevels: (row['study_levels'] as List).cast<int>(),
    );
  }

  static Map<String, dynamic> draftToRpc(ProjectDraft draft) => {
    'p_project_id': draft.id,
    'p_department_id': draft.departmentId,
    'p_semester_id': draft.semesterId,
    'p_course_id': draft.courseId,
    'p_program_id': draft.programId,
    'p_study_level': draft.studyLevel,
    'p_project_kind': draft.kind.name,
    'p_title_en': draft.titleEn.trim(),
    'p_title_ar': draft.titleAr.trim(),
    'p_description': draft.description.trim(),
    'p_team_scope': draft.scope.wire,
    'p_min_members': draft.minMembers,
    'p_max_members': draft.maxMembers,
    'p_requirements': draft.requirements.trim(),
    'p_deliverables': draft.deliverables.map(deliverableToJson).toList(),
    'p_rubric': draft.rubric.map(_rubricToJson).toList(),
    'p_opens_at': draft.opensAt.toUtc().toIso8601String(),
    'p_team_deadline': draft.teamDeadline.toUtc().toIso8601String(),
    'p_submission_deadline': draft.submissionDeadline.toUtc().toIso8601String(),
  };

  static ProjectDeliverable deliverable(Object? response) =>
      _deliverable(DbRow(response));

  static Map<String, Object> deliverableToJson(ProjectDeliverable deliverable) {
    final constraints = deliverable.fileConstraints;
    return {
      'id': deliverable.id,
      'title': deliverable.title,
      'kind': deliverable.kind,
      'required': deliverable.required,
      if (deliverable.kind == 'file' && constraints != null)
        'file_constraints': {
          'allowed_extensions': constraints.allowedExtensions,
          'max_bytes': constraints.maxBytes,
        },
    };
  }

  static List<T> _readRows<T>(Object? rows, T Function(DbRow) readRow) {
    if (rows is! List) throw const FormatException('Expected project rows');
    return List.unmodifiable(rows.map((row) => readRow(DbRow(row))));
  }

  static ProjectOption _option(DbRow row) => ProjectOption(
    id: row.requiredString('id'),
    nameEn: row.requiredString('name_en'),
    nameAr: row.optionalString('name_ar'),
    departmentId: row.optionalString('department_id'),
    code: row.optionalString('code'),
  );

  static AcademicProject _project(DbRow row) => AcademicProject(
    id: row.requiredString('id'),
    titleEn: row.requiredString('title_en'),
    titleAr: row.requiredString('title_ar'),
    description: row.optionalString('description') ?? '',
    departmentId: row.requiredString('department_id'),
    collegeId: row.requiredString('college_id'),
    semesterId: row.requiredString('semester_id'),
    courseId: row.optionalString('course_id'),
    courseCode: row.optionalString('course_code'),
    courseNameEn: row.optionalString('course_name_en'),
    courseNameAr: row.optionalString('course_name_ar'),
    programId: row.optionalString('program_id'),
    studyLevel: row.requiredInt('study_level'),
    kind: AcademicProjectKind.values.byName(row.requiredString('project_kind')),
    scope: ProjectTeamScope.parse(row.requiredString('team_scope')),
    minMembers: row.requiredInt('min_members'),
    maxMembers: row.requiredInt('max_members'),
    requirements: row.optionalString('requirements') ?? '',
    deliverables: _readRows(row['deliverables'], _deliverable),
    rubric: _readRows(row['rubric'], _rubric),
    opensAt: row.requiredDateTime('opens_at'),
    teamDeadline: row.requiredDateTime('team_deadline'),
    submissionDeadline: row.requiredDateTime('submission_deadline'),
    lifecycle: row.requiredString('lifecycle'),
    canManage: row.boolOr('can_manage', false),
    myTeamId: row.optionalString('my_team_id'),
    serverNow: row.requiredDateTime('server_now'),
  );

  static ProjectDeliverable _deliverable(DbRow row) {
    final kind = row.requiredString('kind');
    final file = kind == 'file' ? row.optionalRow('file_constraints') : null;
    return ProjectDeliverable(
      id: row.requiredString('id'),
      title: row.requiredString('title'),
      kind: kind,
      required: row.boolOr('required', false),
      fileConstraints: file == null
          ? null
          : ProjectFileConstraints(
              allowedExtensions: file.stringsOrEmpty('allowed_extensions'),
              maxBytes: file.requiredInt('max_bytes'),
            ),
    );
  }

  static ProjectRubricItem _rubric(DbRow row) => ProjectRubricItem(
    id: row.requiredString('id'),
    title: row.requiredString('title'),
    points: row.requiredDouble('points'),
  );

  static Map<String, Object> _rubricToJson(ProjectRubricItem item) => {
    'id': item.id,
    'title': item.title,
    'points': item.points,
  };

  static ProjectMember _member(DbRow row) => ProjectMember(
    id: row.requiredString('id'),
    name: row.requiredString('full_name'),
    nameAr: row.optionalString('full_name_ar'),
    studentNumber: row.optionalString('student_number'),
    isLeader: row.boolOr('is_leader', false),
  );

  static ProjectInvitation _invitation(DbRow row) => ProjectInvitation(
    id: row.requiredString('id'),
    status: row.requiredString('status'),
    expiresAt: row.requiredDateTime('expires_at'),
    projectId: row.optionalString('project_id'),
    projectTitleEn: row.optionalString('project_title_en'),
    projectTitleAr: row.optionalString('project_title_ar'),
    teamName: row.optionalString('team_name'),
    inviterName: row.optionalString('inviter_name'),
    inviteeName: row.optionalString('invitee_name'),
  );

  static ProjectTeam _team(DbRow row) => ProjectTeam(
    id: row.requiredString('id'),
    projectId: row.requiredString('project_id'),
    name: row.requiredString('name'),
    leaderId: row.requiredString('leader_id'),
    status: row.requiredString('status'),
    members: _readRows(row['members'], _member),
    invitations: _readRows(row['invitations'], _invitation),
  );

  static ProjectSubmission _submission(DbRow row) => ProjectSubmission(
    id: row.requiredString('id'),
    version: row.requiredInt('version'),
    submittedAt: row.requiredDateTime('submitted_at'),
    answers: (row['answers'] as Map).cast<String, String>(),
    feedback: row.optionalString('feedback'),
    grade: row.optionalDouble('grade'),
  );
}
