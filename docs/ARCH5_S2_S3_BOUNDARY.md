# ARCH-5 S2 / S3 Boundary

ARCH-5 adds no S2 or S3 business behavior and changes no database schema/data.

| Area | ARCH-5 treatment | Explicitly not implemented |
|---|---|---|
| Assignments | Unavailable state because no current supported assignment workflow exists. | Assignment creation/submission/deadlines/grading. |
| Grades | Marked FUTURE_S2. Existing global grade surfaces remain outside the workspace. | Grade components/editor, publication/review, GPA/transcript computation, FR/F/ABS processing, academic progress/action plans. |
| Attendance | Existing signed-in student's read-only records, filtered by course. Staff gets an unavailable state in this view. | S3 presence/absence session mutation, timing locks, 20% deprivation, server-time enforcement. |
| Exams | Read-only display of existing course exam events when present. | Exam scheduling/planning, room assignment, publishing, conflict validation. |
| Schedule | Read-only current student selected-section or scoped staff course schedule. | Institutional Schedule Builder and registration/timetable business rules. |
| Messages | No Course Chat tab; ARCH-4 conversation model has no course association. | New course conversation schema or messaging workflow. |

Any later S2/S3 work must be planned and implemented in its own authorized phase.
