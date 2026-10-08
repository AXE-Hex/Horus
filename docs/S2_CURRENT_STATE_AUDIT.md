# S2 Current State Audit

Audit date: 2026-10-03
HEAD: 96da25e79c8c02cc7ab1a58e9ef0561460be93a4
Scope: repository source, migrations, seed definitions, local authorization, and existing tests. No runtime database was queried.

## State key
EXISTING_WORKING = complete current behavior; EXISTING_PARTIAL = persisted/UI/data path without full S2 contract; UI_ONLY = presentation without authoritative business persistence; PLACEHOLDER = fallback/example not authoritative; LEGACY_DATA_PATH = old schema path; NOT_IMPLEMENTED = no current implementation.

## Inventory

| Area | State | Evidence |
|---|---|---|
| Grade scale/config | EXISTING_PARTIAL / LEGACY_DATA_PATH | Migration 008 defines grade_scales with nullable college_id, letter, min_score, max_score, gpa_points, is_passing. No active-scale precedence/version/history or canonical bands. RLS supports global/college-shaped rows; app has no configuration flow found. |
| Grade components | EXISTING_PARTIAL / LEGACY_DATA_PATH | grades has fixed nullable coursework, midterm, practical, final_exam columns. No component identity/maxima entity or component-level grant. |
| Student marks | EXISTING_PARTIAL / LEGACY_DATA_PATH | grades persists the fixed marks and total; typed model reads them. Seed rows are not evidence of workflow completeness. |
| Professor grade entry | EXISTING_PARTIAL | AcademicRepository.submitGrade upserts the old fixed fields. No Course Workspace editor, submit-for-review flow or workflow state found. Legacy RLS gates writes with grades.manage and can_teach_course. |
| TA grade entry | NOT_IMPLEMENTED for S2 | can_teach_course recognizes active TA assignment, but no component-level grants exist; default TA grade permission was not evidenced. Attendance permission is separate. |
| Submission workflow | NOT_IMPLEMENTED | No DRAFT/SUBMITTED/RETURNED/PUBLISHED state machine, transition RPC or attribution. is_published is only a boolean. |
| Dean review | NOT_IMPLEMENTED | No grade-specific review queue, return operation, publish permission or transition exists. General review helpers are not the S2 workflow. |
| Publication | EXISTING_PARTIAL / LEGACY_DATA_PATH | is_published and published_at exist and student reads are publication-gated. No immutable transition/audit model. |
| Subject Result | EXISTING_PARTIAL / LEGACY_DATA_PATH | SubjectResultsScreen reads published rows through a legacy transformer with fixed component labels and no component maxima. |
| Transcript | EXISTING_PARTIAL / LEGACY_DATA_PATH | TranscriptScreen reads published rows, grouped by legacy semester text. grades has no attempt sequence or immutable course/credit/scale snapshot. UNIQUE(student_id, course_id, semester) allows one row per term. |
| Semester GPA | EXISTING_PARTIAL | semester_gpa stores semester_gpa, credit totals, quality_points, is_official. No authoritative calculation procedure/formula found. |
| Cumulative GPA | EXISTING_PARTIAL | Stored in semester_gpa and consumed by S1 snapshots. AcademicSummary also computes a client-side weighted mean from published gpa_points and current course credit_hours; that is not an approved formula. |
| Course attempts | NOT_IMPLEMENTED as history model | Enrollment/grade rows carry course/term but have no attempt sequence, active GPA attempt, replacement relation or retake history contract. |
| Academic Progress | EXISTING_PARTIAL / PLACEHOLDER | Screen shows published recorded credits plus placeholder requirement rows. No authoritative program requirements/denominator or completion engine found. |
| Action Plan | EXISTING_PARTIAL / LEGACY_DATA_PATH | action_plan_items stores student/course/term/year/status/grade_letter/notes. Status is planned/enrolled/passed/failed/withdrawn. A read screen and repository update method exist; no GPA trigger, plan lifecycle, advisor creation flow or automatic closure. |

## Current canonical entities and paths

- Catalog identity is courses.id (UUID); courses.code is unique catalog/display code.
- Term uses semesters.id where populated; legacy semester text remains and some FKs are nullable.
- enrollments identifies student + course + semester, with a unique constraint for that tuple. S1 stores group/section context on registration records.
- Teaching assignment includes a single catalog-level courses.professor_id, teaching_assistants(profile_id, professor_id, optional course_id, is_active), and S1 schedule-slot professor_id/teaching_assistant_id assignments scoped to semester and course subsection. No grade-structure owner or term/section/component TA grant is present.
- No course_offering entity exists. grades has no enrollment/group/section reference; its uniqueness key omits section/attempt identity.
- Student path: studentGradesProvider → AcademicRepository.getStudentGrades(auth user ID) → grades joined to current courses; provider filters published, and RLS also limits student self-read to published rows.
- Legacy write path: AcademicRepository.submitGrade upserts fixed fields by student_id/course_id/semester. It is not an S2 workflow.
- S1 GPA source: official semester_gpa cumulative snapshot → registration_priority_snapshots → atomic registration confirmation.
- Transcript screen reads via studentGradesProvider; getTranscript is another repository method but does not provide attempt history.
- Action Plan path: actionPlanProvider → getActionPlan; updateActionPlanItem exists.

The initial RBAC seed included Parent grades.read, students.progress.read and attendance.read. The later forward-only migration `20260928222244_close_audit_authorization_findings.sql` explicitly deletes those Parent academic permissions and documents that they remain disabled until a trusted parent/student relationship is modeled and verified. No later migration re-grants them. Treat the later migration as the current repository contract. Generic reviewer policies remain in source, but the default Parent role no longer has the required academic permissions; do not reintroduce them for S2 without an approved trusted relationship policy.

The inventory confirms legacy support, not that S2 has started. GPA formula, workflow, attempt history, and S2 Action Plan lifecycle remain unimplemented.
