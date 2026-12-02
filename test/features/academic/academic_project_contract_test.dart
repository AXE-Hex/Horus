import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/data/models/academic_project_mapper.dart';
import 'package:horus/features/academic/domain/academic_project.dart';

void main() {
  test('catalog keeps published projects with optional blank requirements', () {
    final projects = AcademicProjectMapper.projects([
      {
        'id': 'project',
        'title_en': 'Published lab project',
        'title_ar': 'مشروع المختبر',
        'department_id': 'department',
        'college_id': 'college',
        'semester_id': 'term',
        'study_level': 2,
        'project_kind': 'specialization',
        'team_scope': 'same_college',
        'min_members': 1,
        'max_members': 4,
        'requirements': '',
        'deliverables': [],
        'rubric': [],
        'opens_at': '2026-12-01T08:00:00Z',
        'team_deadline': '2026-12-10T16:00:00Z',
        'submission_deadline': '2026-12-20T16:00:00Z',
        'lifecycle': 'published',
        'server_now': '2026-12-02T08:00:00Z',
      },
    ]);

    expect(projects.single.requirements, isEmpty);
    expect(projects.single.teamRegistrationOpen, isTrue);
  });

  test('team scope wire contracts match the backend', () {
    expect(ProjectTeamScope.values.map((item) => item.wire), [
      'same_section',
      'same_group',
      'same_specialization',
      'same_college',
    ]);
    for (final scope in ProjectTeamScope.values) {
      expect(ProjectTeamScope.parse(scope.wire), scope);
    }
  });

  test(
    'draft uses term, course, program and UTC deadlines without client identity',
    () {
      final draft = AcademicProjectMapper.draftToRpc(
        ProjectDraft(
          departmentId: 'department',
          semesterId: 'term',
          courseId: 'course',
          programId: 'program',
          studyLevel: 3,
          kind: AcademicProjectKind.course,
          titleEn: 'Project',
          titleAr: 'Project',
          description: '',
          scope: ProjectTeamScope.sameSection,
          minMembers: 3,
          maxMembers: 5,
          requirements: 'Report',
          deliverables: const [
            ProjectDeliverable(
              id: 'report',
              title: 'Report',
              kind: 'text',
              required: true,
            ),
          ],
          rubric: const [
            ProjectRubricItem(id: 'quality', title: 'Quality', points: 10),
          ],
          opensAt: DateTime.utc(2026, 12, 2),
          teamDeadline: DateTime.utc(2026, 12, 9),
          submissionDeadline: DateTime.utc(2026, 12, 16),
        ),
      );
      expect(draft['p_course_id'], 'course');
      expect(draft['p_program_id'], 'program');
      expect(draft['p_study_level'], 3);
      expect(draft['p_min_members'], 3);
      expect(draft['p_max_members'], 5);
      expect(draft['p_team_scope'], 'same_section');
      expect(draft['p_opens_at'], '2026-12-02T00:00:00.000Z');
      expect(draft.containsKey('p_user_id'), isFalse);
    },
  );
}
