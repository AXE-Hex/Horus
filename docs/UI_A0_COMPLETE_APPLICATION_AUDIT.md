# Horus UI-A0 Complete Application Audit

**Audit date:** 2026-10-02
**Repository:** `/home/axe/المستندات/app/Horus`
**Branch:** `feat/s1-student-registration`
**HEAD before:** `23ddb9d12f2fe10080b5b98880a0db79e21df6b5`
**Scope:** static, zero-application-change discovery. No code, routes, data, theme, assets, tests, S2/S3, or design system were modified. No push.

## 1. Census and reconciliation

| Measure | Current result | Counting rule |
|---|---:|---|
| Production `*_screen.dart` files / primary screen classes | 59 | one page destination class/file; orphan reusable `PlaceholderScreen` included |
| Routed destination classes | 58 | unique classes targeted by route builders; `WelcomeScreen` has two paths |
| GoRouter declarations | 59 | 59 declarations in eight flat route modules; 59 unique paths |
| Directly reachable routed screens | 58 | each route builds a destination; role/permission and required-payload gates still apply |
| Unrouted screen files | 1 | `PlaceholderScreen`; reusable static component |
| Major modal workflows | 9 sheet call sites, 1 full-screen media gallery candidate | See modal note below; small dialogs are excluded |
| Major tab views | 5 | Courses (2), Schedule Builder (2), Invoices (filter tabs counted as one major tab view) — exact widget counts vary by state |
| Roles declared | 21 | `UserRole` enum and historical role grant matrix; not a live re-query |
| Permission codes | 30 | `RolePermission` enum |

**Status counts (one primary status per screen file):** COMPLETE 0; PARTIAL 45; BROKEN 3; UI_ONLY 10; PLACEHOLDER 1; UNREACHABLE 0; LEGACY 0; UNKNOWN 0. These statuses are conservative static classifications, not runtime certification.

**By source feature directory:** academic 16; onboarding 10; shared 8; enrollment 5; settings 5; auth 4; feed 2; home 2; messaging 2; students 2; colleges 1; splash 1; welcome 1.

### Previous audit reconciliation

`docs/COMPLETION_MASTER_AUDIT.md` records 58 screen files and 58 route declarations at its 2026-10-01 baseline. The current checkout has 59 files and 59 route declarations. The S1 source introduced `ScheduleBuilderScreen` and `/schedule-builder` since that baseline (the earlier document itself says S1 adds a schedule builder and calls its original action total stale). No other added/removed/renamed screen was established by this static comparison; the file-count delta is exactly +1. Route aliases and helper widgets do not create additional screen files. The previous audit’s 271 callback figure scanned broader source areas and used a different callback list; this audit scans 276 callback-property lines in the current feature presentation/screens tree, so the difference is not a direct change count.

## 2. Product domains and navigation

Current routes are grouped into auth/onboarding, home/dashboard, academic, enrollment, settings, shared, feed, and messaging/institutional destinations. One flat GoRouter is built in `lib/core/router/app_router.dart`, with auth redirects and any-of capability checks in `lib/core/router/route_guard.dart`. There is no global `ShellRoute`; `HomeScreen` owns an adaptive, permission-filtered bottom-navigation pattern and destinations coexist with direct routes. Full route/detail information is in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

Routes with object `state.extra` required for usable detail content: 11. Missing required objects return `RouteArgumentRecoveryScreen`. Optional extra/default cases include `/create-post`, `/digital-id`, `/professor-dashboard`, and `/transition`. `/` and `/welcome` point to the same class; conversation detail uses `:conversationId` path state. There is one unrouted placeholder screen class.

## 3. Roles and authorization model

The client route guard checks a set of permission codes; it does not hardcode a role allowlist for each route. `UI_A0_ROLE_SCREEN_MATRIX.md` shows route-level admission derived from the historical role-permission snapshot in `ROLE_COMPLETION_MATRIX.md` (2026-10-01), and marks backend permission separately. Role labels do not imply permissions. Live role grants were not queried during this phase. RLS/RPC remains the backend authorization boundary; hiding a route/button cannot establish data security.

## 4. Actions and no-op findings

There are **276 callback-property source sites** in production feature `presentation/screens/*.dart` files, including screen section parts; the scan is per callback-property line, not every implicit gesture. Ten direct empty closures occur across those files. Exact locations are in `UI_A0_SCREEN_DUPLICATION_REPORT.md`; rows are in `UI_A0_SCREEN_ACTION_MATRIX.md` and `evidence/ui_a0/actions.json`.

No action is counted as end-to-end implemented solely because a callback exists. Backend target, confirmation, success/error behavior and test coverage remain UNKNOWN in the matrix wherever a source trace could not establish them. Therefore verified implemented actions: 0; handler-bound sites: 266; no-op sites: 10.

## 5. Data, realtime and services

- Registration consumes a live section-capacity stream in `RegistrationRepository.watchSectionAvailability`; `RegistrationScreen` subscribes and updates section availability. This is the only directly established screen-level Realtime flow in the current targeted scan. Reconnect/fallback specifics are in S1 source/evidence and remain unverified here.
- 55 of 59 primary screen source files directly import a provider/repository-named module; this counts an import, not proof of a successful backend transaction. One screen workflow (`ProfileScreen` through `profile_editing_sections.dart`) directly calls Supabase storage/RPC from presentation code. Other Supabase use is intended through repositories/providers; per-path evidence is in the data matrix.
- UI-only or local/static surfaces include theme/style/language preference pages, welcome/transition, static informational pages, placeholder and payment presentation. `PaymentScreen` does not prove a payment transaction workflow.
- Static runtime data is present in institutional/onboarding screens, sessions presentation, and digital-ID theme configuration. The exact number of screens using fake/mock runtime data is UNKNOWN because distinguishing fixtures from curated/static product data needs per-provider tracing; see the data matrix.
- Data dependency coverage is in `UI_A0_SCREEN_DATA_MATRIX.md`; exact tables/RPCs not proven from a widget/provider/repository chain remain UNKNOWN.

## 6. Legacy/dashboard surfaces

Three routed dashboard destinations were found: student `/dashboard`, control `/control`, and professor `/professor-dashboard`. A shared dashboard action widget family and dashboard-named translation namespaces also exist. No separate dean/admin/KPI dashboard route/class was found. The student hub contains academic/enrollment/utilities/digital-ID entries; professor dashboard holds scoped teaching/management context; control dashboard aggregates permission-filtered management shortcuts. Their actions and migration dependencies are preserved in `UI_A0_DASHBOARD_LEGACY_INVENTORY.md`.

## 7. Functional status and duplication

Primary status counts are above. BROKEN identifies visible core controls with confirmed empty handlers (feed, forums and professor chat surfaces); it does not assert the whole screen fails to render. Ten UI_ONLY surfaces have no durable backend workflow established by this source audit. Duplicate groups include three distinct dashboard hubs, glass/native app bar variants, adaptive and home navigation, repeated cards, forms, tabs and loading/empty/error/status patterns. Details in `UI_A0_SCREEN_DUPLICATION_REPORT.md`.

## 8. Design, device and accessibility readiness

- **Design-system compliance:** PARTIAL for all 59 screens. `docs/DESIGN_SYSTEM.md` is absent because of the pre-existing deletion; the untracked root `DESIGN_SYSTEM.md` was read as the available current copy and not modified. A component-by-component visual audit could not certify all checks. See `UI_A0_DESIGN_SYSTEM_COMPLIANCE.md`.
- **Mobile:** Flutter code is platform-neutral and the app has compact navigation/layout code; 0 screens runtime-certified in this phase.
- **Tablet/desktop:** responsive helpers and adaptive scaffold exist; 0 screens runtime-certified in this phase. Screen-level breakpoint coverage and density remain UNKNOWN/PARTIAL.
- **RTL/LTR:** localization infrastructure includes Arabic, English, German and Chinese. Direction-aware behavior is mixed and 0 screens runtime-certified here.
- **Light/dark:** app-level light/dark themes exist. Local color literals exist; 0 screens runtime-certified here.
- **Accessibility:** no screen-level semantics/keyboard/text scaling audit could be completed; 0 screens certified, readiness UNKNOWN/PARTIAL.
- **Visual capture:** not performed. `adb devices` could not start the ADB daemon (`Operation not permitted` binding the listener); no desktop runtime was available. Existing S1 and UI restoration screenshots remain pre-existing evidence and were not changed or presented as new UI-A0 captures. State: `VISUAL_RUNTIME_NOT_VERIFIED`.

## 9. Test coverage

There are 39 Flutter `*_test.dart` files and 9 files under `supabase/tests`; `integration_test/` contains a harness but no integration test suite was counted. Existing focused tests cover selected auth, router, responsive, feed, messaging, academic/registration models and repositories. They do not establish all 59 screen journeys or every action’s live backend behavior. Per-screen test evidence is conservative in the detail catalog. No tests were run for UI-A0, per instruction to keep this audit read-only.

## 10. High-risk redesign dependencies and migration order

Recommended discovery-to-migration dependency sequence (no visual style recommendation):

1. Resolve authoritative design-system file location and finish screen-level responsive/RTL/accessibility states audit.
2. Map current route capabilities, actual live role grants, RLS/RPC scopes and required `extra` payload producers before moving destinations.
3. Preserve registration/schedule builder constraints and S1 realtime/capacity/atomic registration behavior.
4. Map feed and messaging actions/data first because visible empty callbacks exist and their routes share role-dependent access.
5. Map student/professor/control dashboard actions to distinct future domains before migrating dashboard surfaces.
6. Map academic record, advising, finance and institutional operations with their role and database scopes.
7. Consolidate settings/profile/security and static informational pages after account/data ownership and local-vs-server settings are documented.
8. Only then consider classification decisions; `REMOVE_CANDIDATE` is not a deletion authorization.

## 11. Source-of-truth files

- Screen table: `UI_A0_SCREEN_INVENTORY.md`
- Per-screen sections: `UI_A0_SCREEN_DETAIL_CATALOG.md`
- Routes: `UI_A0_ROUTE_SCREEN_MATRIX.md`
- Roles: `UI_A0_ROLE_SCREEN_MATRIX.md`
- Actions: `UI_A0_SCREEN_ACTION_MATRIX.md`
- Data: `UI_A0_SCREEN_DATA_MATRIX.md`
- IA: `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`
- Dashboards: `UI_A0_DASHBOARD_LEGACY_INVENTORY.md`
- Duplication: `UI_A0_SCREEN_DUPLICATION_REPORT.md`
- DS: `UI_A0_DESIGN_SYSTEM_COMPLIANCE.md`
- Classification: `UI_A0_REDESIGN_CLASSIFICATION.md`
- JSON: `docs/evidence/ui_a0/{screens,actions,routes}.json`


## Audit completeness status

This deliverable is **INCOMPLETE as a forensic audit**. The route/file/action census and requested report set are present, but several per-screen detail fields remain explicitly UNKNOWN rather than fully traced through every transitive provider/repository and backend policy. The live role grant snapshot was not refreshed, and device/desktop screenshots could not be captured. The documents are committed as a reviewable static inventory baseline; these gaps must be closed before treating it as the final redesign source of truth.
