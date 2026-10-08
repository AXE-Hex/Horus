# ARCH-5 Course Workspace Contract

The workspace is one course-contextual surface shared across roles. Its stable context is `courseId` in the path. The title exposes course code and localized name; section navigation is secondary and does not replace Horus primary navigation. Switching sections keeps the course ID.

| UI-A1 destination | ARCH-5 state | Current behavior / boundary |
|---|---|---|
| Overview | MIGRATED_WORKING | Actual course fields; student section label only when existing registration schedule provides it. |
| Posts / Announcements | MIGRATED_WORKING | SELECT from existing `announcements` through `SharedRepository`, filtered by course ID. |
| Materials | MIGRATED_WORKING | SELECT `shared_files`; upload only with `materials.upload`. File actions re-read scoped metadata through RLS, validate its course/uploader/file path, then issue a 60-second private Storage URL for opening or attachment download. |
| Assignments | NOT_CURRENTLY_SUPPORTED | Explicit unavailable state; no assignment backend/UI flow found. |
| Attendance | MIGRATED_WORKING, student read-only | Existing current user's records filtered by course; page size 50. Staff receives unavailable state; no S3 logic. |
| Grades | FUTURE_S2 | No course grade workflow; University grade/transcript screens remain where they are. |
| Schedule | MIGRATED_WORKING | Student uses registered group/section schedule; scoped staff reads selected course schedule. |
| Exams | MIGRATED_WORKING, read-only | Current-semester course events only; institutional exam planning/publishing is not added. |
| People | EXISTING_DEBT | No course roster provider exists. Existing scoped group/TA entry points remain permission-gated. |
| Groups / Sections | EXISTING_DEBT | Student's selected logical group/section is shown when present. Legacy professor manager remains profile-wide. |
| Files / collaboration | MERGED_BY_UI_A1 | One Materials list. Open/download delegates a short-lived authorized Storage URL to the browser/OS; device save behavior still requires runtime verification. No course-chat relation is added. |

`/courses/:courseId/:section` uses the path section value. Unknown sections redirect to overview. The old Files alias redirects to Materials. No `state.extra` is required for the new workspace.
