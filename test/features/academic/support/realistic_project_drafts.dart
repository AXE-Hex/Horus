import 'package:horus/features/academic/domain/academic_project.dart';

// Synthetic test-only catalog. Never publish to a hosted database.
// File deliverables are intentional fixtures for the pending upload contract.
List<ProjectDraft> realisticProjectDrafts({
  required String departmentId,
  required String semesterId,
  required String courseId,
  required DateTime opensAt,
}) {
  ProjectDraft draft({
    required AcademicProjectKind kind,
    required String titleEn,
    required String titleAr,
    required int minMembers,
    required int maxMembers,
    required int days,
    required ProjectTeamScope scope,
    required int level,
    required String requirements,
    required List<String> files,
    required List<(String, double)> criteria,
  }) => ProjectDraft(
    departmentId: departmentId,
    semesterId: semesterId,
    courseId: kind == AcademicProjectKind.course ? courseId : null,
    studyLevel: level,
    kind: kind,
    titleEn: titleEn,
    titleAr: titleAr,
    description: requirements,
    scope: scope,
    minMembers: minMembers,
    maxMembers: maxMembers,
    requirements: requirements,
    deliverables: [
      for (var i = 0; i < files.length; i++)
        ProjectDeliverable(
          id: 'file_${i + 1}',
          title: files[i],
          kind: 'file',
          required: true,
          fileConstraints: ProjectFileConstraints(
            allowedExtensions: RegExp(
              r'\(([^()]*)\)$',
            ).firstMatch(files[i])!.group(1)!.split('/'),
            maxBytes: files[i].contains('MP4') || files[i].contains('ZIP')
                ? 50 * 1024 * 1024
                : 15 * 1024 * 1024,
          ),
        ),
      const ProjectDeliverable(
        id: 'summary',
        title: 'Individual contribution and team summary',
        kind: 'text',
        required: true,
      ),
      const ProjectDeliverable(
        id: 'reference',
        title: 'Supporting repository or reference URL',
        kind: 'link',
        required: false,
      ),
    ],
    rubric: [
      for (var i = 0; i < criteria.length; i++)
        ProjectRubricItem(
          id: 'criterion_${i + 1}',
          title: criteria[i].$1,
          points: criteria[i].$2,
        ),
    ],
    opensAt: opensAt.toUtc(),
    teamDeadline: opensAt.toUtc().add(const Duration(days: 7)),
    submissionDeadline: opensAt.toUtc().add(Duration(days: days)),
  );

  return [
    draft(
      kind: AcademicProjectKind.course,
      titleEn: 'University database design',
      titleAr: 'تصميم قاعدة بيانات جامعية',
      minMembers: 2,
      maxMembers: 3,
      days: 21,
      scope: ProjectTeamScope.sameSection,
      level: 2,
      requirements:
          'Design a normalized relational database with synthetic student records. Deliver ERD, migrations, indexes, transactions, 15 queries and positive and negative integrity tests.',
      files: const [
        'Technical report (PDF)',
        'Defense (PPTX)',
        'Migrations (SQL)',
        'ERD (PDF/SVG)',
        'Test evidence (ZIP)',
      ],
      criteria: const [
        ('Data model', 30.0),
        ('Transactions', 25.0),
        ('Testing', 25.0),
        ('Defense', 20.0),
      ],
    ),
    draft(
      kind: AcademicProjectKind.course,
      titleEn: 'C++ task scheduler',
      titleAr: 'جدولة المهام باستخدام C++',
      minMembers: 1,
      maxMembers: 2,
      days: 14,
      scope: ProjectTeamScope.sameSection,
      level: 1,
      requirements:
          'Implement add, edit, delete, search, stable priority ordering and persistent storage. Include invalid input handling, build instructions and boundary tests.',
      files: const [
        'Source and build instructions (ZIP)',
        'Design report (PDF)',
        'Demo (MP4)',
        'Test cases (CSV)',
      ],
      criteria: const [
        ('Correctness', 40.0),
        ('Algorithms', 20.0),
        ('Robustness', 25.0),
        ('Documentation', 15.0),
      ],
    ),
    draft(
      kind: AcademicProjectKind.course,
      titleEn: 'Campus network design',
      titleAr: 'تصميم شبكة الحرم الجامعي',
      minMembers: 3,
      maxMembers: 5,
      days: 28,
      scope: ProjectTeamScope.sameGroup,
      level: 2,
      requirements:
          'Simulate three buildings in a closed lab. Provide IP plan, VLAN segmentation, routing, access rules, failover and permitted and denied connectivity tests.',
      files: const [
        'Topology (PKT)',
        'Network diagram (PDF)',
        'Test report (PDF)',
        'Defense (PPTX)',
      ],
      criteria: const [
        ('Topology', 25.0),
        ('Routing and segmentation', 30.0),
        ('Verification', 30.0),
        ('Presentation', 15.0),
      ],
    ),
    draft(
      kind: AcademicProjectKind.specialization,
      titleEn: 'Digital evidence workspace',
      titleAr: 'منصة التحقيق في الأدلة الرقمية',
      minMembers: 3,
      maxMembers: 5,
      days: 56,
      scope: ProjectTeamScope.sameSpecialization,
      level: 3,
      requirements:
          'Build a lab-only evidence management workspace with synthetic authorized evidence, hashes, custody records, timeline, role boundaries and reproducible findings.',
      files: const [
        'Technical report (PDF)',
        'Defense (PPTX)',
        'Source archive (ZIP)',
        'Evidence timeline (CSV/JSON)',
        'Demo (MP4)',
      ],
      criteria: const [
        ('Evidence integrity', 25.0),
        ('Analysis', 25.0),
        ('Security and tests', 25.0),
        ('Architecture', 15.0),
        ('Defense', 10.0),
      ],
    ),
    draft(
      kind: AcademicProjectKind.specialization,
      titleEn: 'Network anomaly detection',
      titleAr: 'كشف الشذوذ في حركة الشبكات',
      minMembers: 4,
      maxMembers: 6,
      days: 56,
      scope: ProjectTeamScope.sameSpecialization,
      level: 3,
      requirements:
          'Use authorized public or synthetic telemetry. Document provenance, separate training and test data, compare baselines, and report precision, recall, false alarms and runtime.',
      files: const [
        'Dataset manifest (ZIP)',
        'Notebook (IPYNB)',
        'Source (ZIP)',
        'Evaluation (PDF)',
        'Presentation (PPTX)',
      ],
      criteria: const [
        ('Methodology', 25.0),
        ('Evaluation', 30.0),
        ('Reproducibility', 25.0),
        ('Limitations and defense', 20.0),
      ],
    ),
    draft(
      kind: AcademicProjectKind.graduation,
      titleEn: 'Security operations case management',
      titleAr: 'إدارة قضايا العمليات الأمنية',
      minMembers: 5,
      maxMembers: 8,
      days: 168,
      scope: ProjectTeamScope.sameSpecialization,
      level: 4,
      requirements:
          'Develop a SOC case management prototype using synthetic incidents. Include scoped users, case workflow, evidence audit trails, threat modeling, API documentation and acceptance tests.',
      files: const [
        'Thesis (PDF)',
        'Defense (PPTX)',
        'Source archive (ZIP)',
        'API contract (JSON/YAML)',
        'Security report (PDF)',
        'Walkthrough (MP4)',
      ],
      criteria: const [
        ('Functionality', 30.0),
        ('Security', 25.0),
        ('Architecture', 15.0),
        ('Verification', 20.0),
        ('Defense', 10.0),
      ],
    ),
    draft(
      kind: AcademicProjectKind.graduation,
      titleEn: 'Accessible university services platform',
      titleAr: 'منصة جامعية للخدمات الميسرة',
      minMembers: 6,
      maxMembers: 10,
      days: 168,
      scope: ProjectTeamScope.sameCollege,
      level: 4,
      requirements:
          'Prototype synthetic academic workflows using least privilege, responsive layout, localization, audit trails and recovery. Verify role isolation and accessibility across device widths.',
      files: const [
        'Thesis (PDF)',
        'Defense (PPTX)',
        'Build (APK/ZIP)',
        'Source (ZIP)',
        'Design specification (PDF)',
        'Test evidence (ZIP)',
      ],
      criteria: const [
        ('Workflows', 25.0),
        ('Security', 20.0),
        ('Accessibility', 20.0),
        ('Testing and architecture', 25.0),
        ('Defense', 10.0),
      ],
    ),
    draft(
      kind: AcademicProjectKind.general,
      titleEn: 'Campus sustainability proposal',
      titleAr: 'مقترح الاستدامة في الحرم الجامعي',
      minMembers: 3,
      maxMembers: 8,
      days: 42,
      scope: ProjectTeamScope.sameCollege,
      level: 1,
      requirements:
          'Analyze synthetic resource consumption, document assumptions, compare three alternatives, estimate costs and impact, and propose measurable improvements.',
      files: const [
        'Research report (PDF)',
        'Workbook (XLSX)',
        'Presentation (PPTX)',
        'Poster (PNG/PDF)',
      ],
      criteria: const [
        ('Evidence', 30.0),
        ('Analysis', 30.0),
        ('Feasibility', 25.0),
        ('Presentation', 15.0),
      ],
    ),
    draft(
      kind: AcademicProjectKind.general,
      titleEn: 'Student innovation challenge',
      titleAr: 'تحدي الابتكار الطلابي',
      minMembers: 1,
      maxMembers: 5,
      days: 28,
      scope: ProjectTeamScope.sameCollege,
      level: 2,
      requirements:
          'Validate a campus problem using consented or synthetic feedback, compare alternatives, prototype a solution, evaluate usability and identify constraints.',
      files: const [
        'Proposal (DOCX/PDF)',
        'Prototype (ZIP)',
        'Pitch deck (PPTX)',
        'Walkthrough (MP4)',
      ],
      criteria: const [
        ('Problem definition', 25.0),
        ('Prototype', 35.0),
        ('Evaluation', 25.0),
        ('Pitch', 15.0),
      ],
    ),
  ];
}
