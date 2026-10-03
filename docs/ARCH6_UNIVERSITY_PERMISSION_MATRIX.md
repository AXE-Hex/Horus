# ARCH-6 University Permission Matrix

Route admission remains the UI-A0C `routeCapabilities` contract. Root rows are
filtered with `canAccessRouteForState`; no grants or role rules changed. A
route being visible does not grant backend access. Query ownership/scope and
RPC authorization remain authoritative.

| Screen | Route | Existing route permission | Data / mutation authority | ARCH-6 placement |
|---|---|---|---|---|
| ACAD-001 Academic Progress | `/progress` | `grades.read`, `students.progress.read` (any-of route contract) | Authenticated student ID; grades SELECT RLS owner/staff/advisor scope | Academic records |
| ACAD-002 Action Plan | `/action-plan` | `grades.read` | Action-plan RLS owner/advisor scope | Academic records; S2 boundary |
| ACAD-005 Daily Schedule | `/schedule` | `schedule.read`, `schedules.manage` | Registration ownership and `can_access_course` schedule scope | Academic |
| ACAD-006 Exam Schedule | `/exam-schedule` | `schedule.read`, `schedules.manage` | Exam row scope through course access | Academic; S3 boundary |
| ACAD-007 Grades | `/grades` | `grades.read` | Published owner grades or authorized teaching/reviewer scope | Academic records; S2 boundary |
| ACAD-013 Schedule Builder | `/schedule-builder` | `schedules.manage` | Existing RPCs enforce `s1_can_manage_academic_scope`, role/permission, and conflict/scope checks | Operations; entry active, management UX ARCH-7 |
| ACAD-014 Specialization Projects | `/specialization-projects` | `courses.enroll`, `courses.manage` (any-of) | Department-filtered SELECT; department scope policy | Academic |
| ACAD-015 Subject Results | `/subject-result` | `grades.read` | Published-grade query and current student scope | Academic records; S2 boundary |
| ACAD-016 Transcript | `/transcript` | `grades.read` | Published-grade query/current student scope; legacy transform retained | Academic records; S2 boundary |
| COLL-021 College Portal | `/college-portal` | `profiles.read` | Payload-backed college content; related reads preserve repository scope | Directory |
| ENRO-022 Advisor Approval | `/advisor-approval` | `registration.review`, `students.advise` (any-of) | Existing approval mutation permission and request scope | Operations; ARCH-7 UX |
| ENRO-023 Advisor Assignment | `/dean-assignment` | `students.assign_advisor` | Existing RPC verifies assignment permission, active roles, and college scope | Operations; ARCH-7 UX |
| ENRO-024 Invoices | `/invoices` | `finance.read` | Invoice RLS owner or authorized reviewer scope | Finance |
| ENRO-025 Payment | `/payment` | `finance.read` | Read-only invoice summary; no payment mutation path exists | Finance; presentation only |
| ENRO-026 Registration | `/registration` | `courses.enroll`, `registration.manage` (any-of) | Confirmation RPC separately requires `courses.enroll`, active profile, eligibility, window, capacity, prerequisites, scope, and timetable rules | Academic; S1 unchanged |
| ONBO-033 Academic Staff | `/academic-staff` | `profiles.read` | Existing college-scoped directory/provider reads; payload required | Directory |
| ONBO-034 College Departments | `/college-departments` | `profiles.read` | Existing college-filtered departments query; payload required | Directory |
| ONBO-035 College Details | `/college-details` | `profiles.read` | Existing college/staff repositories; payload required | Directory |
| ONBO-036 Colleges | `/colleges-selection` | `profiles.read` | Product static college catalog | Directory |
| ONBO-037 Department Detail | `/department-detail` | `profiles.read` | Existing profile-directory / rating provider calls; payload required | Directory |
| ONBO-039 Staff Rating Detail | `/staff-rating-detail` | `ratings.submit`, `grades.read` (any-of) | Payload display; no detail-screen backend mutation | Directory; product decision |
| ONBO-041 Submit Rating | `/submit-rating` | `ratings.submit`, `grades.read` (any-of) | Local stars/text only; disabled submit, no write contract | Directory; backend decision |

### Security evidence

The source-backed detail is in `docs/UI_A0_SCREEN_DATA_MATRIX.md`, including
the migration references for grades/action plans, schedule/exam reads,
registration RPC security, Schedule Builder `SECURITY DEFINER` scope checks,
invoice RLS, advisor scope checks, and directory query scope. ARCH-6 does not
change these policies or functions. Security status is `BACKEND_VERIFIED` for
the existing traced paths whose data-matrix record is verified and remains
`PARTIAL` where the A0C record says so; no new backend authorization claim is
created by service visibility.
