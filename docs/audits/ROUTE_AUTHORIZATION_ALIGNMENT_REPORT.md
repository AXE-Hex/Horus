# P1 Route Authorization Alignment — 2026-10-09

## Scope and decision

The original Level 3 client authorization change in the current five-domain app did not change schema, grants, RLS, RPC, production data, S1/S2/S3 behavior, or permission vocabulary. A later, separately approved Level 4 migration changed only `department_projects` policies and grants; its evidence is linked below. The existing 21 roles and 30 permission codes remain intact. `AuthState.ready` requires a matching active, unbanned profile with a loaded role; the router still redirects signed-out, loading, inactive, banned, and missing-profile identities before protected routes.

## Root causes and behavior

| Route | Evidence and before | After |
|---|---|---|
| `/digital-id` | `route_guard.dart` used `courses.enroll`; the screen displayed the authenticated profile's `student_id` and showed an unavailable state only when it was null. Course enrollment did not establish a student identity, and the More entries could advertise an incomplete card. | Admission and both More entries use the same ready-state rule: `profiles.read`, a canonical student-category role, and a nonblank `auth.profile.studentId`. The screen uses that rule before building its card and keeps the localized unavailable state for a missing ID. Course enrollment alone grants no access. Navigation extras remain unused by the identity rendering path. |
| `/support` | `support.submit` gated a static contact/help screen with no ticket write or backend dependency. This denied signed-in identities without a ticket grant. | The informational route is available to a ready, signed-in identity, including registered guest, parent, and recruiter roles. It remains protected from anonymous and non-ready states. `support.submit` remains in the permission catalog for a future, separately authorized ticket workflow; no submission action was added. Support alone does not change the initial destination of a zero-grant account. |
| `/specialization-projects` | `courses.enroll` or `courses.manage` gated a read-only department catalog. `AcademicRepository.getDepartmentProjects` queries `department_projects` with `department_id = <auth profile department>`; the original database policies also permitted management-scoped reads. Course permissions are unrelated. | Admission requires a ready identity with `profiles.read`, one of the seven approved academic roles, and a nonblank profile department. The screen checks that rule before starting the project provider. The repository retains its department filter, and the newer RLS migration enforces the final exact-department boundary. A permission-code-only caller cannot admit this route without identity context. |

The canonical product goal describes the current project surface as a read-only department catalog for students and academic staff. The approved project policy now excludes leadership-only and other non-academic roles. A multi-role leader qualifies only through a current permitted academic role and can read only their own profile department.

## Security evidence and limits

- Profile identity is loaded from the signed-in user's canonical profile and role/permission assignments by `authControllerProvider`; `AuthState.phase` rejects stale user/profile IDs, missing profile, expired/no roles, inactive, and banned states.
- Digital ID has no signed credential or verification backend. Its visual card is not proof of identity. The screen still contains legacy visual treatment; this task did not add QR, share, or verification behavior.
- Support is hard-coded informational content. The `support@hue.edu.eg` contact remains unverified against authoritative university configuration. A real ticket workflow needs its own backend and authorization design.
- This report's original Supabase limitation has been superseded. The approved policy was implemented in `supabase/migrations/20261008215629_restrict_department_project_reads.sql` and exercised against an isolated local Supabase database. The effective SELECT policy now requires a current canonical academic role, `profiles.read`, and exact profile/project department equality; direct client project writes are suspended. The repository filter remains a client-side optimization, not the security boundary. See [Department Projects RLS Security Report](DEPARTMENT_PROJECTS_RLS_SECURITY_REPORT.md) for final policies and evidence.
- Alumni is classified as a student-category role in `role_extensions.dart`, so the current Digital ID guard permits an active Alumni identity with `profiles.read` and a nonblank `studentId`. The goals describe Digital ID as a student identity function but do not explicitly resolve whether Alumni retain it. No Alumni behavior was changed pending an explicit product decision.
- No S1 registration or S2 grade-entry contracts were changed.

## Changed files

- `lib/core/router/route_guard.dart` — identity-aware admission for the three routes.
- `lib/features/students/presentation/screens/digital_id_screen.dart` — same eligibility as route and entries.
- `lib/features/academic/presentation/screens/specialization_projects_screen.dart` — denial before project provider fetch.
- `test/core/router/route_guard_test.dart` — direct-link, role, account-switch, revocation, missing-identity, and denied-state cases.
- `test/features/auth/startup_identity_test.dart` — student ID and project denial widget cases.
- `test/features/settings/profile_more_workspace_shell_test.dart` — More entry visibility.
- `test/features/academic/department_projects_repository_test.dart` — outgoing query department filter.
- `docs/audits/ROUTE_AUTHORIZATION_ALIGNMENT_REPORT.md` — this report.

## Validation

| Check | Result |
|---|---|
| Dart format verification | Passed; changed Dart files formatted. |
| `flutter analyze` | Passed, no issues. |
| `dart run custom_lint` | Passed, no issues. |
| Focused route/auth/Profile More/widget/repository tests | Passed, 38 tests across the four affected test files on finalization. |
| Full `flutter test` | Passed; 329 tests in finalization, after the later project cache regressions were added. Includes existing navigation, courses, messaging, registration, and design-system regressions. |
| `flutter build web --release` | Passed. |
| `flutter build apk --debug` | Passed. |
| `flutter build linux --debug` | Passed. |
| Disposable local Supabase role/route/RLS matrix | Superseded by the later isolated verification: 54/54 new project pgTAP assertions, 555/555 full database tests, schema lint and role/route verifier passed. See the [RLS security report](DEPARTMENT_PROJECTS_RLS_SECURITY_REPORT.md). Production was not used. |
| `git diff --check` and changed-file review | Passed. The eight files above describe the client phase; the later RLS phase added its migration, pgTAP test and security report, for 11 staged task files total. |

Widget and mocked HTTP tests verify client behavior and query construction; the separate local pgTAP run verifies database RLS. Neither constitutes device end-to-end or production evidence. The original report was written before the RLS migration and before Git finalization.

## Decisions requiring university approval

The department-project decision was approved and implemented in the later [RLS security report](DEPARTMENT_PROJECTS_RLS_SECURITY_REPORT.md). Confirm whether Alumni accounts with a retained `studentId` should continue to receive Digital ID; the current behavior remains in place. Also confirm the authoritative Support contact source before enabling contact actions or ticket submission.
