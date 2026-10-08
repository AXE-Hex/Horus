# ARCH-5 Courses Implementation

## Outcome

Started from `feat/s1-student-registration` at `f19a418ee22dce7366cb73c139e73649c06da45e`.

The Courses branch now has a source-backed course list and nested course workspace. `/courses/:courseId` loads the authorized course context; section paths keep that ID in the URL and remain in the stateful Courses shell branch. Course registration remains in University and its repository/RPC flow was not changed. No schema, permission, RLS, or production data change was made.

## Course list

`CoursesScreen` reads `courseCatalogProvider`. Students with `courses.enroll` see enrolled/pending courses and the current catalog; only approved enrollments open a workspace. Teaching staff see rows assigned through `courses.professor_id` as the existing query returns them; TA course IDs come only from active explicit `teaching_assistants.course_id` assignments; scoped managers can see active courses in their profile department/college where the existing permission permits. All of these require the unchanged `/courses` route grant (`courses.enroll` or `courses.manage`); UI-A0C role evidence lists the default TA role as hidden from `/courses`, so a TA without one of those grants cannot enter this root. The implementation adds no permission. IDs are deduplicated. No instructor/progress/unread metrics are fabricated.

## Workspace sections

- Overview: course code/name/description/credit hours and registered student group/section if the existing schedule supplies it.
- Posts / Announcements: existing course-filtered announcement rows.
- Materials: existing shared file metadata and the existing permission-gated upload dialog.
- Assignments: intentional unavailable state; no current assignment submission workflow exists.
- Attendance: existing signed-in student's course-filtered read and page-local status totals; no staff workflow or S3 behavior added.
- Grades: unavailable; grade entry/publication/transcript logic remains outside this phase.
- Schedule: the signed-in student's existing selected registration section, or current course schedule for scoped staff.
- Exams: read-only current-semester course exam rows; no schedule/publish actions.
- People / Groups: permitted links to existing group and TA management views, with a visible notice that their existing backend/UI scope is profile-wide rather than selected-course scoped.
- Files / collaboration: merged into Materials per UI-A1; `/files` remains an alias. No chat or file-open action was invented.

## Authorization and boundaries

The route guard inherits the existing `/courses` capability requirement (`courses.enroll` OR `courses.manage`). Before rendering a workspace the repository calls `can_access_course(p_course_id)`; subsequent SELECT/Storage policies remain authoritative. Upload visibility requires `materials.upload`; group and TA entries require their existing permissions. This client gating is not an authorization replacement.

The implementation leaves legacy routes `/attendance`, `/manage-groups`, `/manage-tas`, and `/professor-dashboard` in place. The latter stays non-primary. Some legacy management actions still require `ProfessorProfile` in `state.extra`; ARCH-5 did not break those contracts.

## Verification boundary

Focused tests cover workspace identity, announcement empty state, unavailable assignments, Arabic course-name selection, nested-route capability inheritance, Courses shell selection, and existing shell behavior. They are widget/router tests, not live backend end-to-end verification. Full validation results are in `ARCH5_COURSES_TEST_REPORT.md`.
