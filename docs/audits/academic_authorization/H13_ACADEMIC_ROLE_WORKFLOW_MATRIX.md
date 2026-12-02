# Academic role and action coverage

The [canonical tracker](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) owns task status. The [authority register](../../registers/AUTHORITY_DECISION_REGISTER.csv) still requires external verification for all 21 decisions. The [443-policy matrix](../../registers/PERMISSION_POLICY_MATRIX_443.csv), [48 resource roles](../../registers/HORUS_RESOURCE_LOCAL_ROLES_48_CANDIDATES.csv) and [proposal coverage register](../../registers/HORUS_AUTHORIZATION_UI_PERMISSION_COVERAGE_443_PLUS_CANDIDATES.csv) enumerate proposed actions. The routes below are checked-in capability surfaces. Each data operation requires backend authorization.

## Runtime roles and outstanding journeys

Identifiers are defined in [role_types.dart](../../../lib/core/auth/role_types.dart). The live Auth projection determines effective capabilities. Roles shared by a group are listed explicitly.

| Role identifier | Resource scope and responsibility | Current destinations and traces | Outstanding acceptance |
| --- | --- | --- | --- |
| student, regularStudent, freshman, classRepresentative | Own records and assigned learning resources. Representation needs a separate assignment. | University, Courses, Registration, Schedule, Results, Attendance, Progress, Digital ID, Finance and My Access. S1–S3, C1, A1 | Submission through authorized result, project delivery, first-term eligibility, representative authority and device matrix |
| teachingAssistant | Active course, section and delegated action | Courses, Attendance, delegated Course Grades. T1–T2, C1, A1 | Course-level attendance status and attribution verified locally. Exact session attendance and its private student readback verified locally. Unauthorized publication coverage remains open. |
| professor, lecturer | Assigned courses and applicable teaching responsibilities | Professor Dashboard alias to Courses, Grades, TA and group management. T1–T3, A1 | Assignment publish–submission–grading journey, supervision, distinct lecturer access |
| academicAdvisor | Assigned advisees and legacy review capability | Advisor Approval. R1, A1 | Assigned legacy review verified locally. Broader registrar queues and H13 approval remain open. |
| registrarOfficer | Legacy registration capability and authorized organization relationship | Registration and Advisor Approval where projected. R1 | Registrar-specific inbox unverified. existing advisor UI queries assigned advisor rows |
| departmentHead, assistantHod | Actual department ancestry. assistants require acting or delegated responsibility | Shared Courses, Schedules and My Access by capability. T1–T3, A1 | Department assignments, workload, escalation, approvals and scope denial |
| academicCoordinator | Explicit coordination or office assignment | Shared routes by projected capability. A1 | Office-specific queue, workflow and escalation |
| dean | Actual faculty scope and authorized actions | Advisor Assignment and My Access. D1, A1 | Existing assign and remove verified locally. Appointment evidence, grants, simulation and faculty audit remain open. |
| rector | Explicit university scope | University and other capability-gated routes. A1 | Leadership scope and institutional approvals |
| librarian | Assigned library resources | No traced academic office route | Establish live library contract and verify least privilege |
| alumni | Approved post-study access | Own-account surfaces when authorized | Verify transcript and read-only alumni policy |
| dormSupervisor | Assigned housing resources | No traced academic office route | Verify housing scope and academic data isolation |
| securityOfficer | Operational security assignment outside academic hierarchy | No traced academic office route | Verify academic decision denial |
| guest | Approved guest scope | Public onboarding and capability-gated routes | Verify guest denial for academic decisions |
| parent | Verified consent and relationship | No traced dependent-record action | Legitimate relationship and consent controls |
| recruiter | Approved external employment scope | No traced academic office route | Verify academic record restrictions |
| Vice-dean and assistant dean offices | Separate faculty office and scope for student affairs, education, postgraduate, research, community and academic operations | Technical H13 office evidence. no equivalent runtime enum identifier | Office-specific workflows and approved competencies |
| University president, vice president, committees and acting appointments | Verified office instrument, effective dates and scope | Legacy rector has a distinct code. Candidate roles remain in the linked registers. | Verify real office mappings and authority before activation |

## Connected action traces and evidence limits

[Route definitions](../../../lib/core/router/routes/) and the [route guard](../../../lib/core/router/route_guard.dart) control navigation. PostgreSQL RLS and RPCs are independently authoritative. The [37-phase schedule tracker](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) records the verification stages.

| ID | Screen and action | State, repository, permission and server boundary | Evidence and remaining work |
| --- | --- | --- | --- |
| S1 | Registration and Schedule Builder. Load choices, select sections, submit and amend where allowed. | Enrollment providers → [RegistrationRepository](../../../lib/features/enrollment/data/repositories/registration_repository.dart) → S1 RPCs, owner/term/section validation and H13 membership checks. | [S1 SQL](../../../supabase/tests/s1_registration.test.sql). Verify rendered submission and denied cases. |
| S2 | Schedule, Exams, Attendance, Grades, Subject Results, Transcript, Progress and Action Plan. Read and filter academic records. | Feature providers → [AcademicRepository](../../../lib/features/academic/data/repositories/academic_repository.dart) → academic row policies, with grade, schedule and attendance capabilities. | [Phase 4 SQL](../../../supabase/tests/phase4_rls_authorization.test.sql) and [previous live audit](../ui_ux/2026-11-11/REPORT.md). Complete row/state/viewport coverage remains open. |
| S3 | Digital ID, Payment, Invoices and Profile. Read own information. edit profile where allowed. | Caller identity, profile scope and invoice ownership. existing finance and profile repositories. | Previous icon/photo sheet, balance and Back checks. Avatar writes and native restart remain open. |
| C1 | Feed, Conversations, Projects and Notifications. Read, filter and interact where authorized. | Feature providers and repositories, conversation membership and project/notification policies. | Existing messaging/project SQL and UI evidence. Preserve paused V4. verify academic submission, Share and notifications separately. |
| T1 | Courses → Workspace Attendance. Load roster, select date and record status. | Staff attendance provider → [StaffAttendanceRepository](../../../lib/features/academic/data/repositories/staff_attendance_repository.dart) → approved enrollment and attendance RLS → audit log for changed status. | Local TA UI correction and student readback verified. The original recorder remains intact and a protected receipt identifies the correcting actor. Exact dated slot attendance, subgroup membership and student history are also verified locally below. |
| T2 | Courses → Course Grades. Load workspace, manage components, delegate entry, save and transition grades. | S2 provider → [S2GradingRepository](../../../lib/features/academic/data/repositories/s2_grading_repository.dart) → scoped S2 workspace, component and grade-entry RPCs. | [S2 foundation](../../../supabase/tests/s2_1_grading_foundation.test.sql) and [S2 grade entry](../../../supabase/tests/s2_2_grade_entry.test.sql). Local professor draft component and mark saves verified through the rendered screen. The existing mark history identifies the author. An ungranted TA was denied. Review, publication, student result and wider layout coverage stay open. |
| T3 | Courses, TA and group management, schedules. | Workspace providers → [ProfessorRepository](../../../lib/features/academic/data/repositories/professor_repository.dart) and schedule repositories → course, term and resource policies. | Verify mutation by concrete teaching and office assignment. |
| R1 | Advisor Approval. Filter status, expand request, enter optional notes, approve or reject. | [AdvisorRequestsNotifier](../../../lib/features/enrollment/presentation/providers/advisor_provider.dart) → [AdvisorRepository](../../../lib/features/enrollment/data/repositories/advisor_repository.dart) → PostgREST and registration request RLS. The queue accepts the existing students.advise or registration.review capability. Current assignment and scoped backend policy govern each decision. | Isolated Auth/API and rendered approval verified. Student write denied, stale advisor read/write denied, concurrent decisions produce one audit event. The action decides the request. Course registration is a separate workflow. |
| D1 | Advisor Assignment. Search, filter unassigned, assign or remove advisor. | College providers → advisor directory and assignment RPCs. students.assign_advisor and server-side college scope. | [Lifecycle tests](../../../test/features/enrollment/advisor_assignment_lifecycle_test.dart) and rendered filter/Back evidence. Rendered assignment and removal at 768px verified through the existing RPC. Advisor denied. Student private readback and dean assignment audit receipts verified. |
| A1 | My Access. View live permission projection, apply for reviewer designation, list/withdraw own application. | UI auth scope → [ReviewerRequestRepository](../../../lib/features/settings/data/repositories/reviewer_request_repository.dart) → caller-bound H13 RPCs. | [Local API evidence](H13_REVIEWER_REQUEST_API_EVIDENCE.md) and [My Access evidence](H13_MY_ACCESS_EVIDENCE.md). Grant proposal, delegation, simulation and institutional activation are separately tracked. |

The [screen/action discovery](UI_SCREEN_ACTION_COVERAGE.csv) remains the line-level candidate list. This source-traced baseline covers all 21 runtime identifiers and the major academic journeys. Individual controls, locales, denied scenarios and proposed roles remain unverified until backed by specific evidence.


## 2026-11-23 connected academic workflows

- T2 now includes a live lead submission, rejection of an empty roster or incomplete grades, and a locked Submitted readback. Scoped TA grant, entry and revocation passed. Official approval and publication require DEC-004.
- S2 now requests only published rows for Student Results. Verified an independent student reload and the returned existing published grades. Teaching drafts and submissions remain separate.
- R1 now includes actual advisor rejection, the filtered decision history, the stored review time and the student's private readback. Exact-session attendance is tracked below.

[Browser and backend evidence](../ui_ux/2026-11-11/REPORT.md#grade-submission-student-results-and-advisor-history-2026-11-23)

### Exact session attendance (2026-11-23)

`AUTH-H13-LEGACY-SESSION-ROSTER-001` is verified on a dedicated local stack. The legacy record key is student, course and date. Exact attendance adds the schedule slot and its Cairo occurrence date. A historical occurrence preserves its course, term, group, subgroup and time window. Marks cannot start before the server resolves the session start. A schedule change cannot silently relabel previously recorded marks. The original recorder is retained as `recorded_by` and the audit receipt identifies the correcting actor.

Teaching access requires the existing `attendance.manage` capability, a live Auth session and the current assignment to the specific slot. The roster requires one approved enrollment and compatible canonical S1 registrations. Neighboring subgroups, untyped legacy slots, unrelated staff and learner access to staff RPCs are denied. The original course-day workflow and records remain available.

- Clean replay with `supabase db reset --local --workdir <isolated-project>` applied 85 migrations. `supabase db lint --local --schema academic_authz,private,public --fail-on error` passed. `supabase test db --local --workdir <isolated-project>` passed 39 suites and 1,499 assertions.
- Six Auth/PostgREST checks established the private schema boundary for anonymous, authenticated and service accounts. Sixteen further checks used real GoTrue JWTs and PostgREST calls for assigned staff, unrelated staff, students and public API roles. Two requests competing to make the first mark produced HTTP 200 and 409 with one audit receipt. A write waiting on a concurrent withdrawal returned HTTP 403 and created no occurrence.
- Chromium completed a TA mark correction and readback at 768×950. Assigned rosters rendered at 390×950, 768×950 and 1440×950. Flutter widgets also exercised an Arabic 320px viewport at 200% text scale. A separate authenticated college transfer check denied discovery, roster read and write after the instructor changed colleges.
- The caller-only history RPC uses the existing `attendance.read` capability. Five local Auth/API checks covered own same-day history, pagination, unrelated learner isolation, unauthenticated denial and rejected oversized pages. The student Attendance routes rendered real data at 390×950 English/light, 768×950 Arabic/dark and 1440×950 English/dark.
- All verification writes occurred on the disposable synthetic backend. The H13 authority catalog validator confirmed that all proposed privileges remain inactive. The schedule cancellation or rescheduling UI was outside this workflow. A changed timetable is rejected on exact historical mark reads and writes so those marks cannot be silently assigned to a different occurrence.

Sources and executable regressions are in the [roster migration](../../../supabase/migrations/20261122224003_h13_session_attendance_roster.sql), [marks migration](../../../supabase/migrations/20261122224444_h13_session_attendance_marks.sql), [student history migration](../../../supabase/migrations/20261122230404_h13_own_session_attendance.sql) and [S1 SQL suite](../../../supabase/tests/s1_registration.test.sql).


### Private course assignment drafts (2026-11-23)

`AUTH-H13-COURSE-ASSIGNMENT-DRAFT-001` is verified on an isolated local Supabase instance. The private record accepts save, read, revise and discard for the live course lead in the exact term and scope. Canonical section and subsection links are captured at creation. Cohort changes, replacement of the lead and a change of the author's college suspend access to the old draft. A successor cannot read the former lead's unsubmitted work.

Updates use the expected revision and an idempotent operation ID. Concurrent edits serialize on the draft row. Immutable receipts record action and request digest. The draft stores the current text and optional due time only. Discard clears those fields and the record cannot be reopened. No draft rows, permissions, academic assignments, or institutional records are seeded by the migration.

- A fresh `supabase db reset --local --workdir <isolated-project>` applied 86 migrations. `supabase db lint --local --schema academic_authz,private,public --fail-on error` found no schema errors. `supabase test db --local --workdir <isolated-project>` passed 40 suites and 1,527 assertions, including 28 focused draft assertions.
- GoTrue issued a real local access token for the synthetic professor. Twelve PostgREST attempts covered the read and write functions across anonymous, authenticated and service callers. The functions were absent from the public API and the private schema was unavailable. Observed PostgreSQL locks verified one committed revision under simultaneous saves and denial of queued edits after lead reassignment or session expiry.
- The local security advisor reported no draft-object findings. It still reports the existing `profile_directory` security-definer view and the `moddatetime` extension in `public`. Supabase guidance informed the non-exposed schema and revoked grants. PostgreSQL guidance informed the row locks and short transaction. The code-security checks covered typed input, replay validation and role isolation. [Supabase API security](https://supabase.com/docs/guides/api/securing-your-api) · [PostgreSQL row locking](https://www.postgresql.org/docs/17/explicit-locking.html#LOCKING-ROWS)
- The assignment action keys remain disabled pending approved policies and institutional authority. The course workspace still shows the existing unavailable state. Publication, submissions, grading and student delivery are outside the verified draft slice. No hosted deployment or new Flutter behavior was tested in this database-only batch.

[Private draft migration](../../../supabase/migrations/20261122231911_h13_private_course_assignment_drafts.sql) · [Focused SQL tests](../../../supabase/tests/h13_private_course_assignment_drafts.test.sql)


### Private H13 evaluator preflight (2026-11-23)

The first evaluator step obtains its actor from the live Auth session. It resolves college or department from authoritative records, and course, section or subsection from the exact active term and canonical S1 links. This slice is same-college only. Missing, unsupported, mismatched and foreign scope share one denial code. Where scope resolves, the permission catalog distinguishes unknown actions from inactive known actions without using legacy role grants or editable identity metadata.

The read-only preflight denies all 443 candidate actions. Approved positive decisions, membership-specific authorization, grant ancestry and enforcement integrations remain open. All 21 institutional authority decisions remain unverified.

- A fresh isolated `supabase start --workdir <synthetic-project>` replayed 88 migrations. `supabase db lint --local --schema academic_authz,private,public --fail-on error` passed. `supabase test db --local --workdir <synthetic-project>` passed all 41 suites and 1,555 assertions, including 20 new preflight assertions.
- Six PostgREST requests with real local Auth verified the private API boundary for anonymous, authenticated and service callers. Thirteen catalog unit tests and the full source catalog validator passed. The security advisor reported the pre-existing `profile_directory` and `moddatetime` findings and none for the new contracts.
- Supabase least-privilege rules informed schema isolation. PostgreSQL rules informed reuse of existing constrained resource lookups. Code-security checks verified that a valid legacy course lead, an edited title claim, a foreign session and a banned account cannot activate H13 access.

[Preflight migration](../../../supabase/migrations/20261122233312_h13_candidate_access_preflight.sql) · [SQL verification](../../../supabase/tests/h13_candidate_access_preflight.test.sql)
