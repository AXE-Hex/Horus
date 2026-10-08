# UI-A1 Route Architecture Plan

This is a conceptual route proposal only. Current GoRouter declarations, guards, and route names remain unchanged in UI-A1. Full 59-row declaration/entry/payload/guard crosswalk is in `docs/evidence/ui_a1/route_migration.json` and the existing exact source evidence in UI-A0C.

## Proposed route hierarchy

```text
/auth/welcome
/auth/login
/auth/recovery
/auth/guest-registration
/auth/access-pending
/feed
/feed/compose
/feed/post/:postId
/messages
/messages/:conversationId
/courses
/courses/:courseId
/courses/:courseId/people/groups
/courses/:courseId/people/:personId
/courses/:courseId/attendance
/courses/:courseId/grades
/courses/:courseId/schedule
/university
/university/academic/registration
/university/academic/records/transcript
/university/academic/records/results
/university/academic/progress
/university/academic/timetable
/university/academic/exams
/university/operations/scheduling
/university/operations/advising
/university/operations/registration-review
/university/finance/invoices
/university/finance/invoices/:invoiceId/payment
/university/directory/colleges
/university/directory/colleges/:collegeId
/university/directory/departments/:departmentId
/profile
/profile/digital-id
/profile/settings
/profile/security
/profile/security/sessions
/profile/security/password
/profile/help
/system/transition
```

Routes not listed individually above are mapped in the route JSON and are nested under their future parent domain. Course and University boundaries are capability/context based, not role-based app modes.

## Current-route decisions

The machine-readable route map assigns all 59 current routes exactly one of `KEEP_PATH`, `RENAME_LATER`, `NEST_LATER`, `MERGE_LATER`, or `REMOVE_AFTER_PARITY`, and records source declaration, navigation producer, current reachability, route permission, payload, conceptual future path, and migration state. Legacy dashboard paths are `REMOVE_AFTER_PARITY`; no route is removed now. Confirmed orphan destinations are mapped into their owning domain rather than dropped.

## Payload and deep-link strategy

For all 11 current `state.extra` routes, see `route_migration.json` and the enumerated route rows. Current consumer and producer evidence is carried from `routes.json`. For entity payloads (course, college, department, professor/staff, conversation), migrate to stable `PATH_ID` plus `FETCH_BY_ID`, then render a recoverable loading/not-found/unauthorized state. Use `QUERY_PARAM` for shareable search/filter/sort state. Use `PROVIDER_STATE` for ephemeral selected tab, scroll position, and unsaved composer draft. Use serializable `ROUTE_STATE` only for short-lived context that cannot be re-fetched. Avoid required in-memory model objects for destinations intended to support deep links. Existing payload-dependent paths include professor profile/groups/TAs/chat, college portal/staff/departments/details, department detail, staff rating detail and submit rating.

## Security and admission

Carry forward current route capability checks as route admission. Gate each action independently by action permission and scope. Backend authorization remains authoritative; a path ID or route access is not authorization. Deep links must pass the same current-user, active-account, role-resolution, permission, and data-scope checks as in-app entry. Preserve missing-state recovery behavior during migration, then replace object casts with ID fetch and explicit not-found/denied states.
