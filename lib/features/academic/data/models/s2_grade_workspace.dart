class S2GradeComponent {
  const S2GradeComponent({
    required this.id,
    required this.key,
    required this.labelEn,
    required this.labelAr,
    required this.kind,
    required this.maximumCents,
    required this.displayOrder,
    this.taGrants = const [],
  });

  final String id;
  final String key;
  final String labelEn;
  final String labelAr;
  final String kind;
  final int maximumCents;
  final int displayOrder;
  final List<S2GradeTaGrant> taGrants;

  factory S2GradeComponent.fromJson(Map<String, dynamic> json) =>
      S2GradeComponent(
        id: json['id'] as String,
        key: json['key'] as String,
        labelEn: json['label_en'] as String,
        labelAr: json['label_ar'] as String,
        kind: json['kind'] as String,
        maximumCents: s2ParseCents(json['maximum_marks'])!,
        displayOrder: (json['display_order'] as num).toInt(),
        taGrants: (json['ta_grants'] as List? ?? const [])
            .map(
              (row) => S2GradeTaGrant.fromJson(
                Map<String, dynamic>.from(row as Map),
              ),
            )
            .toList(growable: false),
      );
}

class S2GradeTaGrant {
  const S2GradeTaGrant({
    required this.id,
    required this.taId,
    required this.nameEn,
    this.nameAr,
  });

  final String id;
  final String taId;
  final String nameEn;
  final String? nameAr;

  factory S2GradeTaGrant.fromJson(Map<String, dynamic> json) => S2GradeTaGrant(
    id: json['id'] as String,
    taId: json['ta_id'] as String,
    nameEn: json['name_en'] as String? ?? '',
    nameAr: json['name_ar'] as String?,
  );
}

class S2GradeTaAssignment {
  const S2GradeTaAssignment({
    required this.taId,
    required this.nameEn,
    this.nameAr,
  });

  final String taId;
  final String nameEn;
  final String? nameAr;

  factory S2GradeTaAssignment.fromJson(Map<String, dynamic> json) =>
      S2GradeTaAssignment(
        taId: json['ta_id'] as String,
        nameEn: json['name_en'] as String? ?? '',
        nameAr: json['name_ar'] as String?,
      );
}

class S2GradeStudent {
  const S2GradeStudent({
    required this.attemptId,
    required this.studentId,
    required this.nameEn,
    required this.nameAr,
    required this.marks,
    required this.finalExamAbsent,
  });

  final String attemptId;
  final String studentId;
  final String nameEn;
  final String? nameAr;
  final Map<String, int?> marks;
  final bool finalExamAbsent;

  factory S2GradeStudent.fromJson(Map<String, dynamic> json) {
    final rawMarks = Map<String, dynamic>.from(json['marks'] as Map? ?? {});
    return S2GradeStudent(
      attemptId: json['attempt_id'] as String,
      studentId: json['student_id'] as String,
      nameEn: json['name_en'] as String? ?? '',
      nameAr: json['name_ar'] as String?,
      marks: {
        for (final entry in rawMarks.entries)
          entry.key: s2ParseCents(entry.value),
      },
      finalExamAbsent: json['final_exam_absent'] as bool? ?? false,
    );
  }
}

class S2GradePreview {
  const S2GradePreview({
    required this.attemptId,
    required this.studentId,
    required this.status,
    required this.totalCents,
    required this.resultCode,
  });

  final String attemptId;
  final String studentId;
  final String status;
  final int? totalCents;
  final String? resultCode;

  factory S2GradePreview.fromJson(Map<String, dynamic> json) => S2GradePreview(
    attemptId: json['attempt_id'] as String,
    studentId: json['student_id'] as String,
    status: json['status'] as String,
    totalCents: s2ParseCents(json['numeric_total']),
    resultCode: json['result_code'] as String?,
  );
}

class S2GradeWorkspace {
  const S2GradeWorkspace({
    required this.contextId,
    required this.courseId,
    required this.semesterId,
    required this.workflowState,
    required this.isLead,
    required this.isProfessor,
    required this.components,
    required this.students,
    required this.preview,
    this.taAssignments = const [],
  });

  final String contextId;
  final String courseId;
  final String semesterId;
  final String workflowState;
  final bool isLead;
  final bool isProfessor;
  final List<S2GradeComponent> components;
  final List<S2GradeStudent> students;
  final List<S2GradePreview> preview;
  final List<S2GradeTaAssignment> taAssignments;

  bool get editable => workflowState == 'DRAFT' || workflowState == 'RETURNED';
  bool get canSubmit => isLead && editable && students.isNotEmpty;
  int get structureTotalCents =>
      components.fold(0, (sum, component) => sum + component.maximumCents);

  factory S2GradeWorkspace.fromJson(
    Map<String, dynamic> json,
  ) => S2GradeWorkspace(
    contextId: json['context_id'] as String,
    courseId: json['course_id'] as String,
    semesterId: json['semester_id'] as String,
    workflowState: json['workflow_state'] as String,
    isLead: json['is_lead'] as bool? ?? false,
    isProfessor: json['is_professor'] as bool? ?? false,
    components: (json['components'] as List? ?? const [])
        .map(
          (row) =>
              S2GradeComponent.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList(growable: false),
    students: (json['students'] as List? ?? const [])
        .map(
          (row) =>
              S2GradeStudent.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList(growable: false),
    preview: (json['preview'] as List? ?? const [])
        .map(
          (row) =>
              S2GradePreview.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList(growable: false),
    taAssignments: (json['ta_assignments'] as List? ?? const [])
        .map(
          (row) => S2GradeTaAssignment.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList(growable: false),
  );
}

/// Parses a server decimal string to integer cents without floating point.
int? s2ParseCents(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(text);
  if (match == null) return null;
  final whole = int.tryParse(match.group(1)!);
  if (whole == null) return null;
  final fraction = (match.group(2) ?? '').padRight(2, '0');
  return whole * 100 + (fraction.isEmpty ? 0 : int.parse(fraction));
}

String s2CentsText(int cents) =>
    '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
