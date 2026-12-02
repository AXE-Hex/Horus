# W04 attendance selector action ownership — 2026-11-10

## Actual defect

An open attendance dropdown retained its original query and student after a college-context change. The previous completion guard only captured scope after the stale option had been selected. Real widget actions plus actual StaffAttendanceRepository/SDK execution reproduced one POST when zero were allowed by the client action owner. Unchanged context passed; changed college and same-frame round trip failed (**1 passed, 2 failed**). No deployed authorization bypass is claimed.

## Repair

The existing dropdown is keyed to the canonical UI scope revision, course/date query and student. It disposes an obsolete popup rather than allowing its callback to run in a new context. The callback also checks mounted/readiness, captured scope and current course/date before invoking the existing save operation. Existing pending-save completion guards, errors, roster invalidation, status choices, layout, query bodies and backend authorization are preserved. No new provider, domain rule or service.

## Verification and review

`flutter test --no-pub --reporter expanded test/features/academic/course_workspace_screen_test.dart test/features/academic/course_workspace_identity_test.dart test/features/academic/attendance_reference_screen_test.dart test/features/academic/course_file_repository_test.dart`: **52 passed**, exit 0. All three selector variants include actual UI gestures. Changed-context cases assert the old menu is absent and a newly opened current menu still submits successfully. Six existing completion variants still cover current success/denial, changed college and same-frame scope round trip. Formatting: 558 files unchanged; analysis/custom lint: zero issues. Durable evidence: `v4-staged/attendance-menu-2026-11-10/`.

Compared the exact production delta against the private pre-edit tar: only retained scope value, dropdown identity and callback guard changed. Original save method and underlying repository remained byte-preserved. Test-guard: actual models, widget tree and repository; HTTP is the external boundary. Roster fixtures do not establish backend isolation. Clean-code-guard: clean. No new strings/colors, backend changes, dependencies, release changes, commits, pushes or deployments.

## Independent architecture observations

SRP: presentation owns menu lifetime; backend owns permission decisions; mutation-state separation remains scheduled. OCP: existing status variants and controls are unchanged; global extension checks remain open. LSP: existing successful and denied save contracts remain covered; whole adapter substitution is not claimed. ISP: no new caller obligations or interfaces. DIP: existing injected repository is retained; this does not certify all compile-time dependency direction. All five SOLID children and global T01–T11/A01–A24 remain open.

The 1026-test full-suite and Web/Android builds immediately preceding this correction remain explicitly historical for the affected presentation source. Device/runtime and hosted Auth/RLS tests were not executed for this local callback repair. Broader Riverpod mutation orchestration remains separate work.

Skills applied: diagnosing-bugs for paired red/green action scenarios; test-guard for actual external-effect assertions and real state; clean-code-guard for the bounded delta and preserved contracts. No delegation.

## Source fingerprints

- `lib/features/academic/presentation/screens/course_workspace_staff_attendance.dart`: `257de33883efc35a142866d5a556f4c688f79e1c5d3a8c27d1dc34a0f2654eb7`
- `test/features/academic/course_workspace_screen_test.dart`: `7bc5dca9055f4e7fd365f4ccd15f539b0ef3033c1ce5bb928f88f9b2d3b24584`
