# ARCH-5 Courses Permission Matrix

| Surface/action | Client capability | Data/backend authority | ARCH-5 behavior |
|---|---|---|---|
| `/courses` and nested workspace | `courses.enroll` OR `courses.manage` (inherited by nested paths) | Route admission only; not data authorization | Stable across role types. |
| Student catalog/enrolled list | `courses.enroll` | SELECT on courses/enrollments under existing RLS; approved enrollment IDs are workspace-openable | Pending records can appear in Enrolled but cannot open workspace until approved. |
| Teaching course list | Existing professor assignment and `courses.manage` route access | `courses.professor_id` query plus RLS | Only courses returned by the existing professor-assignment query are listed; it does not currently add an active-state filter. |
| TA course list | TA role plus existing course capability admission | Active `teaching_assistants.course_id` rows and RLS; `can_access_course` gates selected course | Only explicit active assignments are considered. No TA-wide professor access is inferred. The default TA role was HIDDEN on ACAD-004 in UI-A0C; without `courses.enroll` or `courses.manage`, route admission remains denied, unchanged. |
| Department/college scoped course list | `courses.manage` and `departments.manage` | Department query/RLS and `can_access_course` | Adds only active courses in profile scope. |
| Announcements/material reads | Course route capability | `announcements` / `shared_files` RLS and course access helper | Reads are data scoped by backend policies. |
| Material upload | `materials.upload` | Existing Storage and `shared_files` policies/helpers; authenticated owner and course teaching/manage scope | Button hidden without capability; backend remains authoritative. |
| Attendance | Existing student identity and `courses.enroll` in this workspace presentation | Attendance SELECT filters current `student_id` and `course_id`; RLS remains authoritative | Student read-only. Non-student teaching views are explicitly unavailable here. |
| Schedule/exam reads | Course route capability | Existing `can_access_course`/course scoped SELECT policies | Read-only. No master schedule/exam mutations. |
| Groups / TAs | `groups.manage`, `teaching_assistants.manage` respectively | Existing route checks and existing database policies | Workspace links preserve legacy state.extra and note its broader existing scope. |

Current relevant authorization helpers/policies are in `supabase/migrations/20260929205453_require_academic_permissions_for_owned_records.sql`, `20260928222244_close_audit_authorization_findings.sql`, and `20260928170000_rls_database_authorization.sql`. No policy was changed.
