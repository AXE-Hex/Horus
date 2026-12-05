import 'package:horus/core/data/db_row.dart';

enum ExamPlanningStatus { draft, submitted, returned, approved }

enum PlannedExamType {
  midterm,
  finalExam;

  String get dbValue => this == midterm ? 'midterm' : 'final';

  static PlannedExamType fromDb(String value) => switch (value) {
    'midterm' => midterm,
    'final' => finalExam,
    _ => throw const FormatException('Unsupported exam planning type'),
  };
}

class ExamPlanningTerm {
  ExamPlanningTerm.fromRow(DbRow row)
    : id = row.requiredString('id'),
      code = row.requiredString('code'),
      nameEn = row.requiredString('name_en'),
      nameAr = row.optionalString('name_ar'),
      start = row.requiredDateTime('start_date'),
      end = row.requiredDateTime('end_date'),
      isCurrent = row.boolOr('is_current', false);

  final String id, code, nameEn;
  final String? nameAr;
  final DateTime start, end;
  final bool isCurrent;
}

class ExamPlanningRoom {
  ExamPlanningRoom.fromRow(DbRow row)
    : id = row.requiredString('id'),
      name = row.requiredString('room_name'),
      building = row.requiredString('building'),
      kind = row.requiredString('room_kind'),
      capacity = row.requiredInt('capacity');

  final String id, name, building, kind;
  final int capacity;

  bool fits(int groupCapacity) =>
      (kind == 'lecture_hall' || kind == 'classroom') &&
      capacity >= groupCapacity;
}

class ExamPlanningDraft {
  ExamPlanningDraft.fromRow(DbRow row)
    : id = row.requiredString('id'),
      type = PlannedExamType.fromDb(row.requiredString('exam_type')),
      date = row.requiredDateTime('date'),
      start = row.requiredString('start_time'),
      end = row.requiredString('end_time'),
      roomId = row.requiredString('room_id'),
      roomName = row.requiredString('room_name'),
      building = row.requiredString('building'),
      revision = row.requiredString('updated_at'),
      status = ExamPlanningStatus.values.byName(
        row.requiredString('workflow_status'),
      ),
      published = row.boolOr('published', false),
      comment = row.optionalString('review_comment');

  final String id, start, end, roomId, roomName, building, revision;
  final DateTime date;
  final PlannedExamType type;
  final ExamPlanningStatus status;
  final bool published;
  final String? comment;

  bool canEdit(bool dean) =>
      dean ||
      (!published &&
          (status == ExamPlanningStatus.draft ||
              status == ExamPlanningStatus.returned));

  bool canSubmit(bool dean) =>
      canEdit(dean) &&
      (status == ExamPlanningStatus.draft ||
          status == ExamPlanningStatus.returned);
}

class ExamPlanningGroup {
  ExamPlanningGroup.fromRow(DbRow row)
    : groupId = row.requiredString('group_id'),
      groupName = row.requiredString('group_name'),
      courseId = row.requiredString('course_id'),
      courseCode = row.requiredString('course_code'),
      capacity = row.requiredInt('capacity'),
      drafts = List.unmodifiable(
        row.rowsOrEmpty('drafts').map(ExamPlanningDraft.fromRow),
      );

  final String groupId, groupName, courseId, courseCode;
  final int capacity;
  final List<ExamPlanningDraft> drafts;

  List<PlannedExamType> get missingTypes => PlannedExamType.values
      .where((type) => !drafts.any((draft) => draft.type == type))
      .toList(growable: false);
}

class ExamPlanningWorkspace {
  ExamPlanningWorkspace.fromRows(DbRow row, Iterable<ExamPlanningRoom> rooms)
    : canApprove = row.boolOr('can_approve', false),
      rooms = List.unmodifiable(rooms),
      groups = List.unmodifiable(
        {
          for (final group in row.rowsOrEmpty('course_groups'))
            (
              group.requiredString('group_id'),
              group.requiredString('course_id'),
            ): ExamPlanningGroup.fromRow(
              group,
            ),
        }.values,
      );

  final bool canApprove;
  final List<ExamPlanningRoom> rooms;
  final List<ExamPlanningGroup> groups;
}
