# ARCH-7 Management Workflow Implementation

## Result

The role-specific dashboard widgets and their part files have been removed after mapping their working destinations to the five Horus domains. Management stays capability-driven within the same application shell. No Management/Admin primary destination or role-specific shell was added.

The former ARCH-6 READY_FOR_ARCH7 operations are now accounted for:

- Registration review and advisor approval remain the current scoped University workflow at /advisor-approval, linked from University Operations.
- Advisor assignment remains the existing college-scoped workflow at /dean-assignment, linked from University Operations.
- Control Dashboard shortcuts to both workflows now have the same University entry points.
- Schedule Builder remains under University Operations > Scheduling and keeps its S1 repository/RPC, scope, and conflict behavior.
- Professor groups and TA management are reached contextually from Course Workspace. Their existing route payload and profile-wide backend scope limitations remain visible migration debt.
- Professor-to-TA communication remains the shared Messages conversation through the Professor Chat compatibility adapter.
- Course announcements and file metadata remain in Course Workspace Posts and Materials.
- Urgent News and professor KPI aggregates are not retained as dashboard products: the quick action was a no-op without an audience/backend contract, and the aggregate had no selected-course scope or task destination. Both are documented product decisions.

No business action, permission, RPC, repository contract, database policy, or schema was added or changed. Existing permission-gated service screens retain their independent route and backend checks.

## Dashboard source retirement

Removed source includes DashboardScreen and its four extensions, ControlDashboardScreen, ProfessorDashboardScreen and its five parts, the shared dashboard-only action widget, the unused HomeScreen redirect widget, and the unrouted generic PlaceholderScreen. The three historical dashboard URLs and /home remain thin route redirects. The old route admission contracts remain in place before redirects.

## Security and boundaries

The route-level visibility of University Operations and Course Workspace controls remains a usability filter. It is not authorization. Schedule Builder RPC scope, advisor review/assignment checks, course authorization, message membership RLS, and all other backend checks remain authoritative.

No user-account administration UI was added. Auth, role resolution, RLS, account status enforcement, and permission loading remain security infrastructure.

## Evidence

- Capability-level reconciliation: ARCH7_DASHBOARD_CAPABILITY_LEDGER.md.
- Per-role task/scope contract: ARCH7_MANAGEMENT_PERMISSION_MATRIX.md.
- Route behavior: ARCH7_ROUTE_CLEANUP_REPORT.md.
- Machine evidence: docs/evidence/arch7/dashboard_capabilities.json and management_migration.json.
