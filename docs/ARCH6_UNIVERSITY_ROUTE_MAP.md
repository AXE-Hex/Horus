# ARCH-6 University Route Map

The source of truth for primary-domain selection remains
`lib/core/navigation/route_domain_map.dart`. The 59 paths in UI-A0C
`docs/evidence/ui_a0/routes.json` still all appear in
`docs/evidence/arch1/route_domain_map.json`; ARCH-6 changes no route path,
guard, required payload, or route-domain ownership. The University root
implementation class changed from the shared `DomainLandingScreen` to
`UniversityHomeScreen`.

## University services

| Current path | UI-A0C screen | University location | Entry behavior | Compatibility / payload |
|---|---|---|---|---|
| `/university` | ARCH-6 `UniversityHomeScreen` | Root | Stateful University branch; service rows filter through current route capabilities | No payload |
| `/registration` | ENRO-026 `RegistrationScreen` | Academic / Registration | Root row | Path and current registration state preserved |
| `/schedule` | ACAD-005 `DailyScheduleScreen` | Academic / Timetable | Root row | Existing screen/provider; course detail behavior unchanged |
| `/exam-schedule` | ACAD-006 `ExamScheduleScreen` | Academic / Exam schedule | Root row | Existing route; current read model retained |
| `/specialization-projects` | ACAD-014 `SpecializationProjectsScreen` | Academic / Specialization projects | Root row when current enroll/manage-courses capability allows | Existing empty detail callback remains documented debt |
| `/transcript` | ACAD-016 `TranscriptScreen` | Academic records / Transcript | Root row | Existing route and record model retained; S2 semantics deferred |
| `/grades` | ACAD-007 `GradesScreen` | Academic records / Results | Root row | Existing route; published-grade behavior retained |
| `/progress` | ACAD-001 `AcademicProgressScreen` | Academic records / Progress | Root row | Existing route; unknown requirement counts remain unknown |
| `/action-plan` | ACAD-002 `ActionPlanScreen` | Academic records / Degree action plan | Root row | Existing current action-plan data only; S2 engine deferred |
| `/subject-result` | ACAD-015 `SubjectResultsScreen` | Academic records / Subject analysis | Root row | Existing layout and payload contract retained; grade-scale debt documented |
| `/invoices` | ENRO-024 `InvoicesScreen` | Finance / Invoices | Root row | Existing invoice reads; export/payment controls remain incomplete |
| `/payment` | ENRO-025 `PaymentScreen` | Finance / Payment presentation | Root row filtered by `finance.read` | Existing presentation only; no gateway or submission |
| `/colleges-selection` | ONBO-036 `CollegesScreen` | Directory / Colleges | Root row | Existing static college catalog and object payload to college portal |
| `/college-portal` | COLL-021 `CollegePortalScreen` | Directory / College detail | From college selection | Requires `StaticCollegeData` in `state.extra`; direct cold link recovers |
| `/college-details` | ONBO-035 `CollegeDetailsScreen` | Directory / College overview | Existing contextual producer | Requires existing college map payload |
| `/college-departments` | ONBO-034 `CollegeDepartmentsScreen` | Directory / Departments | Existing contextual producer | Requires `CollegeModel` and color in `state.extra` |
| `/academic-staff` | ONBO-033 `AcademicStaffScreen` | Directory / Staff | Existing contextual producer | Requires college data map in `state.extra` |
| `/department-detail` | ONBO-037 `DepartmentDetailScreen` | Directory / Department detail | Existing department row | Requires department model and color in `state.extra` |
| `/staff-rating-detail` | ONBO-039 `StaffRatingDetailScreen` | Directory / Staff profile | Existing staff row | Requires staff map in `state.extra`; product/backend decision remains |
| `/submit-rating` | ONBO-041 `SubmitRatingScreen` | Directory / Submit rating | Existing staff-rating detail | Requires staff map; button is disabled and no write path exists |
| `/schedule-builder` | ACAD-013 `ScheduleBuilderScreen` | Operations / Scheduling | Root row only for current `schedules.manage` route capability | Existing RPC scope checks and server behavior unchanged |
| `/advisor-approval` | ENRO-022 `AdvisorApprovalScreen` | Operations / Registration review | Root row only for current approval/advising route capability | Current compatibility workflow; ARCH-7 UX |
| `/dean-assignment` | ENRO-023 `DeanAdvisorAssignmentScreen` | Operations / Advisor assignment | Root row only for `students.assign_advisor` | Current college-scoped compatibility workflow; ARCH-7 UX |

The route matrix includes 24 University-selected paths when legacy dashboard
and control routes are counted. Those three legacy destination paths remain
mapped for compatibility and are not linked as University services. All 59
UI-A0C current route declarations remain reconciled in the machine evidence.

## Back navigation and deep links

Root navigation uses `context.push`, so an in-app service opens above the
University root. Existing `context.backToHorus()` and route-specific back
behavior are untouched. The application shell continues deriving the primary
selection from the route-domain map; University service paths select
University.

Payload-dependent college/staff paths keep their `state.extra` producers and
existing recovery screens. Stable-ID deep-link conversion is deferred; ARCH-6
does not claim a cold deep link can reconstruct a required object payload.

## Permission behavior

The root uses `canAccessRouteForState` with each existing destination path. It
adds no permission and makes no role-name-only authorization decision. The
route guards, repository query scope, RLS, and RPC checks are unchanged. See
`ARCH6_UNIVERSITY_PERMISSION_MATRIX.md` and the existing A0C data matrix for
the route and backend authorization evidence.
