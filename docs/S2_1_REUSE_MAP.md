# S2-1 Schema Reuse Map

Status: inspected before implementation. This map is based on the repository migrations and the read-only local schema inspection on the S2-1 work branch. No application or database changes are made by this document.

## Canonical entities reused

| S2-1 concept | Existing canonical source | Reuse decision |
|---|---|---|
| Course identity | `public.courses.id`; course display values `code`, `name_en`, `name_ar`, `credit_hours`, `department_id` | Reference `courses.id`; snapshot course identity/display/credit values on each S2 attempt. Resolve college through `courses.department_id → departments.college_id`. Never use display name or section as context identity. |
| Academic term | `public.semesters.id`, with stable code/name/year fields | Reference `semesters.id` for new grading contexts. Preserve term code/name/year snapshots on attempts. Legacy free-text semester remains compatibility data. |
| Student academic approval / attempt source | `public.enrollments.id`, `student_id`, `course_id`, `semester_id`, `status`, `approved_at`; S1 confirmation creates approved enrollment rows transactionally. | Do not rewrite S1 registration behavior. Add one immutable S2 attempt per approved enrollment ID, created by a database trigger and protected by unique enrollment binding. Retakes remain separate enrollment/attempt records. |
| Selected section context | S1 `public.student_course_registrations` and `public.enrollments`; S1 rows carry group/section/subsection IDs and labels where available. | Snapshot selected section/subsection IDs and labels as informational history. Never create a separate grading context by section. |
| Teaching assignment | `public.schedules` with `course_id`, `semester_id`, `professor_id`, `teaching_assistant_id`, and section/subsection scope; `public.teaching_assistants` is course-level legacy support without term/component permissions. | Validate professor/TA assignment against schedule rows for the exact course and semester. Do not treat role or the legacy TA relation alone as assignment to a grading context. |
| Institutional scope | `courses.department_id → departments.college_id`; scoped profile fields and helpers. | Derive College from canonical course/department at context creation and retain it on the grading context/policy resolution record. |
| RBAC | `public.permissions`, `role_definitions`, `role_permissions`, `user_roles`, `public.has_permission(text)`, scoped helpers including `can_manage_course`, `can_manage_college_departments`, and `can_teach_course`. | Reuse permission catalog and scoped helpers. Do not add role-name authorization or broaden role grants. Use `grades.manage` plus explicit assignment/Lead checks for Professor actions; existing College configuration scopes remain global `colleges.manage` and matching College `departments.manage`. |
| Legacy grading | `public.grade_scales`, `public.grades`, `public.semester_gpa` | Keep as legacy compatibility surfaces; do not reinterpret or silently migrate legacy grades. New versioned S2 policies/results use separate canonical tables because the legacy model has no version history, dynamic components, attempt binding, or full workflow audit. |
| Parent denial | Security hardening migration removed Parent academic-read grants pending a trusted relationship model. | Preserve the current deny-by-default contract; do not add Parent policies. |
| Updated timestamps / security conventions | `public.horus_set_updated_at`; hardened RLS conventions (`ENABLE` + `FORCE`, restrictive active-account boundary), revoke direct writes, scoped `SECURITY DEFINER` functions with pinned search path. | Follow existing conventions. New critical mutation paths are narrow database functions; ordinary authenticated direct table writes remain revoked. |

## Structural consequences

- Canonical grading-context identity is `(course_id, semester_id)` and does not contain section, Professor, or student identity.
- One new immutable academic-attempt snapshot is bound to each approved `enrollments.id`. Existing local data showed 9 approved enrollments, all with `semester_id` and `approved_at`; this supports honest legacy backfill using current catalog values tagged as legacy-derived, not falsely historical values.
- The existing enrollment uniqueness key already permits a later-term retake, while S2 attempt uniqueness is by enrollment ID. No grade result is keyed only by student/course.
- The legacy `grades` table has three local rows but lacks the required attempt/policy snapshots; those rows will not receive fabricated S2 policy references.
- Existing `schedules` contains term-scoped Professor/TA IDs, so assignment checks can be tied to the same course and term without inventing a parallel teaching-assignment model.
- No new application permission grant is needed for foundation data. New writes can use existing narrowly scoped configuration permissions and explicit server-side academic assignment checks; S2-2/3 permissions remain closed until their phases.
- The approved later-phase decisions S2D-04 through S2D-10 remain untouched. S2-1 will not create mark-entry tables or GPA/Action Plan calculations where these decisions are required.

## Local data safety observation

Read-only aggregate inspection of the already existing local Horus database returned 9 approved enrollments, 3 legacy `grades` rows, and 2 `semester_gpa` rows. All 9 approved enrollments had non-null `semester_id` and `approved_at`. The existing local database was not reset. Fresh migration replay and tests will run only in an isolated local Supabase project.
