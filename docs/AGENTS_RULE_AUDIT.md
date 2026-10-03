# Master AGENTS Contract Audit

## Result

The root `AGENTS.md` is aligned with the current five-domain Horus product and the current implementation contracts. The audit found several stale or underspecified statements; those are corrected in `AGENTS.md` and listed below. No application behavior, database, or production project was changed or accessed.

**UNRESOLVED_MATERIAL_CONTRADICTIONS: 0**

## Sources inspected

### Governance and architecture documents

- `AGENTS.md` — read in full.
- `docs/DESIGN_SYSTEM.md`, `docs/DS1_RESPONSIVE_CONTRACT.md`, `docs/DS1_MOTION_CONTRACT.md`.
- `docs/UI_A1_FINAL_INFORMATION_ARCHITECTURE.md`.
- `docs/ARCH1_APP_SHELL_IMPLEMENTATION.md`, `docs/ARCH1_NAVIGATION_CONTRACT.md`, `docs/ARCH1_ROUTE_DOMAIN_MAP.md`, `docs/ARCH1_LEGACY_COMPATIBILITY.md`.
- `docs/ARCH5_COURSE_WORKSPACE_CONTRACT.md`, `docs/ARCH5_S2_S3_BOUNDARY.md`.
- `docs/ARCH6_UNIVERSITY_ARCHITECTURE.md`, `docs/ARCH6_S2_S3_BOUNDARY.md`.
- `docs/ARCH7_POST_MIGRATION_DEBT.md`, `docs/POST_ARCH_FINAL_DEBT.md`, `docs/POST_ARCH_ACCESSIBILITY_AUDIT.md`, `docs/POST_ARCH_PERFORMANCE_AUDIT.md`.
- `docs/U_POLISH_CLOSURE_REPORT.md`, `docs/U_POLISH_REMAINING_DEBT.md`, `docs/U_POLISH_TEST_REPORT.md`, `docs/U_POLISH_RESPONSIVE_AUDIT.md`.
- `docs/S1_REGISTRATION_CONTRACT.md`, `docs/S1_PRIORITY_REGISTRATION_CONTRACT.md`, `docs/S1_SCHEDULE_BUILDER_CONTRACT.md`.

### Current implementation

- Primary destinations: `lib/core/navigation/horus_primary_destination.dart`.
- Router and shell: `lib/core/router/app_router.dart`, `lib/core/navigation/horus_router_shell.dart`, `lib/shared/layout/horus_app_shell.dart`, `lib/core/navigation/route_domain_map.dart`.
- Compatibility routes and guards: `lib/core/router/routes/home_routes.dart`, `lib/core/router/routes/academic_routes.dart`, `lib/core/router/route_guard.dart`.
- Auth/RBAC: `lib/core/auth/auth_provider.dart`, `lib/core/auth/roles.dart`, `lib/core/auth/rbac_records.dart`, `supabase/migrations/004_identity.sql`, and current authorization migration `supabase/migrations/20260928170000_rls_database_authorization.sql`.
- DS1 implementation: `lib/core/theme/app_colors.dart`, `app_spacing.dart`, `app_text_styles.dart`, `app_shadows.dart`, `app_animations.dart`, `app_theme.dart`, `horus_theme_extensions.dart`, `lib/core/utils/responsive_helper.dart`, `lib/shared/layout/`, and `lib/shared/widgets/`.
- Course and University source: `lib/features/academic/presentation/screens/course_workspace_screen.dart`, `lib/features/university/presentation/screens/university_home_screen.dart`, plus the enrollment and academic providers/repositories referenced by their reports.
- S1 source: `lib/features/enrollment/domain/registration_rules.dart`, `registration_eligibility.dart`, `lib/features/enrollment/presentation/screens/registration_screen.dart`, `lib/features/academic/presentation/screens/schedule_builder_screen.dart`, and `supabase/migrations/20261001221538_s1_student_registration_and_schedule_builder.sql`.
- Current test/build commands and counts: `pubspec.yaml`, `docs/U_POLISH_TEST_REPORT.md`, and `docs/U_POLISH_CLOSURE_REPORT.md`.
- Nested guidance inventory: only the root `AGENTS.md` exists.

## Existing rules preserved

- Database contracts, versioned migrations, RLS, canonical role/permission records, server-side privileged operations, and secret handling.
- Typed feature data boundaries and the current Riverpod/provider plus repository/service conventions.
- No fake production data, no false success, privacy protections, and scoped authorization.
- Localization, keyboard/semantic accessibility, responsive UI, performance, focused tests, and honest validation reporting.
- Preserve unrelated worktree changes, avoid destructive Git operations, stage only task files, and do not push without a direct request.

## Obsolete rules removed or reclassified

- Removed the proposed separate `Horus Campus` / `Horus Control` product architecture and client split.
- Removed the administrative-dashboard desktop priority rule and old student/professor dashboard file examples.
- Replaced `Horus Control` security language with privileged University Operations within the single Horus product.
- Reclassified the old list of “current database remediation priorities” as historical audit areas, not verified current defects or authorization to change schema.
- Reclassified future package layout as an optional, explicitly authorized source-organization idea that must retain one app and five domains.
- Removed obsolete `users.manage_roles`-style permission examples that are not in the current client permission enum. The contract now references current `RolePermission` identifiers.
- Clarified that privileged backend security examples do not authorize reintroducing account-administration UI.

## Factual corrections made

| Area | Current source fact | Contract resolution |
|---|---|---|
| Primary domains | `HorusPrimaryDestination` defines Feed, Messages, Courses, University, and More; the shell is wired through GoRouter's stateful indexed branches. | `AGENTS.md` declares exactly five domains and identifies the active shell/router files. |
| Signed-in landing | `resolveInitialDestination` uses Feed when the identity has the required capability; otherwise it chooses an available Courses, Messages, More, or University route, or an access-pending state. | Feed is documented as the default when permitted, with the actual permission-aware fallback. |
| Responsive shell | `ResponsiveHelper` uses `<600`, `600–1023`, `1024–1439`, and `>=1440` logical pixels. `HorusAppShell` uses bottom navigation, rail, sidebar, and a Large optional detail pane. | Exact current breakpoints and shell behavior are recorded. |
| Legacy routes | `/dashboard` and `/control` redirect to University; `/professor-dashboard` redirects to Courses; `/home` redirects to Feed. The global auth/route guard remains in effect. | The compatibility paths and destinations are specified without treating them as primary destinations. |
| AuthState | Current phases are `initializing`, `signedOut`, `loadingIdentity`, `ready`, `noRole`, `inactive`, `banned`, `missingProfile`, and `failed`. | All current phases and account-change/session behavior are named. |
| RBAC | `role_definitions`, `user_roles`, `permissions`, and `role_permissions` are present in migration 004. The app uses `RolePermission` codes for route/action UX; backend RLS/RPC checks remain authoritative. | The source of truth is described as current, not merely a future plan. Current permission enum names replace unsupported sample strings. |
| Data layer | Riverpod providers/controllers and feature repositories/services are the current convention, but source is not uniformly layered. The profile-editing screen retains two documented direct presentation RPC calls. | The layering is stated as a preferred current convention with the known exception recorded as debt, not as a claim of uniform implementation. |
| Course Workspace | ARCH-5 defines the canonical contextual destinations and per-destination working/debt/future states; workspace course ID is stable across section changes. | AGENTS points to the exact approved contract and forbids interpreting future states as implemented features. |
| University | ARCH-6 organizes one shared University service root into Academic, Academic Records, Finance, Directory, and permission-dependent Operations. | This hierarchy is recorded as the current structure; no role-specific home is inferred. |
| Validation commands | Repository reports use `dart format`, `dart analyze`, `dart run custom_lint`, `flutter test`, and relevant Flutter builds. Latest U-POLISH closure is 216/216 tests. | AGENTS uses the actual analyzer/lint/test commands and marks 216 as a historical, rerunnable baseline. |

## Design System conflicts checked

No design decision conflict remains between `AGENTS.md` and canonical DS v2. The contract now makes these rules enforceable while leaving detailed values and component specs in `docs/DESIGN_SYSTEM.md`:

- HUE Deep Navy and controlled Gold; Gold is not warning/error semantics or a universal action color.
- Semantic light/dark ColorScheme and `HorusSemanticColors`; Material 3 remains the interaction foundation.
- Cairo for Arabic and Inter for English; semantic typography, approved spacing/radius/shadow/motion tokens, and un-capped system text scaling.
- System/Light/Dark themes and RTL/LTR support.
- Shared components follow `REUSE → EXTEND → CREATE`; shared components do not own feature business rules.
- Glass/blur is limited to approved identity/hero surfaces and must not be repeated in high-frequency lists; reduced motion is honored.
- Domain visual character remains Feed content-first, Messages low-noise, Courses contextual, University service/workflow-first, and Profile / More hierarchical; Digital ID remains the bounded premium surface.

The DS1 foundation document's statement that `HorusAppShell` was not connected to GoRouter describes DS1's initial point-in-time implementation. ARCH-1 subsequently wired the adaptive shell through `HorusRouterShell`; this is a migration-history difference, not a visual-system contradiction. The audit preserves DS1 as the design authority and ARCH-1 as the current routing implementation authority.

## Architecture conflicts checked

- The application has one product and five primary domains. There is no Dashboard, Control, Admin, Management, or Portal primary destination.
- University Operations is nested in University; course-specific capability remains in Courses; account preferences/security remain Profile / More.
- Historical user administration is excluded from product UI. Auth, RBAC, account-state enforcement, RLS, and server-side security remain infrastructure.
- The four legacy dashboard/home paths are guarded compatibility redirects and are not active product screens.
- No nested `AGENTS.md` is needed: the repository currently contains only the root guidance file, and domain-level contracts are already maintained in `docs/`.

## S1, S2, and S3 conflicts checked

### S1

The frozen rules in `AGENTS.md` match the current registration source and approved S1 contract: 9-credit minimum; below-2.00 maximum 12; GPA at/above 2.00 maximum 18; credit totals rather than course count; server GPA and configurable published priority; server-side prerequisite recheck; one logical Main Group + Section; no mixing or auto-switch; transactional capacity and atomic confirmation; no post-confirm student add/drop/cohort change; timetable conflicts block confirmation; the Schedule Builder is permission/scope controlled; and the overlap rule is strict, allowing touching boundaries.

**Status mismatch and resolution:** the task contract explicitly sets the current S1 lifecycle status to `COMPLETE`, while the dated final paragraph in `docs/S1_REGISTRATION_CONTRACT.md` says `INCOMPLETE` because a second live UI client's losing last-seat message was not manually observed. The same report records deterministic local concurrency coverage passing (one winner, one `SectionFull`, final capacity 1/1) and successful local registration flows. `AGENTS.md` follows the supplied current lifecycle status `COMPLETE` but preserves the unverified live UI observation as a limitation and prohibits claiming it was runtime-verified. This reconciles status versus a specific evidence gap without changing S1 semantics or rewriting the historical report.

### S2

ARCH-5/ARCH-6 and POST-ARCH reports mark S2 future; no S2 implementation is started. The contract now records the requested future component, TA, publication, scale, final-exam ratio/FR, GPA, attempts, Academic Progress, and Action Plan rules. Repository grading schema allows a maximum 4.0 but no approved numeric score-band table was found. The new stop condition requires the authoritative band table before S2 implementation; it explicitly forbids inferring cutoffs from schema, seeds, or legacy UI. Missing future numeric detail is therefore a guard, not an implemented or contradictory rule.

### S3

ARCH-5/ARCH-6 and POST-ARCH reports mark S3 future; current attendance/exam screens are read-only or existing behavior. The contract records the requested assigned-session instructor, Present/Absent, server-time window, cancellation exclusion, 20% threshold semantics, visible percentage, exam types, collaboration/review/publish stages, room/student allocation, non-overlap reuse, and same-day non-overlap rules. It explicitly forbids starting S3 behavior during unrelated work.

## Security, database, and production conflicts checked

- Supabase Auth remains authentication authority; `AuthState` is centralized, route capability checks deny client navigation where needed, and RLS/RPC/scope checks remain backend authority.
- No `service_role` secret belongs in a client. Do not log credentials/tokens.
- Database changes require versioned migrations and verified RLS; ordinary tests use isolated local/test environments, not production.
- Account enforcement/security infrastructure does not authorize user-administration UI.
- No application, migration, database, or production change was made/accessed during this documentation audit.

## Current debt snapshot checked

- Latest U-POLISH closure classifies University `MINOR_DEBT`, superseding POST-ARCH's earlier `MAJOR_DEBT` baseline.
- S2 and S3 remain `NOT_STARTED`.
- Remaining Feed, Messages, Courses, University, Profile / More, backend/product decision, style, accessibility-runtime, and performance-runtime debt is summarized in `AGENTS.md` §60 and remains linked to the detailed latest reports.
- The latest global report records 9 source-audited placeholder-value/action surfaces; it describes retained presentation values/actions alongside real/local behavior, not nine synthetic data sets.
- The reports do not certify runtime accessibility or performance profiling. `AGENTS.md` therefore distinguishes source/widget evidence from runtime verification.
- Latest U-POLISH validation is 216/216 Flutter tests with analyze/custom lint and documented builds passing. This contract audit did not rerun application tests, by design.

## Required workflow, impact levels, and stop conditions

Verified in `AGENTS.md` §2: request/source preflight; domain and allowed architecture; Design System; permissions/security; S1/S2/S3; true data path; responsive sizes; RTL/LTR; Light/Dark; accessibility/performance; focused tests; implementation; validation. It defines LEVEL 0 documentation through LEVEL 4 database/business-invariant work, proportional verification, and explicit stop conditions for unauthorized DB changes, weakened security, unexpected production need, missing backend contract, destructive work, possible overwrite of user changes, unrelated S2/S3 work, and unresolved material rule/source conflicts.

`AGENTS.md` §62 defines the standard completion report with status, task, impact, branch/HEAD, change summary, architecture, design, security, database/production, tests/analyze/lint/builds, runtime verification level, debt, commit, and push.

## Closure checklist

- [x] Existing root contract was read fully and updated in place, not rewritten from scratch.
- [x] Current source/docs cross-check completed; factual differences are resolved above.
- [x] Five-domain architecture, routes, AuthState, RBAC, tokens, breakpoints, components, data conventions, Course Workspace, and University hierarchy recorded.
- [x] Design, security, database, S1, S2, S3, debt, workflow, impact levels, stop conditions, and final report checked.
- [x] Only root guidance plus the two requested audit/evidence files are intended for commit.
- [x] No nested guidance file is needed.
- [x] No app source or database was modified; production was not accessed.
- [x] Unrelated user files remain untouched and unstaged.
- [x] `UNRESOLVED_MATERIAL_CONTRADICTIONS: 0`.
