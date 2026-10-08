# ARCH-1 App Shell Implementation

## Scope

ARCH-1 activates the DS1 `HorusAppShell` as the shared application frame. It implements the five UI-A1 product domains and keeps the existing feature screens, data paths, permission checks, and backend behavior in place. It does not remove dashboard screens or migrate all current feature pages.

## Primary destinations

`HorusPrimaryDestination` is the canonical typed model. It centrally defines destination identity, root location, icon/selected icon, localized label, and semantic label:

| Destination | Root | Existing root surface |
|---|---|---|
| Feed | `/feed` | Existing `FeedScreen` |
| Messages | `/conversations` | Existing conversation list, with conversation detail nested below it |
| Courses | `/courses` | Existing `CoursesScreen` |
| University | `/university` | `UniversityHomeScreen` linking to permission-available Academic, Academic Records, Finance, Directory, and Operations services |
| Profile / More | `/more` | `ProfileMoreLandingScreen` linking to permission-available profile, identity, settings, security, and help routes |

Feed, Messages, and Courses keep their current backend-connected surfaces. University and More organize already implemented destinations into labeled sections; they introduce no new business data or actions. Their entries are filtered using the existing route capability contract, and the destination screens continue to run their own route and backend authorization checks.

## Responsive frame

The evolved DS1 `HorusAppShell` selects layouts using the canonical `ResponsiveHelper` breakpoints:

| Width class | Layout |
|---|---|
| Compact, under 600 px | Safe-area-aware Material 3 bottom navigation with five destinations |
| Medium, 600–1023 px | Material 3 navigation rail and workspace |
| Expanded, 1024–1439 px | Persistent application sidebar and workspace |
| Large, 1440 px and wider | Persistent sidebar, workspace, and optional detail pane supplied by a feature |

There is no dashboard landing surface. No detail pane is fabricated when the active feature does not supply one. Labels come from the Slang translation resources for Arabic, English, German, and Chinese.

## Router model

The router now places authenticated feature routes inside an outer `ShellRoute`. Inside it, a `StatefulShellRoute.indexedStack` owns five independent primary branches with stable navigator/restoration IDs. The existing `/conversations/:conversationId` route is nested below `/conversations`, preserving that URI and enabling branch-local conversation back navigation. Feed and Courses retain their existing root paths. The added `/university` and `/more` roots are service/identity indexes.

Other audited route declarations remain under the same outer shell at their existing paths and use their existing screen builders. `HorusRouterShell` selects the primary domain from the centralized route map, including legacy deep links such as `/registration` → University and `/digital-id` → More. Required `state.extra` consumers are unchanged. `/home` is retained as a compatibility redirect to `/feed`.

The GoRouter branch stack preserves branch-local roots and the conversation thread stack while switching among primary destinations. Legacy flat destinations remain compatibility siblings inside the shell. While one of these older destinations is open, selecting a primary domain returns to that domain's retained branch when GoRouter still has the branch mounted; the legacy destination itself continues to use its existing page/back behavior. Per-screen navigation-stack consolidation remains part of later domain migration.

## Authentication and permissions

The global auth refresh listener, `AuthState`, route guards, permission loading, and per-route capabilities remain active. Auth and public onboarding destinations stay outside the authenticated shell. After authorization resolves, Feed is the first destination when the current Feed route capability allows it. If Feed is not admitted, the resolver selects an available existing domain capability; an active identity with no granted route capabilities remains at Access Pending. No role-specific shell is introduced.

`/university` and `/more` are active-role shell containers only. Their controls are permission-filtered, and linked destinations retain the pre-existing route capabilities. Navigation visibility is not treated as backend authorization.

## Home and dashboard compatibility

`HomeScreen` no longer owns tab state or a second primary navigation system. The `/home` route redirects to Feed. `DashboardScreen`, `ControlDashboardScreen`, and `ProfessorDashboardScreen` were removed after ARCH-7 reconciled their capabilities. The old `/dashboard`, `/control`, and `/professor-dashboard` URLs remain guarded compatibility redirects into University or Courses. `/home` remains a Feed redirect. No dashboard widget builder remains.

## Explicit limitations

- Screens outside Feed, Messages, and Courses still use their legacy page-level information architecture, even though they now appear inside the shared shell.
- The route-to-domain table uses UI-A1's future-domain mapping, with the four legacy home/control/dashboard route aliases assigned to the owning primary domain; those aliases redirect and do not build legacy screens.
- Runtime device/browser visual checks were not part of the source/widget implementation tests; build/test outcomes are recorded in `ARCH1_TEST_REPORT.md`.
- No database, Supabase, RBAC, RLS, or business-rule changes were made.
