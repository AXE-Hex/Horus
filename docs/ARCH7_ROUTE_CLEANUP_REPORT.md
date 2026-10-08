# ARCH-7 Route Cleanup Report

Dashboard routes are retained only as admission-guarded compatibility redirects. Their old route permission entries remain in route_guard.dart so access is not broadened by URL compatibility. Redirect targets are normal Horus domains and their own guards/backend authorization remain authoritative.

| Old route | Old screen | Primary domain | Behavior |
|---|---|---|---|
| /dashboard | DashboardScreen | UNIVERSITY | COMPATIBILITY_ONLY → /university |
| /professor-dashboard | ProfessorDashboardScreen | COURSES | COMPATIBILITY_ONLY → /courses |
| /control | ControlDashboardScreen | UNIVERSITY | COMPATIBILITY_ONLY → /university |
| /home | HomeScreen compatibility widget | FEED | COMPATIBILITY_ONLY → /feed |

- /dashboard redirects to University, matching the audited domain map and academic nature of that legacy entry.
- /professor-dashboard redirects to Courses; the Courses route then applies its existing courses.enroll OR courses.manage gate. A grades-only identity falls back through the normal auth resolver.
- /control redirects to University, whose operation rows are independently filtered by existing route capabilities.
- /home redirects to Feed. The HomeScreen compatibility widget is no longer constructed anywhere.
- No other route was renamed or deleted. All 59 audited route paths remain represented by the ARCH-1 route/domain map.
- `currentRouteDomains` continues mapping the compatibility route strings to University, Courses, and Feed; no active Dashboard domain exists.
