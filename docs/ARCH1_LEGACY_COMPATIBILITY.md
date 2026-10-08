# ARCH-1 Legacy Compatibility

## Home

`/home` is retained and redirects to `/feed`. `HomeScreen` no longer constructs role-based tabs, and new primary navigation never enters HomeScreen or a dashboard. Colleges and other existing destinations remain reachable from current routes and the University service hierarchy.

## Dashboards

The following routes and screen sources remain present and permission-gated:

| Legacy route | Existing screen | Shell-selected domain |
|---|---|---|
| `/dashboard` | `DashboardScreen` | University |
| `/control` | `ControlDashboardScreen` | University |
| `/professor-dashboard` | `ProfessorDashboardScreen` | Courses |

These routes are not primary destinations. Their existing dashboard actions and deep links are not removed. They remain available until the UI-A1 capability parity plan has been implemented in owning domains.

## Other current routes

All 59 current paths remain in the router map. Existing GoRoute builders are retained, including the route argument recovery screens and their `state.extra` types. Legacy destinations render within the shared app shell with primary selection derived from their path. `docs/evidence/arch1/route_domain_map.json` lists each exact route and its compatibility behavior.

## State and authorization

Current route capability definitions, authentication refresh, inactive/banned/missing-profile handling, and Supabase authorization remain unchanged. The shell does not infer backend authorization from a visible navigation item. No dashboard source or user/account administration section was removed or reintroduced by this migration.
