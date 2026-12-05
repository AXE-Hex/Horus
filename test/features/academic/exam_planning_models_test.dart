import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/features/academic/data/models/exam_planning_models.dart';

DbRow draftRow(String status, {bool published = false}) => DbRow({
  'id': 'draft',
  'exam_type': 'final',
  'date': '2027-01-10',
  'start_time': '09:30:00',
  'end_time': '11:00:00',
  'room_id': 'room',
  'room_name': '201',
  'building': 'H',
  'updated_at': '2026-12-04T23:36:06.123456+00:00',
  'workflow_status': status,
  'published': published,
});

void main() {
  test('submitted and approved exams lock ordinary teaching staff', () {
    final submitted = ExamPlanningDraft.fromRow(draftRow('submitted'));
    expect(submitted.canEdit(false), isFalse);
    expect(submitted.canEdit(true), isTrue);
    expect(submitted.canSubmit(true), isFalse);
    final approved = ExamPlanningDraft.fromRow(
      draftRow('approved', published: true),
    );
    expect(approved.canEdit(false), isFalse);
    expect(approved.canEdit(true), isTrue);
    final returned = ExamPlanningDraft.fromRow(draftRow('returned'));
    expect(returned.canSubmit(false), isTrue);
    expect(
      ExamPlanningDraft.fromRow(
        draftRow('returned', published: true),
      ).canSubmit(false),
      isFalse,
    );
    expect(approved.revision, '2026-12-04T23:36:06.123456+00:00');
  });

  test('unknown workflow states fail closed', () {
    expect(
      () => ExamPlanningDraft.fromRow(draftRow('unrecognized')),
      throwsArgumentError,
    );
  });

  test('rooms require approved type and sufficient group capacity', () {
    ExamPlanningRoom room(String kind, int capacity) =>
        ExamPlanningRoom.fromRow(
          DbRow({
            'id': 'room',
            'room_name': '201',
            'building': 'H',
            'room_kind': kind,
            'capacity': capacity,
          }),
        );
    expect(room('lecture_hall', 90).fits(90), isTrue);
    expect(room('lecture_hall', 89).fits(90), isFalse);
    expect(room('lab', 100).fits(90), isFalse);
  });

  test('multiple study-level projections do not duplicate group editors', () {
    final row = {
      'group_id': 'g',
      'group_name': 'A',
      'course_id': 'c',
      'course_code': 'CS 101',
      'capacity': 90,
      'drafts': [draftRow('draft').values],
    };
    final workspace = ExamPlanningWorkspace.fromRows(
      DbRow({
        'can_approve': true,
        'course_groups': [
          row,
          {...row, 'study_level': 2},
        ],
      }),
      const [],
    );
    expect(workspace.groups, hasLength(1));
    expect(workspace.groups.single.missingTypes, [PlannedExamType.midterm]);
  });
}
