# W04 attendance completion ownership — 2026-11-04

A delayed, denied attendance save displayed an old-context error in the current college context. The real screen, real StaffAttendanceRepository and controlled HTTP boundary reproduced this: one valid-scope control passed; changed-scope denial failed. Existing backend assignment checks were not bypassed or changed.

The attendance widget now captures the existing canonical UI-scope revision before mutation, requires ready Auth before dispatch, and checks current readiness/revision/mounted state before invalidation or feedback. The widget watches the revision so same-frame context round trips remain detectable. Transient saving feedback still clears after completion. No new state framework, domain policy, service, query, role or migration was introduced.

## Verification

- `flutter test --no-pub --reporter expanded test/features/academic/course_workspace_screen_test.dart test/features/academic/attendance_reference_screen_test.dart test/features/academic/manage_tas_scope_test.dart test/features/academic/staff_management_reference_test.dart`: **38 passed**, exit 0; `/tmp/horus-v4-w04-academic-ownership-verified.log`.
- Six new attendance variants cover success/denial across unchanged college, changed college and same-frame round trip. Current success refreshes the roster once; current denial retains error feedback; obsolete completion performs neither refresh nor feedback. The existing widget assertions and roster/domain records remain intact. Read-model fixture substitution tests UI invalidation only; mutation uses the actual repository/Auth client with HTTP substitution. This is not deployed Auth/RLS enforcement evidence.
- Initial success fixture omitted its originating HTTP request, causing the locked SDK parser to throw a TypeError. Corrected the fixture to retain the actual request; retained all success/error/refresh assertions. Temporary exception-type/stack instrumentation was removed. The real red stale-denial reproduction remains preserved separately.
- Final analysis: zero issues; custom lint: zero issues; formatting: 554 files unchanged. Full regression/build execution is tracked separately and not yet promoted as passing here.

Private pre-edit backup: `v4-staged/staff-attendance-lifecycle-before-2026-11-04.tar.gz`. No dependency, version, publication or hosted-service changes. Codebase-design/clean-code-guard informed reuse of the existing scope seam and bounded completion guard; diagnosing-bugs guided red reproduction and SDK fixture diagnosis; test-guard guided real state/repository usage, HTTP substitution and paired valid/obsolete assertions.

## Scope-limited independent SOLID observations

- SRP: widget completion ownership remains presentation-only; server attendance authorization remains unchanged. Broader workflow ownership remains W06 work.
- OCP: no new variant dispatch or extensibility framework was introduced; this bounded guard does not establish whole-module extensibility.
- LSP: public widget/repository contracts and successful/denied behavior are retained; no new subclass or refusal of an inherited contract.
- ISP: no new interface or extra caller obligations were introduced.
- DIP: the existing injected repository/provider seam remains in use and is exercised through its external HTTP boundary. Whole-module dependency direction remains open.

These are independent bounded observations, not closure of any SOLID child, A01–A24 or T01–T11.

## Source fingerprints

- `lib/features/academic/presentation/screens/course_workspace_screen.dart`: `3c659a1267d847fc0779b5f07e4d5cd03ad7045a6b86c66d1c34525e7e932b38`

- `lib/features/academic/presentation/screens/course_workspace_staff_attendance.dart`: `6509b8336607cc5aeef75ba4413074821f8bf5d047934a47403627f506132708`

- `test/features/academic/course_workspace_screen_test.dart`: `e4f96ff01b2dab9f1e3d8fc0ceade61ea81a104d95376e5d9154cfc58a795ce1`
