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

class ProjectOption {
  const ProjectOption({
    required this.id,
    required this.nameEn,
    this.nameAr,
    this.departmentId,
    this.code,
  });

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
  ProjectCreationOptions({
    required Iterable<ProjectOption> departments,
    required Iterable<ProjectOption> courses,
    required Iterable<ProjectOption> programs,
    required Iterable<int> studyLevels,
  }) : departments = List.unmodifiable(departments),
       courses = List.unmodifiable(courses),
       programs = List.unmodifiable(programs),
       studyLevels = List.unmodifiable(studyLevels);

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
}

class ProjectDeliverable {
  const ProjectDeliverable({
    required this.id,
    required this.title,
    required this.kind,
    required this.required,
    this.fileConstraints,
  });

  final String id;
  final String title;
  final String kind;
  final bool required;
  final ProjectFileConstraints? fileConstraints;
}

class ProjectRubricItem {
  const ProjectRubricItem({
    required this.id,
    required this.title,
    required this.points,
  });

  final String id;
  final String title;
  final double points;
}

class AcademicProject {
  AcademicProject({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.description,
    required this.departmentId,
    required this.collegeId,
    required this.semesterId,
    this.courseId,
    this.courseCode,
    this.courseNameEn,
    this.courseNameAr,
    this.programId,
    required this.studyLevel,
    required this.kind,
    required this.scope,
    required this.minMembers,
    required this.maxMembers,
    required this.requirements,
    required Iterable<ProjectDeliverable> deliverables,
    required Iterable<ProjectRubricItem> rubric,
    required this.opensAt,
    required this.teamDeadline,
    required this.submissionDeadline,
    required this.lifecycle,
    required this.canManage,
    this.myTeamId,
    required this.serverNow,
  }) : deliverables = List.unmodifiable(deliverables),
       rubric = List.unmodifiable(rubric);

  final String id,
      titleEn,
      titleAr,
      description,
      departmentId,
      collegeId,
      semesterId;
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
  final String departmentId,
      semesterId,
      titleEn,
      titleAr,
      description,
      requirements;
  final int studyLevel, minMembers, maxMembers;
  final AcademicProjectKind kind;
  final ProjectTeamScope scope;
  final List<ProjectDeliverable> deliverables;
  final List<ProjectRubricItem> rubric;
  final DateTime opensAt, teamDeadline, submissionDeadline;
}

class ProjectMember {
  const ProjectMember({
    required this.id,
    required this.name,
    this.nameAr,
    this.studentNumber,
    required this.isLeader,
  });

  final String id, name;
  final String? nameAr, studentNumber;
  final bool isLeader;
}

class ProjectInvitation {
  const ProjectInvitation({
    required this.id,
    required this.status,
    required this.expiresAt,
    this.projectId,
    this.projectTitleEn,
    this.projectTitleAr,
    this.teamName,
    this.inviterName,
    this.inviteeName,
  });

  final String id, status;
  final DateTime expiresAt;
  final String? projectId,
      projectTitleEn,
      projectTitleAr,
      teamName,
      inviterName,
      inviteeName;
}

class ProjectTeam {
  ProjectTeam({
    required this.id,
    required this.projectId,
    required this.name,
    required this.leaderId,
    required this.status,
    required Iterable<ProjectMember> members,
    required Iterable<ProjectInvitation> invitations,
  }) : members = List.unmodifiable(members),
       invitations = List.unmodifiable(invitations);

  final String id, projectId, name, leaderId, status;
  final List<ProjectMember> members;
  final List<ProjectInvitation> invitations;
}

class ProjectSubmission {
  ProjectSubmission({
    required this.id,
    required this.version,
    required this.submittedAt,
    required Map<String, String> answers,
    this.feedback,
    this.grade,
  }) : answers = Map.unmodifiable(answers);

  final String id;
  final int version;
  final DateTime submittedAt;
  final Map<String, String> answers;
  final String? feedback;
  final double? grade;
}
