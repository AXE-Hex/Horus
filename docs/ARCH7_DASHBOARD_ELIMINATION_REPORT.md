# ARCH-7 Dashboard Elimination Report

## Removal gate

All 36 UI-A1 dashboard capabilities have a final destination or explicit product/debt/future state. The one additional row in the historical plan is an internal navigation shortcut from Control Dashboard to Professor Dashboard; it is merged into the existing Courses destination and retained as an alias in the ledger.

The working replacements were verified before source deletion:

- Student academic shortcuts resolve into University; attendance remains course-contextual in Courses; Digital ID and personal/security/help functions remain Profile / More.
- Teaching work resolves into Course Workspace or shared Messages.
- Registration, advising review/assignment, Schedule Builder, finance, directory and academic records remain in University.
- Dashboard-only local grouping and KPI layout have no remaining product owner.
- Unsupported/no-op behavior is either explicitly retained as debt in its owning domain or made an explicit product decision.

## Source removed

- Student Dashboard widget and four private part files.
- Professor Dashboard widget and five private part files.
- Control Dashboard widget.
- Dashboard-only shared action widget.
- HomeScreen compatibility widget, which had no consumers after /home became a route redirect.
- Generic PlaceholderScreen, which UI-A1 proved was unrouted and had no feature behavior.

The old dashboard destinations are no longer screen builders. /dashboard redirects to /university, /professor-dashboard redirects to /courses, and /control redirects to /university. /home redirects to /feed. Their former route capabilities remain checked by the global auth guard before navigation. Route targets apply their own admission and backend authorization.

## Remaining compatibility

There are four compatibility-only old paths and zero active dashboard builders, links, or primary navigation items. These paths exist to preserve bookmarked/deep links. They do not render dashboard UI and do not form a separate destination architecture.

Professor Chat, Forums, Grades, and College detail routes remain as feature compatibility surfaces for reasons recorded in the final screen ledger. They are not dashboards.

## What was not removed

- Schedule Builder, registration, advisor approval/assignment, Groups, TA management, Feed, Messages, Forums, and Course Workspace functionality.
- Current screens with S2/S3 or backend-decision debt.
- Permission checks, route guards, role resolution, RLS/RPC logic, or historical database migrations.

No active Dashboard terminology or dashboard-specific layout remains in application UI source. Historical audit documents and compatibility URL strings retain historical terminology by design.
