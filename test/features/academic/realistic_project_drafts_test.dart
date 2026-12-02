import 'package:flutter_test/flutter_test.dart';
import 'package:horus/features/academic/data/models/academic_project_mapper.dart';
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
    expect(
      drafts.map((draft) => draft.maxMembers).toSet().length,
      greaterThanOrEqualTo(5),
    );
    expect(drafts, hasLength(9));
    expect(drafts.map((draft) => draft.titleEn).toSet().length, drafts.length);
  });

  test('file selection checks extension, size and path names', () {
    final rules = ProjectFileConstraints(
      allowedExtensions: ['PDF', 'pptx', 'pdf'],
      maxBytes: 1024,
    );
    expect(rules.allowedExtensions, ['pdf', 'pptx']);
    expect(rules.acceptsSelection('report.PDF', 1024), isTrue);
    expect(rules.acceptsSelection('slides.pptx', 1), isTrue);
    expect(rules.acceptsSelection('report.pdf', 1025), isFalse);
    expect(rules.acceptsSelection('report.pdf', 0), isFalse);
    expect(rules.acceptsSelection('report.pdf.exe', 1), isFalse);
    expect(rules.acceptsSelection('../report.pdf', 1), isFalse);
    expect(rules.acceptsSelection(r'folder\report.pdf', 1), isFalse);
    expect(rules.acceptsSelection('.pdf', 1), isFalse);
    expect(
      () =>
          ProjectFileConstraints(allowedExtensions: ['../pdf'], maxBytes: 1024),
      throwsFormatException,
    );
  });

  test('legacy file deliverable keeps its original wire contract', () {
    final row = {
      'id': 'report',
      'title': 'Report',
      'kind': 'file',
      'required': true,
    };
    final item = AcademicProjectMapper.deliverable(row);
    expect(item.fileConstraints, isNull);
    expect(AcademicProjectMapper.deliverableToJson(item), row);
  });

  test('fixtures obey draft scope, deadline and rubric contracts', () {
    for (final draft in drafts) {
      expect(draft.courseId != null, draft.kind == AcademicProjectKind.course);
      expect(draft.minMembers, greaterThanOrEqualTo(1));
      expect(draft.maxMembers, greaterThanOrEqualTo(draft.minMembers));
      expect(draft.maxMembers, lessThanOrEqualTo(50));
      expect(draft.opensAt.isBefore(draft.teamDeadline), isTrue);
      expect(draft.teamDeadline.isBefore(draft.submissionDeadline), isTrue);
      expect(
        draft.deliverables.map((item) => item.id).toSet().length,
        draft.deliverables.length,
      );
      expect(
        draft.rubric.fold<double>(0, (sum, item) => sum + item.points),
        100,
      );
      expect(draft.deliverables.any((item) => item.kind == 'file'), isTrue);
      for (final item in draft.deliverables.where(
        (item) => item.kind == 'file',
      )) {
        final rules = item.fileConstraints!;
        final restored = AcademicProjectMapper.deliverable(
          AcademicProjectMapper.deliverableToJson(item),
        );
        expect(
          restored.fileConstraints!.allowedExtensions,
          rules.allowedExtensions,
        );
        expect(restored.fileConstraints!.maxBytes, rules.maxBytes);
      }
      expect(
        AcademicProjectMapper.draftToRpc(draft)['p_department_id'],
        'fixture-department',
      );
    }
  });
}
