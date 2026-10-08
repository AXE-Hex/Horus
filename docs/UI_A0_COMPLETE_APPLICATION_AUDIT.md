# Horus UI-A0C Forensic Source Audit Closure

Audit scope: source-backed inventory completion, with zero application/code/database change.

**Branch:** `feat/s1-student-registration`
**HEAD before UI-A0C:** `556d3c132f40a85306143d679c28ccaf40727c9a`
**Baseline audit commit:** `772ac73b5d09ff6187fdc06b99278ff04099c9ba`
**Worktree note:** pre-existing tracked deletion `docs/DESIGN_SYSTEM.md` and untracked root `DESIGN_SYSTEM.md`, logos, and `flutter run.md` preserved.

## Audit completion assessment

**UI-A0C SOURCE_AUDIT: COMPLETE.** All 59 screen sections now record exact purpose, source-visible structure, actual component tree, displayed fields, actions, entry/exit navigation, data paths, realtime scope, forms/states, permissions, responsive/localization/theme evidence, test references and future-domain mapping. Each backend path is graded separately; partial or inaccessible authorization edges are documented with the inspected source boundary. The automated generic-placeholder validator passes. The per-screen completion table is in `UI_A0_SCREEN_INVENTORY.md`.

**VISUAL_RUNTIME_AUDIT: BLOCKED.** `adb devices -l` and `flutter devices` both failed because the sandbox denied ADB local socket binding (`could not install *smartsocket* listener: Operation not permitted`). No phone/desktop target could be enumerated; no screenshots or runtime certification are available.

## Inventory and actions

| Measure | Current | Evidence/rule |
|---|---:|---|
| Production screen classes/files | 59 | stable existing IDs ACAD-001 through WELC-059 |
| Unique routed destination classes | 58 | 59 declarations target 58 classes; WelcomeScreen has `/` and `/welcome`; PlaceholderScreen has none |
| Route declarations / distinct paths | 59 / 59 | GoRouter route modules |
| Raw callback sites | 276 | callback-property sites, including structural callback slot |
| User-meaningful callback sites | 274 | excludes the two literal null disabled controls; includes enabled-when-available pagination and nested BackButton handlers |
| Major bottom-sheet workflows | 9 callsites | major modal workflow sites; includes sheets nested in existing screens |
| Major tab views | 5 | Courses, Schedule Builder, invoices filter families |
| Current screen statuses | `COMPLETE 0, PARTIAL 45, BROKEN 3, UI_ONLY 10, PLACEHOLDER 1, UNREACHABLE 0, LEGACY 0, UNKNOWN 0` | preserved source classification; runtime independent |
| Actions by trace class | `BACKEND_PATH_COMPLETE 54, LOCAL_ACTION_COMPLETE 86, NAVIGATION_COMPLETE 102, UI_PRESENT_BACKEND_MISSING 16, NO_OP 13, BROKEN_SOURCE 3, UNKNOWN_AFTER_TRACE 0, PARTIAL 0` (274 meaningful actions; two additional disabled null callbacks are raw sites only) | see action matrix; no E2E label without full handler/backend/test evidence |

All 13 no-op actions are individually listed with control and source location; several additional visible controls are classified as missing backend effects or broken source. A user-meaningful callback-site count is not a deduplicated business workflow count.

## Product domains and navigation

Existing domains in code: auth/onboarding, home/dashboard, academic, enrollment, colleges/institutional, feed, messaging, settings, shared services, student identity, splash/welcome. Future domain migration mapping is recorded per screen as FEED, MESSAGES, COURSES, UNIVERSITY, PROFILE_MORE, SHARED, AUTH, or SYSTEM; this mapping is not implemented architecture. Route map remains flat GoRouter plus role/capability-dependent HomeScreen shell.

## Roles, permissions, and grants

Current local stack: 21 active roles, 30 permission codes, 156 role-permission grants. Development account snapshot: 12 local accounts in 10 roles (1 each academic_advisor, dean, department_head, freshman, guest, professor, rector, registrar_officer, teaching_assistant; 3 regular_student). Role-screen cells express route admission from the actual local grants and `route_guard.dart`; they do not imply backend/RLS authorization or data scope. See role matrix.

## Data, security and realtime

Provider/controller identities and repository file query catalogs are in the per-screen data matrix. All 59 screens have a resolved source data-path classification; backend authorization is separately marked VERIFIED, PARTIAL, NOT_APPLICABLE or UNKNOWN_AFTER_TRACE. No production endpoint was queried. Two actual application Realtime flows were found: GLOBAL_AUTH_REALTIME (shared AuthController authorization refresh affecting 49 authenticated route classes) and FEATURE_DATA_REALTIME (RegistrationScreen section-capacity stream); `BaseRepository.subscribe` is unused.

## Static/mock values

No MOCK_RUNTIME_DATA fixture was identified in the reviewed screen/provider paths. PLACEHOLDER_RUNTIME_DATA is present on ACAD-001, ACAD-004, ACAD-006, ACAD-015, ACAD-016, ENRO-024, ONBO-041, SETT-047, SHAR-048, STUD-057 and STUD-058 (11 screens); this is distinct from mock data. Static product content and local settings are classified separately in `screens.json`.

## Route reachability

Route declaration, guards, visible/programmatic producers, deep-link handlers, payload producer and target screen are recorded route-by-route. Reachability: 42 NORMAL_UI, 11 CONTEXTUAL_UI, 1 PROGRAMMATIC_ONLY, 5 ORPHAN_CONFIRMED. Orphans remain declared and documented; no route was removed. A GoRouter declaration alone does not establish external deep-link configuration.

## Dashboard/legacy surfaces

Three dashboard destinations remain: DashboardScreen `/dashboard`, ControlDashboardScreen `/control`, ProfessorDashboardScreen `/professor-dashboard`. Their unique summary fields, actions, route permissions and future domain mappings are enumerated in `UI_A0_DASHBOARD_LEGACY_INVENTORY.md`; zero functionality is authorized for removal by this report.

## Reuse, duplicates, and design-system comparison

Repeated source families include GlassContainer/GlassScaffold/GlassSliverAppBar, AppCard, local/domain cards, loading/empty/error widgets, academic schedule/list patterns, and forms. Similar-purpose groups and distinctions appear in the duplication report. Design compliance is PARTIAL for all 59 screens pending numerical token/dimension and runtime/accessibility verification.

**DESIGN_SYSTEM_SOURCE_CONFLICT: YES.** Comparison used the read-only root `DESIGN_SYSTEM.md` copy because tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree. Neither was edited.

## Responsive, RTL, theme, accessibility, tests

| Topic | Source result | Runtime/test status |
|---|---|---|
| Responsive source classes | `FIXED_LAYOUT 10, MOBILE_ONLY_SOURCE 32, RESPONSIVE_SOURCE_PRESENT 17` | source-only |
| Arabic / English | translation keys and title values now resolved for all but dynamic/hardcoded no-key cases; screen JSON documents keys/literals | runtime RTL/LTR not verified |
| Light/dark | 46 screens contain `Theme.of(context)` reads; hardcoded colors enumerated per screen | runtime not verified |
| Accessibility | static semantics evidence not exhaustively established | not runtime-certified |
| Tests | 39 Flutter test files and 9 SQL files found; exact class/file matches in test report | no tests run; no E2E inferred |

## Redesign dependencies and migration ordering evidence

Current dependency order evidence: preserve route/auth/RBAC + localization foundations; document route extras and model contracts; migrate unique dashboard functions into their future domains; retain Registration/Schedule Builder transactional dependencies and availability stream; keep profile/digital ID identity data together; consolidate only after duplicate data/permission contracts are traced. This is dependency sequencing, not a visual redesign proposal.

## Prior audit reconciliation

`docs/COMPLETION_MASTER_AUDIT.md` baseline: 58 screen files / 58 route declarations. Current repository: 59 screen classes/files and 59 declarations. The exact added screen/route is S1 ScheduleBuilderScreen `/schedule-builder`. The route count now includes alias `/welcome` alongside `/`; classes targeted are 58 because `WelcomeScreen` is shared and one class PlaceholderScreen is unrouted. Callback count 276 is a current raw callback-property scan and is not directly comparable with previous 271 broad-source count.


## Strict completion gate

| Requirement | Resolved | Evidence / remaining gap |
|---|---:|---|
| Screen purpose and current visible title | 59/59 | source-specific purpose; localized titles or dynamic/hardcoded title note in screen catalog/JSON |
| Exact visible structure / component tree | 59/59 each | actual source-order hierarchy and named inline/companion widgets are in detail catalog and machine inventory |
| Full transitive provider → repository → operation → RLS trace | 59/59 path classifications | Each screen has a full source path or explicit NONE/local classification; backend authorization is separately BACKEND_AUTH_VERIFIED / PARTIAL / NOT_APPLICABLE where reviewed. Individual unresolved policy claims remain labeled with the exact migration/search boundary. |
| User-meaningful action callpaths | 274/274 classified | BACKEND_PATH_COMPLETE 54; LOCAL_ACTION_COMPLETE 86; NAVIGATION_COMPLETE 102; UI_PRESENT_BACKEND_MISSING 16; NO_OP 13; BROKEN_SOURCE 3; UNKNOWN_AFTER_TRACE 0 |
| Current role grants | COMPLETE | local DB: 21 roles, 30 permissions, 156 grants |
| Route reachability classification | 59/59 | 42 NORMAL_UI; 11 CONTEXTUAL_UI; 1 PROGRAMMATIC_ONLY; 5 ORPHAN_CONFIRMED |
| Source responsive classification | 59/59 | 17 adaptive evidence, 32 mobile-only source, 10 fixed-layout source; not runtime readiness |
| Localization title evidence | 59/59 | title text has localized, dynamic, or hardcoded source description; runtime direction not certified |
| Dashboard function mapping | COMPLETE source inventory | all three current destinations and unique functions mapped |
| Fake/mock runtime data | 0 mock datasets identified | placeholders/decorative deterministic graphics classified separately |


## Final requested metrics (source-only)

- Screens with purpose/name and localization resolution: 59/59 (dynamic route/data titles and hardcoded untranslated labels are explicitly marked in detail catalog).
- Exact visible structure: 59/59; exact component tree: 59/59. Each detail section lists actual source widgets and companion parts. Runtime visual certification is tracked separately.
- Data path classification: 59/59. Backend security claims remain individually graded and do not treat route admission as data authorization. Operation-specific policies/RPC guards are cited in each screen/action path.
- Source responsive evidence: 59/59 classified: 17 adaptive helper/breakpoint indicators, 32 mobile-only source, 10 fixed-layout source. Device readiness: 0 certified.
- Realtime: 49 authenticated route destinations are affected by GLOBAL_AUTH_REALTIME; one screen (RegistrationScreen) subscribes to FEATURE_DATA_REALTIME section-capacity updates. These scopes are separated; unused BaseRepository helper excluded.
- Direct UI-layer Supabase: SETT-046 ProfileScreen (avatar storage + `update_my_profile` RPC). Repository-backed, direct Supabase, and local/static paths are distinguished in all 59 data rows. MOCK_RUNTIME_DATA screens: 0 identified after full source search; PLACEHOLDER_RUNTIME_DATA screens: 11 (ACAD-001, ACAD-004, ACAD-006, ACAD-015, ACAD-016, ONBO-041, SETT-047, SHAR-048, STUD-057, STUD-058, plus ENRO-024).
- Route reachability: 42 NORMAL_UI; 11 CONTEXTUAL_UI; 1 PROGRAMMATIC_ONLY; 5 ORPHAN_CONFIRMED. External mobile deep-link handlers were not found; platform deep-link viability is not runtime-certified.
- Source test mapping: 59/59 screens classified with exact matching test names/files where present; no tests run. Screen/action runtime E2E verification: 0 claimed.

## Runtime limitation

Static source closure is complete. `adb devices -l` and `flutter devices` both failed before enumeration because ADB could not bind its local smartsocket in the sandbox; runtime state, locale, light/dark, and device layout remain uncertified.


## UI-A0C current reconciliation

- Screens: 59; routed destination classes: 58; route declarations/unique paths: 59/59.
- Source-specific purpose, visible structure, component tree and displayed-data sections: 59/59 each. Data-path and navigation classifications: 59/59 each.
- Responsive source classification: 59/59; localization, theme and test source classifications: 59/59 each. These counts mean documented source evidence or an explicit non-applicable/limitation result; they do not certify runtime behavior.
- Actions: 276 raw callback sites; 274 user-meaningful actions. Meaningful-action classifications: BACKEND_PATH_COMPLETE 54, LOCAL_ACTION_COMPLETE 86, NAVIGATION_COMPLETE 102, UI_PRESENT_BACKEND_MISSING 16, NO_OP 13, BROKEN_SOURCE 3, UNKNOWN_AFTER_TRACE 0, PARTIAL 0. Runtime E2E verified actions: 0.
- Route producers resolve to 42 NORMAL_UI, 11 CONTEXTUAL_UI, 1 PROGRAMMATIC_ONLY and 5 ORPHAN_CONFIRMED.
- Feature-data Realtime: RegistrationScreen only. Global auth authorization refresh is shared infrastructure affecting authenticated route classes; it is not feature-data Realtime.
- Fake/mock runtime fixtures: 0 identified after source search; placeholder runtime values: 11 screens: ACAD-001, ACAD-004, ACAD-006, ACAD-015, ACAD-016, ENRO-024, ONBO-041, SETT-047, SHAR-048, STUD-057, STUD-058.
- `DESIGN_SYSTEM_SOURCE_CONFLICT = YES`; root `DESIGN_SYSTEM.md` was the same read-only comparison source used by UI-A0B.
- The automated placeholder validator passes for all 59 screen sections. SOURCE_AUDIT: COMPLETE. VISUAL_RUNTIME_AUDIT: BLOCKED by sandbox ADB socket denial; source completion is not affected.
