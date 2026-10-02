# UI-A0 Screen Duplication Report

Static duplication inventory; no components were merged.

| Pattern/group | Evidence | Relationship | Audit finding |
|---|---|---|---|
| Student / Professor / Control dashboards | `student_dashboard_screen.dart`, `professor_dashboard_screen.dart` + parts, `control_dashboard_screen.dart` | Distinct role contexts, overlapping summary/shortcut affordance | Similar hub role with non-equivalent academic/management functions. Preserve unique actions and permission scope. |
| Academic list/detail cards | academic screen files use screen-local cards and shared `AppCard` / `UniversityCard` | Repeated card purpose across courses, grades, schedule, projects | Token/component consistency needs screen-level validation; no equivalence assumed. |
| Glass and app bars | `glass_app_bar.dart`, Flutter `AppBar`/`SliverAppBar` in screen sources | Multiple navigation/header treatments | Duplication in app bar implementations and title/action spacing. |
| Bottom nav, rail, dashboard action grids | `home_screen.dart`, `horus_adaptive_scaffold.dart`, dashboard widgets | Two navigation systems coexist; adaptive scaffold is not the route shell | Repeated destinations/navigation patterns; parent-shell relationship should be mapped before migration. |
| Invoice filter tabs and course tabs | `invoices_screen.dart` / `invoice_actions_widgets.dart`; `courses_screen.dart` | Similar tab interactions with separate implementations | Repeated tab patterns, different domain state. |
| Forms | login, guest registration, password recovery/change, profile edit, post creation, rating, registration | Repeated fields, validation, submit/error patterns | No single cross-domain form component contract found; audit field rules individually. |
| Empty/loading/error | shared `HorusEmptyState`, `HorusErrorState`, skeleton widgets; many screen-local branches | Both shared and bespoke state UIs | Implementations repeat and are not consistently routed through shared components. |
| Status/badge/progress | `AppBadge`, `AppProgressBar`, registration capacity/status, attendance/grade state widgets | Similar status indicators | Mixed use of shared primitives and local color-coded widgets; color-only accessibility needs per-screen check. |
| Identity cards | `HorusIdentityCard`, digital ID card front/back/interaction and dashboard ID section | Shared identity representation plus specialized digital credential | Not duplicates in purpose: physical identity presentation and interactive ID card differ; shared data source should be traced. |

## Confirmed dead callback evidence

Empty callback literals found by `rg` in feature code:

- `lib/features/feed/presentation/screens/feed_screen.dart:203,213`
- `lib/features/feed/presentation/screens/feed_post_card.dart:219,374`
- `lib/features/shared/presentation/screens/forums_screen.dart:90`
- `lib/features/academic/presentation/screens/professor_dashboard_management.dart:65`
- `lib/features/academic/presentation/screens/professor_dashboard_actions.dart:30`
- `lib/features/academic/presentation/screens/specialization_projects_screen.dart:227`
- `lib/features/academic/presentation/screens/professor_chat_screen.dart:187`
- `lib/features/academic/presentation/screens/professor_dashboard_screen.dart:58`

There are 10 source sites (some lines contain separate callbacks); the callback-site action matrix identifies the six empty closures in primary `*_screen.dart` files. Remaining companion part/widget sites are listed above and are not all represented in the 167 primary-screen callback census.
