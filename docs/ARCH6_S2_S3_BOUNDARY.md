# ARCH-6 S2 / S3 Boundary

ARCH-6 routes current academic read surfaces but adds no grade, GPA,
transcript, progress, attendance, or exam business logic.

## S2 remains future

- Final grading scale and course-grade publication semantics.
- Repeated-attempt GPA rules and FR/F/ABS handling.
- Dean grade review/publication workflow.
- Transcript computation and authoritative academic progress/action-plan
  engine.
- Advisor recovery/action-plan workflows.

Existing `/grades`, `/transcript`, `/progress`, `/action-plan`, and
`/subject-result` behavior is retained as-is. In particular, A0C documents
unknown progress requirement counts and legacy subject/transcript presentation
fields; ARCH-6 does not relabel them authoritative.

## S3 remains future

- Attendance recording rules, session timing locks, absence thresholds, and
  server-time enforcement.
- Collaborative exam drafting/publication, room/student assignment, approval,
  and exam-conflict workflows.

`/exam-schedule` remains a current read-only surface with its documented
room/seat fallback values. Course attendance remains in Courses; no new
university-wide attendance action was added.

No schema, data, RPC, RLS, or permission changes were made for S2/S3.
