import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/domain/academic_project.dart';

import 'support/realistic_project_drafts.dart';

void main() {
  final drafts = realisticProjectDrafts(
    departmentId: 'fixture-department',
    semesterId: 'fixture-term',
    courseId: 'fixture-course',
    opensAt: DateTime.utc(2026, 12, 2),
  );

  test('realistic fixtures cover four project kinds and diverse teams', () {
    expect(
      drafts.map((draft) => draft.kind).toSet(),
      AcademicProjectKind.values.toSet(),
    );
    expect(drafts.map((draft) => draft.maxMembers).toSet().length,
        greaterThanOrEqualTo(5));
    expect(drafts.map((draft) => draft.titleEn).toSet().length, drafts.length);
  });

  test('fixtures obey draft scope, deadline and rubric contracts', () {
    for (final draft in drafts) {
      expect(draft.courseId != null, draft.kind == AcademicProjectKind.course);
      expect(draft.minMembers, greaterThanOrEqualTo(1));
      expect(draft.maxMembers, greaterThanOrEqualTo(draft.minMembers));
      expect(draft.maxMembers, lessThanOrEqualTo(50));
      expect(draft.opensAt.isBefore(draft.teamDeadline), isTrue);
      expect(draft.teamDeadline.isBefore(draft.submissionDeadline), isTrue);
      expect(draft.deliverables.map((item) => item.id).toSet().length,
          draft.deliverables.length);
      expect(draft.rubric.fold<double>(0, (sum, item) => sum + item.points), 100);
      expect(draft.deliverables.any((item) => item.kind == 'file'), isTrue);
      expect(draft.toRpc()['p_department_id'], 'fixture-department');
    }
  });
}
