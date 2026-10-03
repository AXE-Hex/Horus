# ARCH-6 University Implementation

## Outcome

The active `/university` primary-shell destination now uses the dedicated
`UniversityHomeScreen` in `lib/features/university/presentation/screens/`.
Its service hierarchy is based on `docs/UI_A1_UNIVERSITY_ARCHITECTURE.md` and
uses DS1 `HorusPageScaffold`, `HorusCard`, `HorusSectionHeader`, theme icons,
and the app’s spacing/layout tokens.

The root exposes only services and workflows already present in the UI-A1
inventory:

- Academic: registration, semester timetable, exam schedule, specialization
  projects.
- Academic records: transcript, grades/results, progress, degree action plan,
  subject results.
- Finance: invoices and the existing payment presentation.
- Directory: colleges and their current nested department/staff routes.
- Operations: schedule builder and the existing advisor approval/assignment
  workflows, each displayed only when its existing route capability passes.

There is no shortcut grid, dashboard summary, role-specific University shell,
or user-administration entry. Support remains owned by Profile / More. Library,
dormitory, campus/security services, and student-facing advising are not
invented because the current UI-A1 screen inventory contains no such service
surface.

The migrated hierarchy accounts for **22 UI-A1 University screens and 83
meaningful actions**. Twelve of the seventeen University-owned dashboard
capabilities now have canonical service entry points. Five advisor/news
management capabilities remain explicitly assigned to ARCH-7.

## Existing workflows and boundaries

ARCH-6 changes the University entry structure and route discoverability. It
keeps current feature screens, their providers/repositories, query contracts,
payloads, and route paths as compatibility surfaces. In particular:

- S1 `/registration` is linked directly to the existing atomic registration
  workflow. No eligibility, capacity, priority, window, prerequisite, group /
  section, timetable-conflict, confirmation, or Realtime code was changed.
- `/schedule` remains the university-wide timetable; course schedule context
  remains in Course Workspace.
- `/schedule-builder` is exposed under Operations using the current
  `schedules.manage` route capability and current backend scope checks.
- `/transcript`, `/grades`, `/progress`, `/action-plan`, and
  `/subject-result` retain their current data behavior. The S2 grade, GPA,
  transcript, and progress rules remain unimplemented.
- `/exam-schedule` remains a read surface. Exam publication, room assignment,
  and conflict workflows remain future S3.
- `/invoices` remains backend-read-backed. PDF and payment submission controls
  remain documented debt; `/payment` is only the existing presentation.
- Colleges and department routes retain their current payload requirements.
  The University root does not synthesize college or staff data.
- `/advisor-approval` and `/dean-assignment` remain current compatibility
  workflows; their final management UX is reserved for ARCH-7.

No Supabase call, table, RPC, RLS policy, permission grant, or backend behavior
was changed. No dashboard source or route was removed.

Six University screens carry source-audited placeholder runtime values or
incomplete presentation: progress requirement counts, exam room/seat fallbacks,
legacy subject-result scale/components, legacy transcript transformation,
invoice payment/export affordances, and disabled staff rating submission.
Their exact S2/S3/backend/product-decision boundaries are preserved in the
functional-parity and S2/S3 reports; none is represented as a newly working
backend service.

## Test scope

`test/core/navigation/primary_shell_test.dart` now exercises the real
University root in the primary shell: domain selection, permission-filtered
service visibility, role-granted operations, and navigation into Registration
without losing the University selection. Existing S1 and prior-domain tests
remain the regression suite.

See `ARCH6_UNIVERSITY_TEST_REPORT.md` for command results and explicit limits.
