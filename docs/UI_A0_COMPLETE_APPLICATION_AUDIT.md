# Horus UI-A0B Forensic Source Audit

Audit scope: source-backed inventory completion, with zero application/code/database change.

**Branch:** `feat/s1-student-registration`
**HEAD before UI-A0B:** `67d249885a2976d9a127ca4b3d0a78a25b213701`
**Baseline audit commit:** `772ac73b5d09ff6187fdc06b99278ff04099c9ba`
**Worktree note:** pre-existing tracked deletion `docs/DESIGN_SYSTEM.md` and untracked root `DESIGN_SYSTEM.md`, logos, and `flutter run.md` preserved.

## Audit completion assessment

**SOURCE_AUDIT: INCOMPLETE.** All 59 screen IDs now have source-specific purpose/name evidence and source markers; local RBAC is current; route and dashboard data are enriched. However, the strict UI-A0B completion rule requires every callback’s complete call path and every provider/repository/backend/RLS trace to be fully resolved. The present matrix deliberately leaves many such edges PARTIAL/UNKNOWN. Source-level component sequences are extracted, but they do not claim a fully reconstructed widget AST for every screen.

**VISUAL_RUNTIME_AUDIT: BLOCKED.** `adb devices -l` was not rerun because the static source audit is not complete. Prior audit evidence records the local ADB daemon could not start due the execution environment. No runtime screenshots are certified.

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
| Actions by trace class | `IMPLEMENTED_E2E 13, IMPLEMENTED_LOCAL_ONLY 20, NAVIGATION_ONLY 82, UI_ONLY 3, NO_OP 10, PARTIAL 148, BROKEN 0, UNKNOWN 0` | see action matrix; no E2E label without full handler/backend/test evidence |

The ten empty closures remain no-ops and are individually listed. A user-meaningful callback-site count is not a deduplicated business workflow count.

## Product domains and navigation

Existing domains in code: auth/onboarding, home/dashboard, academic, enrollment, colleges/institutional, feed, messaging, settings, shared services, student identity, splash/welcome. Future domain migration mapping is recorded per screen as FEED, MESSAGES, COURSES, UNIVERSITY, PROFILE_MORE, SHARED, AUTH, or SYSTEM; this mapping is not implemented architecture. Route map remains flat GoRouter plus role/capability-dependent HomeScreen shell.

## Roles, permissions, and grants

Current local stack: 21 active roles, 30 permission codes, 156 role-permission grants. Development account snapshot: 12 local accounts in 10 roles (1 each academic_advisor, dean, department_head, freshman, guest, professor, rector, registrar_officer, teaching_assistant; 3 regular_student). Role-screen cells express route admission from the actual local grants and `route_guard.dart`; they do not imply backend/RLS authorization or data scope. See role matrix.

## Data, security and realtime

Provider/controller identities and repository file query catalogs are in the per-screen data matrix. The transitive operation trace remains PARTIAL for numerous screens because some provider methods or individual downstream query/policy edges are not exhaustively resolved. No production endpoint was queried. Two actual application Realtime flows were found: AuthController authorization refresh subscriptions and RegistrationScreen section-capacity stream; `BaseRepository.subscribe` is unused.

## Static/mock values

No identified MOCK_RUNTIME_DATA screen dataset was found in presentation screens/providers (0 identified). Digital-ID preview uses placeholder dash values for GPA/level/term/expiry; deterministic seeded random card pattern/circuit marks are decorative graphics. Product static content includes payment method names, privacy policy and placeholder copy. This does not prove server fixtures are absent.

## Route reachability

Route literal producers are source-searched and payload-required paths are marked PAYLOAD_DEPENDENT. This search returns 52 routes with a screen or launch producer, 9 normal UI/launch routes, 33 permission-dependent UI routes, 11 payload-dependent declarations, and 6 routes with no producer. The latter are marked ORPHAN only as “no source literal found”; dynamic/computed navigation and platform deep links remain an unresolved limitation. A GoRouter declaration alone does not establish external deep-link configuration.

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
| Source structure/component evidence | 59/59 source summaries | exact exhaustive widget hierarchy is not reconstructed for every inline subtree |
| Full transitive provider → repository → operation → RLS trace | INCOMPLETE | repositories and query literals are inventoried, but method/policy edges remain PARTIAL/UNKNOWN on multiple screens |
| User-meaningful action callpaths | INCOMPLETE | 148 callback sites are PARTIAL; no-op controls are individually recorded |
| Current role grants | COMPLETE | local DB: 21 roles, 30 permissions, 156 grants |
| Route reachability classification | 59/59 source classifications | 9 normal UI/launch, 33 permission-dependent, 11 payload-dependent, 6 no producer; indirect/deep links unresolved |
| Source responsive classification | 59/59 | 17 adaptive evidence, 32 mobile-only source, 10 fixed-layout source; not runtime readiness |
| Localization title evidence | 59/59 | title text has localized, dynamic, or hardcoded source description; runtime direction not certified |
| Dashboard function mapping | COMPLETE source inventory | all three current destinations and unique functions mapped |
| Fake/mock runtime data | 0 mock datasets identified | placeholders/decorative deterministic graphics classified separately |


## Final requested metrics (source-only)

- Screens with purpose/name and localization resolution: 59/59 (dynamic route/data titles and hardcoded untranslated labels are explicitly marked in detail catalog).
- Screens with complete literal widget-by-widget vertical hierarchy: 0/59 certified; all 59 have source-ordered major layout constructors and declared component/part class lists. The audit remains incomplete on this strict criterion.
- Screens with complete provider→repository→query→RLS path across all displayed values: 0/59 complete under the strict criterion. 129 repository method/query edges are cataloged; 3 screen workflows have operation-specific backend security evidence (registration confirmation, schedule-builder writes, profile/avatar updates).
- Source responsive evidence: 59/59 classified: 17 adaptive helper/breakpoint indicators, 32 mobile-only source, 10 fixed-layout source. Device readiness: 0 certified.
- Realtime: 50 authenticated-capable screens can observe global authorization refresh; RegistrationScreen additionally consumes section-capacity stream. Distinct application flows: 2; unused BaseRepository helper excluded.
- Direct UI-layer Supabase: SETT-046 ProfileScreen (avatar storage + `update_my_profile` RPC). Screens with repository/provider repository references: 30; source matrix separately lists direct and method-level targets. Fake/mock runtime screens identified: 0.
- Route counts: 9 normal UI/launch, 33 permission-dependent, 11 payload-dependent, 6 ORPHAN; deep-link-only verified: 0. External mobile deep links not configured by source evidence found.
- Source test mapping: 39 Flutter test files and 9 SQL test files; no tests run. Screen/action E2E test coverage is not claimed.

## Runtime limitation

No screenshot capture attempted in this continuation before static trace completion. Prior ADB attempt failed to start its daemon; mark `VISUAL_RUNTIME_NOT_VERIFIED`. No runtime state, locale, light/dark, phone/tablet/desktop certification is claimed.
