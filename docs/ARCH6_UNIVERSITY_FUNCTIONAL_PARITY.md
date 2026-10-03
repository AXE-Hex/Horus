# ARCH-6 University Functional Parity

UI-A1 maps **22 current University screens** and **83 meaningful actions** to
University. ARCH-6 makes the root destinations discoverable in the canonical
University shell while retaining current detail-screen implementations and
compatibility routes. The exact screen/action reconciliation is in
`docs/evidence/arch6/university_migration.json`.

## Action reconciliation

| A0C action classification | Count | ARCH-6 outcome |
|---|---:|---|
| `NAVIGATION_COMPLETE` | 29 | Existing navigation/control behavior retained under the University hierarchy |
| `BACKEND_PATH_COMPLETE` | 26 | Existing repository/RPC paths retained; no server behavior changed |
| `LOCAL_ACTION_COMPLETE` | 22 | Existing selection/filter/form-local behavior retained |
| `NO_OP` | 3 | Retained as explicit debt: exam calendar, exam map, specialization-project detail |
| `UI_PRESENT_BACKEND_MISSING` | 3 | Retained as explicit debt: invoice PDF/export and payment affordances |
| **Total** | **83** | All current meaningful action IDs appear in machine evidence |

`ENRO-025` remains a display-only payment presentation. `ONBO-041` remains a
local rating form with a disabled submit control and no repository/backend
write. Neither is reported as a working mutation. The staff-rating capability
requires a product/backend decision before it can be represented as a
submittable workflow.

The six no-op/backend-missing actions remain individually identified as
`ACAD-006-A002`, `ACAD-006-A003`, `ACAD-014-A003`, `ENRO-024-A002`,
`ENRO-024-A008`, and `ENRO-024-A010`. They were not silently removed or
reclassified as implemented.

## Existing backend paths preserved

- Student academic record reads continue through `AcademicRepository` and
  `studentGradesProvider` / `academicSummaryProvider`, filtered to the
  authenticated student or current reviewer scope.
- Registration continues through `RegistrationRepository`; confirmation is
  the existing `confirm_student_registration` RPC with its current server
  validation, atomic write, and registration capacity stream.
- Daily timetable reads continue through the existing current-semester,
  registration, and schedule queries.
- Exam schedule reads continue through `AcademicRepository` and the existing
  `exam_schedules`/course relationship; no exam workflow was added.
- Invoices continue through `EnrollmentRepository.getStudentInvoices`; the
  invoice owner/reviewer RLS boundary is unchanged.
- Advisor request/assignment actions continue through `AdvisorRepository` and
  their existing permission/scope-checked operations.
- Schedule Builder continues through the existing registration repository
  manager RPCs; the server scope helper and conflict checks are unchanged.
- College/staff directory reads continue through
  `InstitutionalRepository`, `legacyCollegeProvider`,
  `legacyCollegeStaffProvider`, and existing profile-directory providers.
- College catalog records remain product static content, separate from live
  college/staff repository data.

No data source was duplicated in the new University root; it only routes to
the existing feature surfaces.

## Dashboard parity

All **17 UI-A1 dashboard capabilities assigned to University** are present in
`docs/evidence/arch6/dashboard_university_parity.json`: **12** have a canonical
University entry that reaches the existing service, and **5** remain
`READY_FOR_ARCH7` (advisor review, advisor assignment, and the professor urgent
news function across their dashboard entry points). The urgent-news function
is still no-op/product-scope debt. No dashboard screen is removed.

## Explicit migration debt

- Existing detail screens have not all been visually rebuilt with DS1.
- Academic progress/transcript/grade-scale assumptions remain bounded by S2.
- Exam schedule has source-documented fallback values and no-op calendar/map
  controls; future exam operations remain S3.
- Invoice export/payment and staff rating submission remain incomplete.
- Several college directory routes depend on `state.extra` and retain their
  current recovery behavior.
- Advisor operations and leadership workflow UX are ARCH-7.

These limits are recorded rather than presented as completed behavior.
