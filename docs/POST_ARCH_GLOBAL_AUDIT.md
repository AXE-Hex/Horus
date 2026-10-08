# POST-ARCH Global Source Audit

## Audit baseline

- Branch: `feat/s1-student-registration`
- HEAD at audit start: `56d54c57530f8f904f2a6aa077b9a0914f89cc7c`
- Product domains: Feed, Messages, Courses, University, Profile / More.
- The only worktree entries at start were the known untracked logo files, user-admin forensic evidence, and `flutter run.md`; they are outside this audit.
- Source style counts below were measured across production `lib/**/*.dart` before cleanup. Domain ownership uses feature paths plus explicit cross-feature components: Feed (`features/feed`), Messages (`features/messaging` plus forum/professor-chat), Courses (course workspace, course/group/TA/attendance screens), University (university, enrollment, institutional, college and institution-wide academic screens), Profile / More (profile/settings/security and identity screens), Shared (theme, shell, reusable widgets/navigation), and Auth/System (remaining auth, welcome, onboarding, splash, route/runtime code). These are lexical source counts, not a lint score.

## Source baseline

| Domain | `Color(0x...)` | `Colors.*` | `EdgeInsets` | `BorderRadius` | `BoxShadow` | `TextStyle` | Blur filters | Empty callbacks |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Feed | 0 | 4 | 38 | 17 | 0 | 6 | 0 | 0 |
| Messages | 0 | 0 | 6 | 1 | 0 | 0 | 0 | 0 |
| Courses | 4 | 53 | 27 | 17 | 2 | 3 | 0 | 0 |
| University | 35 | 270 | 105 | 73 | 6 | 21 | 0 | 1 |
| Profile / More | 82 | 92 | 28 | 25 | 9 | 0 | 0 | 0 |
| Shared | 97 | 43 | 32 | 28 | 9 | 23 | 2 | 0 |
| Auth/System | 65 | 332 | 118 | 90 | 26 | 8 | 1 | 0 |
| **Total** | **283** | **794** | **354** | **251** | **52** | **61** | **3** | **1** |

Three `BackdropFilter`/`ImageFilter.blur` sites were found: the shared glass app bar (sigma 24, with a low-performance fallback), the full-screen animated mesh background (sigma 80, used by Welcome, Style, Splash and Transition), and the full-screen login decoration (sigma 80). None is repeated in Feed or Messages list rows. The latter two are high-cost risks on low-end devices and have no reduced-motion branch in their animation layer.

There is one active empty callback: the Specialization Projects “Details” control. UI-A1 already records it as `NO_OP`/`IMPLEMENT_LATER`; it is known debt, but the visible control does not communicate its unavailable state. It will be changed to a disabled control without inventing a detail workflow. Search and filter controls in Feed and other ARCH debts are separately documented and are not empty callbacks.

Only `profile_editing_sections.dart` contains direct Supabase RPC calls in presentation code, at the documented Profile editing workflow. This remains an architectural debt pending a behavior-preserving extraction. No TODO/FIXME marker was found in production Dart. No feature runtime fake dataset was identified in current feature source; remaining placeholder identifiers are image loading, empty-state, or route recovery UI.

## Domain audit baseline

| Domain | Source-level assessment | Main findings carried into cleanup |
|---|---|---|
| Feed | MINOR_DEBT | ARCH-3 records bounded lazy pagination, refresh, and responsive content width. The local Feed tree has low raw color debt and no list blur. Search/filter/share and several post actions remain explicit product/backend debt. Device frame-time and media memory profiling remain unavailable. |
| Messages | MINOR_DEBT | ARCH-4 records bounded conversation/message pages and compact/master-detail behavior. Messaging is intentionally a single product. Attachments, search, presence, receipts, and course association remain unsupported. Tests cover representative 390/768/1440 widths; no live delivery/runtime profile is claimed. |
| Courses | MINOR_DEBT | ARCH-5 records course-keyed providers, bounded lists, and shared Course Workspace. The Course Workspace file is structurally large (858 lines); S2/S3 workflows remain future. Profile-wide Groups/TA scope, files, and assignments remain documented debt. |
| University | MAJOR_DEBT | ARCH-6/7 and source show the heaviest domain style debt: raw `Colors.*` and constructors remain widespread, including institutional legacy surfaces. The 1,129-line Schedule Builder is a cohesive, high-risk S1 workflow and is not split or behaviorally altered in this phase. Specialization Projects currently exposes a raw backend exception and an empty Details callback. |
| Profile / More | MINOR_DEBT | ARCH-2 consolidated the More hierarchy and documents direct Supabase access in Profile editing, session revocation limitations, and Digital ID placeholder fields. Digital ID remains an intentional premium surface. |
| Shared | MINOR_DEBT | Canonical theme, tokens, HorusAppShell and shared states exist. An older `HorusAdaptiveScaffold` still duplicates primary navigation but has no production consumer; only its obsolete standalone test consumes it. It is a safe structural-removal candidate after the active shell’s responsive tests are confirmed. |
| Auth/System | MINOR_DEBT | Auth routing and recovery remain in place. Auth has legacy local styling and two sigma-80 decoration/animation effects across the login and shared animated mesh. No role-specific dashboard builder remains. |

The route registry contains 64 records covering the original 59-screen inventory plus primary roots, compatibility aliases, and shell-specific entries. Its current classifications include 4 compatibility redirects, 11 public auth/onboarding routes, 5 primary branch/root entries, 2 nested stateful workspace records, and 42 compatibility/shell entries. Five original routes remain documented as confirmed orphans; they are mapped to an owning domain or retained as compatibility surfaces, not silently dropped.

## Navigation and interaction baseline

- Primary navigation has one active router-backed shell: `HorusAppShell`, with five centrally defined destinations and shared responsive breakpoints. Compact uses a safe-area NavigationBar; medium uses a NavigationRail; expanded/large uses the persistent sidebar. Existing primary-shell tests cover these layouts and route selection.
- `HorusAdaptiveScaffold` is not used by application code. Its test constructs an obsolete second five-item navigation model with Home/Forums entries; this test contract does not represent the current product.
- ARCH-4 Messages uses master/detail at wider widths and a full-screen conversation on compact widths. ARCH-3 retains Feed scrolling in its router branch. ARCH-5 retains selected course and nested workspace route context. ARCH-2 retains nested More routes. The implementation reports establish route/state behavior; device-level state preservation has not been certified.
- Current back behavior is router-aware for mapped domain details. Payload-dependent compatibility routes remain in place. Four old application-home paths are guarded redirects, with bookmarked/external-link risk documented in ARCH-7.
- No active dashboard or sixth management destination was found in production navigation.

## Design-system and state baseline

`docs/DESIGN_SYSTEM.md` is authoritative and defines one Material 3 Navy/Gold token system, semantic Light/Dark colors, Arabic/English typography, spacing, responsive breakpoints, state patterns, shared components, accessibility, and restrained glass use. The shared library includes Horus shell/layout, app bar, cards, buttons, text/search fields, status, loading/empty/error/offline, dialog and sheet primitives. Migration remains incremental: raw legacy values are concentrated in University, Profile/More identity surfaces, Auth/System and selected shared widgets.

Across `lib/features`, 63 references to canonical loading/error/empty/offline state components and seven dialog/sheet API call sites were found by source search. Other Material dialogs/sheets exist under feature code, so these counts are minimum usage indicators rather than totals. Forty-eight direct user-facing string-literal candidates were returned by a deliberately narrow regex; the list requires manual review because it also matches technical/demo text and misses composed/localized APIs. Localization remains generated from the four tracked locale catalogs.

## Change gate

This file records the pre-cleanup audit baseline. Source edits begin only after this baseline. The post-cleanup report and machine evidence compare against these measurements. No product-domain move, permission change, route rename, backend change, or S2/S3 behavior is in scope.

## Post-cleanup comparison

The safe cleanup removed the unused adaptive scaffold, replaced one blank Courses state, corrected About product wording, made the known Specialization Projects no-op visibly disabled, replaced six raw-exception surfaces with shared safe error/retry states, and reduced the two sigma-80 full-screen backgrounds to sigma 24 with reduced-motion handling. All five product domains and all route/action ownership stayed the same.

| Source check | Audit start | After cleanup |
|---|---:|---:|
| Raw-style occurrences (six patterns) | 1,795 | 1,782 |
| Hardcoded UI string candidates from the narrow scan | 48 | 41 |
| Empty callbacks | 1 | 0 |
| Blur sites with sigma above 32 | 2 | 0 |
| Raw backend exception text in async error surfaces | 6 | 0 |
| Direct Supabase presentation files | 1 | 1 |
| Synthetic/mock runtime data sets identified | 0 | 0 |

Nine source-audited screens still contain placeholder values/actions alongside real or local data; these are the existing UI-A1 debt surfaces and are enumerated in `POST_ARCH_FINAL_DEBT.md`. Forums placeholder counts were removed in ARCH-4 and the old dashboard summary surface was removed in ARCH-7. The full post-cleanup evidence is under `docs/evidence/post_arch/`.
