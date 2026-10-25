# ARCH-6 University Architecture

> Current navigation presentation: the user-approved `hest.md` integration now exposes Home, My workspace, Courses, Colleges and Messages, with account access in the top bar. See [main application integration](design/main-application-integration.md). Historical phase counts below are preserved as phase evidence; route permissions and business contracts are unchanged.

The University destination is organized by service ownership, not by user
role. All identities enter the same University root; available rows follow the
existing route capabilities, and actual data access remains governed by the
existing backend authorization.

```text
University
├── Academic
│   ├── Course registration
│   ├── Semester timetable
│   ├── Exam schedule (read surface; scheduling is future S3)
│   └── Specialization projects (detail action remains no-op debt)
├── Academic records
│   ├── Transcript (current legacy presentation; final semantics are S2)
│   ├── Grades / results (current published-record view)
│   ├── Academic progress (current source-backed summary plus unknown counts)
│   ├── Degree action plan (current legacy data surface; final engine is S2)
│   └── Subject analysis (current legacy grading presentation; S2 boundary)
├── Finance
│   ├── Invoices (backend-backed reads; export/payment debt remains visible)
│   └── Payment presentation (no payment-provider submission)
├── Directory
│   └── Colleges and departments
│       ├── College overview
│       ├── Departments
│       ├── Academic staff
│       └── Staff profile/rating compatibility views
└── Operations (existing route capabilities only)
    ├── Scheduling (S1 Schedule Builder; scoped backend operations)
    └── Advising / registration review (current workflows; final UX ARCH-7)
```

### Placement decisions

| Capability | Owner | ARCH-6 surface | State |
|---|---|---|---|
| Registration | University / Academic | `/registration` | Existing S1 workflow linked; behavior preserved |
| Student term timetable | University / Academic | `/schedule` | Existing screen linked |
| Course meeting schedule | Courses | Course Workspace schedule | Not moved |
| Transcript and student results | University / Academic records | Existing transcript/results routes | Existing presentation; final S2 semantics deferred |
| Global exam calendar | University / Academic | `/exam-schedule` | Read-only current screen; final workflow S3 |
| Course-specific exams | Courses | Course Workspace context | No new functionality |
| Schedule Builder | University / Operations | `/schedule-builder` | Existing scope and RPC implementation preserved |
| Advisor assignment/review | University / Operations | Existing guarded routes | Compatibility access; final management UX ARCH-7 |
| Invoices/payment presentation | University / Finance | `/invoices`, `/payment` | Real invoice reads; payment/export debt retained |
| College / department / staff information | University / Directory | Existing payload-aware route chain | Static and backend sources remain distinct |
| Support, tutorials, about | Profile / More | Existing More routes | Not duplicated in University |
| Attendance recording | Courses / future S3 | No new University surface | S3 boundary retained |

### Service visibility and authorization

`UniversityHomeScreen` calls `canAccessRouteForState(route, auth)` for each
entry. An empty service group is omitted. This is only a navigation/UX filter;
it does not grant access. `redirectForAuthState` and each route retain their
existing permission declarations. Query/RPC RLS, ownership predicates, and
scope helpers remain authoritative.

Operations are not a separate destination or role mode. Their rows appear only
for users with the capabilities required by the existing destination route.
The Schedule Builder server functions continue to use
`s1_can_manage_academic_scope`; advisor review/assignment retain their current
permission and college-scope RPC/policy checks.

### Responsive contract

The root uses the active Horus compact bottom navigation, medium rail, and
expanded sidebar. The service content remains a single readable, constrained
list hierarchy; no wide KPI grid or additional persistent University
navigation bar is introduced. Rows use the shared minimum touch target and
RTL-aware directional chevrons. Detail screens keep their existing
compatibility layouts and are recorded as migration debt where they have not
yet been converted to DS1.
