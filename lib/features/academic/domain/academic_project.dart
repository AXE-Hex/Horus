import 'package:horus/core/data/db_row.dart';

enum AcademicProjectKind { course, specialization, graduation, general }

enum ProjectTeamScope {
  sameSection('same_section'),
  sameGroup('same_group'),
  sameSpecialization('same_specialization'),
  sameCollege('same_college');

  const ProjectTeamScope(this.wire);
  final String wire;
  static ProjectTeamScope parse(String value) =>
      values.firstWhere((scope) => scope.wire == value);
}

List<T> projectRows<T>(Object? value, T Function(DbRow) fromRow) {
  if (value is! List) throw const FormatException('Expected project rows');
  return List.unmodifiable(value.map((item) => fromRow(DbRow(item))));
}

class ProjectOption {
  ProjectOption.fromRow(DbRow row)
    : id = row.requiredString('id'),
      nameEn = row.requiredString('name_en'),
      nameAr = row.optionalString('name_ar'),
      departmentId = row.optionalString('department_id'),
      code = row.optionalString('code');

  final String id;
  final String nameEn;
  final String? nameAr;
  final String? departmentId;
  final String? code;

  String label(bool arabic) {
    final name = arabic ? nameAr ?? nameEn : nameEn;
    return code == null ? name : '$code · $name';
  }
}

class ProjectCreationOptions {
  ProjectCreationOptions.fromRow(DbRow row)
    : departments = projectRows(row['departments'], ProjectOption.fromRow),
      courses = projectRows(row['courses'], ProjectOption.fromRow),
      programs = projectRows(row['programs'], ProjectOption.fromRow),
      studyLevels = List<int>.unmodifiable(row['study_levels'] as List);

  final List<ProjectOption> departments;
  final List<ProjectOption> courses;
  final List<ProjectOption> programs;
  final List<int> studyLevels;

  bool get canCreate => departments.isNotEmpty || courses.isNotEmpty;
}

/// Client-side file selection constraints, not server authorization.
class ProjectFileConstraints {
  ProjectFileConstraints({
    required Iterable<String> allowedExtensions,
    required this.maxBytes,
  }) : allowedExtensions = List<String>.unmodifiable(
         allowedExtensions.map((value) => value.trim().toLowerCase()).toSet(),
       ) {
    if (this.allowedExtensions.isEmpty ||
        this.allowedExtensions.length > 30 ||
        this.allowedExtensions.any(
          (value) => !RegExp(r'^[a-z0-9]{1,12}$').hasMatch(value),
        ) ||
        maxBytes <= 0) {
      throw const FormatException('Invalid project file constraints');
    }
  }

  factory ProjectFileConstraints.fromRow(DbRow row) =>
      ProjectFileConstraints(
        allowedExtensions: row.stringsOrEmpty('allowed_extensions'),
        maxBytes: row.requiredInt('max_bytes'),
      );

  final List<String> allowedExtensions;
  final int maxBytes;

  bool acceptsSelection(String fileName, int sizeBytes) {
    if (fileName.isEmpty ||
        fileName.contains('/') ||
        fileName.contains('\\') ||
        RegExp(r'[\x00-\x1f\x7f]').hasMatch(fileName) ||
        sizeBytes <= 0 ||
        sizeBytes > maxBytes) {
      return false;
    }
    final separator = fileName.lastIndexOf('.');
    if (separator <= 0 || separator == fileName.length - 1) return false;
    return allowedExtensions.contains(
      fileName.substring(separator + 1).toLowerCase(),
    );
  }

  Map<String, Object> toJson() => {
    'allowed_extensions': allowedExtensions,
    'max_bytes': maxBytes,
  };
}

class ProjectDeliverable {
  const ProjectDeliverable({
    required this.id,
    required this.title,
    required this.kind,
    required this.required,
    this.fileConstraints,
  });

  ProjectDeliverable.fromRow(DbRow row)
    : id = row.requiredString('id'),
      title = row.requiredString('title'),
      kind = row.requiredString('kind'),
      required = row.boolOr('required', false),
      fileConstraints = row['kind'] == 'file' && row['file_constraints'] != null
          ? ProjectFileConstraints.fromRow(
              DbRow(row['file_constraints'], context: 'file_constraints'),
            )
          : null;

  final String id;
  final String title;
  final String kind;
  final bool required;
  final ProjectFileConstraints? fileConstraints;

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'kind': kind,
    'required': required,
    if (kind == 'file' && fileConstraints != null)
      'file_constraints': fileConstraints!.toJson(),
  };
}

class ProjectRubricItem {
  const ProjectRubricItem({
    required this.id,
    required this.title,
    required this.points,
  });

  ProjectRubricItem.fromRow(DbRow row)
    : id = row.requiredString('id'),
      title = row.requiredString('title'),
      points = row.requiredDouble('points');

  final String id;
  final String title;
  final double points;

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'points': points,
  };
}

class AcademicProject {
  AcademicProject.fromRow(DbRow row)
    : id = row.requiredString('id'),
      titleEn = row.requiredString('title_en'),
      titleAr = row.requiredString('title_ar'),
      description = row.optionalString('description') ?? '',
      departmentId = row.requiredString('department_id'),
      collegeId = row.requiredString('college_id'),
      semesterId = row.requiredString('semester_id'),
      courseId = row.optionalString('course_id'),
      courseCode = row.optionalString('course_code'),
      courseNameEn = row.optionalString('course_name_en'),
      courseNameAr = row.optionalString('course_name_ar'),
      programId = row.optionalString('program_id'),
      studyLevel = row.requiredInt('study_level'),
      kind = AcademicProjectKind.values.byName(row.requiredString('project_kind')),
      scope = ProjectTeamScope.parse(row.requiredString('team_scope')),
      minMembers = row.requiredInt('min_members'),
      maxMembers = row.requiredInt('max_members'),
      requirements = row.requiredString('requirements'),
      deliverables = projectRows(row['deliverables'], ProjectDeliverable.fromRow),
      rubric = projectRows(row['rubric'], ProjectRubricItem.fromRow),
      opensAt = row.requiredDateTime('opens_at'),
      teamDeadline = row.requiredDateTime('team_deadline'),
      submissionDeadline = row.requiredDateTime('submission_deadline'),
      lifecycle = row.requiredString('lifecycle'),
      canManage = row.boolOr('can_manage', false),
      myTeamId = row.optionalString('my_team_id'),
      serverNow = row.requiredDateTime('server_now');

  final String id, titleEn, titleAr, description, departmentId, collegeId, semesterId;
  final String? courseId, courseCode, courseNameEn, courseNameAr, programId;
  final int studyLevel, minMembers, maxMembers;
  final AcademicProjectKind kind;
  final ProjectTeamScope scope;
  final String requirements, lifecycle;
  final List<ProjectDeliverable> deliverables;
  final List<ProjectRubricItem> rubric;
  final DateTime opensAt, teamDeadline, submissionDeadline, serverNow;
  final bool canManage;
  final String? myTeamId;

  String title(bool arabic) => arabic ? titleAr : titleEn;
  String? courseLabel(bool arabic) {
    final name = arabic ? courseNameAr ?? courseNameEn : courseNameEn;
    if (courseCode == null) return name;
    return name == null ? courseCode : '$courseCode · $name';
  }
  bool get teamRegistrationOpen =>
      lifecycle == 'published' &&
      !serverNow.isBefore(opensAt) &&
      serverNow.isBefore(teamDeadline);
}

class ProjectDraft {
  const ProjectDraft({
    this.id,
    required this.departmentId,
    required this.semesterId,
    this.courseId,
    this.programId,
    required this.studyLevel,
    required this.kind,
    required this.titleEn,
    required this.titleAr,
    required this.description,
    required this.scope,
    required this.minMembers,
    required this.maxMembers,
    required this.requirements,
    required this.deliverables,
    required this.rubric,
    required this.opensAt,
    required this.teamDeadline,
    required this.submissionDeadline,
  });

  final String? id, courseId, programId;
  final String departmentId, semesterId, titleEn, titleAr, description, requirements;
  final int studyLevel, minMembers, maxMembers;
  final AcademicProjectKind kind;
  final ProjectTeamScope scope;
  final List<ProjectDeliverable> deliverables;
  final List<ProjectRubricItem> rubric;
  final DateTime opensAt, teamDeadline, submissionDeadline;

  Map<String, dynamic> toRpc() => {
    'p_project_id': id,
    'p_department_id': departmentId,
    'p_semester_id': semesterId,
    'p_course_id': courseId,
    'p_program_id': programId,
    'p_study_level': studyLevel,
    'p_project_kind': kind.name,
    'p_title_en': titleEn.trim(),
    'p_title_ar': titleAr.trim(),
    'p_description': description.trim(),
    'p_team_scope': scope.wire,
    'p_min_members': minMembers,
    'p_max_members': maxMembers,
    'p_requirements': requirements.trim(),
    'p_deliverables': deliverables.map((item) => item.toJson()).toList(),
    'p_rubric': rubric.map((item) => item.toJson()).toList(),
    'p_opens_at': opensAt.toUtc().toIso8601String(),
    'p_team_deadline': teamDeadline.toUtc().toIso8601String(),
    'p_submission_deadline': submissionDeadline.toUtc().toIso8601String(),
  };
}

class ProjectMember {
  ProjectMember.fromRow(DbRow row)
    : id = row.requiredString('id'),
      name = row.requiredString('full_name'),
      nameAr = row.optionalString('full_name_ar'),
      studentNumber = row.optionalString('student_number'),
      isLeader = row.boolOr('is_leader', false);
  final String id, name;
  final String? nameAr, studentNumber;
  final bool isLeader;
}

class ProjectInvitation {
  ProjectInvitation.fromRow(DbRow row)
    : id = row.requiredString('id'),
      status = row.requiredString('status'),
      expiresAt = row.requiredDateTime('expires_at'),
      projectId = row.optionalString('project_id'),
      projectTitleEn = row.optionalString('project_title_en'),
      projectTitleAr = row.optionalString('project_title_ar'),
      teamName = row.optionalString('team_name'),
      inviterName = row.optionalString('inviter_name'),
      inviteeName = row.optionalString('invitee_name');
  final String id, status;
  final DateTime expiresAt;
  final String? projectId, projectTitleEn, projectTitleAr, teamName, inviterName, inviteeName;
}

class ProjectTeam {
  ProjectTeam.fromRow(DbRow row)
    : id = row.requiredString('id'),
      projectId = row.requiredString('project_id'),
      name = row.requiredString('name'),
      leaderId = row.requiredString('leader_id'),
      status = row.requiredString('status'),
      members = projectRows(row['members'], ProjectMember.fromRow),
      invitations = projectRows(row['invitations'], ProjectInvitation.fromRow);
  final String id, projectId, name, leaderId, status;
  final List<ProjectMember> members;
  final List<ProjectInvitation> invitations;
}

class ProjectSubmission {
  ProjectSubmission.fromRow(DbRow row)
    : id = row.requiredString('id'),
      version = row.requiredInt('version'),
      submittedAt = row.requiredDateTime('submitted_at'),
      answers = Map<String, String>.unmodifiable(
        (row['answers'] as Map).map((key, value) => MapEntry(key as String, value as String)),
      ),
      feedback = row.optionalString('feedback'),
      grade = row.optionalDouble('grade');
  final String id;
  final int version;
  final DateTime submittedAt;
  final Map<String, String> answers;
  final String? feedback;
  final double? grade;
}
