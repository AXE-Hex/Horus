# ARCH-1 Route → Domain Map

> Current navigation presentation: the user-approved `hest.md` integration now exposes Home, My workspace, Courses, Colleges and Messages, with account access in the top bar. See [main application integration](design/main-application-integration.md). Historical phase counts below are preserved as phase evidence; route permissions and business contracts are unchanged.

The source of truth is `lib/core/navigation/route_domain_map.dart`, generated against the 59-route UI-A0C/UI-A1 inventory and tested for complete key coverage. The machine-readable route inventory is `docs/evidence/arch1/route_domain_map.json`.

## Current route projection

All 59 current route paths remain represented. Their shell behavior is one of:

- `STATEFUL_PRIMARY_BRANCH`: `/feed`, `/conversations`, `/courses`.
- `COMPATIBILITY_ROUTE_IN_SHARED_SHELL`: current legacy feature destinations, including payload-dependent routes and all retained dashboards.
- `PUBLIC_AUTH_OR_ONBOARDING_OUTSIDE_SHELL`: authentication and public preference/onboarding routes.

The added `/university` and `/more` service/identity roots bring the current router declaration count to 61 while preserving all 59 audited paths.

| Primary domain | Current route count |
|---|---:|
| Feed | 3 |
| Messages | 4 |
| Courses | 5 |
| University | 24 |
| Profile / More | 15 |
| Auth | 7 |
| System | 1 |
| Shared (UI-A1 source classification) | 0 after shell projection |
| **Total current routes** | **59** |

The route-map projection assigns `/home` to Feed because it redirects to `/feed`; `/control` to University because it contains university operations; and `/dashboard` to University as a legacy academic entry. `ProfessorDashboardScreen` maps to Courses. These are selected-shell domains, not changes to the route's own authorization contract.

## Payload and deep links

### P0 update — 2026-10-04

The original ARCH-1 inventory and its eleven required-extra records below are
historical phase evidence. The current routes preserve typed extras and add
bounded recovery when those extras are absent:

- `/manage-tas` and `/manage-groups` load the signed-in professor through the
  existing provider after the unchanged route capability check. They do not
  select a different professor from the URL.
- `/professor-profile?professorId=<uuid>` resolves that explicit profile ID;
  missing or malformed IDs retain recovery. There is no implicit self profile.
- `/department-detail?departmentId=<uuid>` reads the active department by ID.
- `/college-departments?collegeId=<uuid>` reuses the existing typed college
  resolver and keeps department queries college scoped.
- `/college-portal?collegeKey=<catalog-key>` restores an exact known static
  catalog entry. Existing backend lookup still requires a matching college ID
  or code; an absent match never becomes an unscoped directory request.

Updated producers retain their existing payloads and include these query IDs
for restoration. Legacy payloads keep precedence. Resolver states are loading,
empty, safe error/retry, or the existing screen. Identity-dependent providers
reload when the account ID changes. No route path, primary domain, guard,
backend grant, RLS, or S1/S2/S3 behavior changed. OS deep-link registration and
email recovery are outside this change. Evidence and remaining payload-only
routes are recorded in [05_DEEP_LINK_REPORT.md](../fix/05_DEEP_LINK_REPORT.md).

### Original ARCH-1 phase behavior

All current required `state.extra` routes keep their path, producer, payload type, builder, and missing-payload recovery behavior. The route JSON marks the 11 required extras. The conversation thread continues to use its `conversationId` path parameter. Optional extras remain optional and keep their current fallbacks. This phase does not replace object payloads with IDs or alter route names, except `/home` redirecting to the active Feed root.

All authenticated current feature paths are children of the shell route and resolve to the matching existing route builder. The global auth/permission redirect is still evaluated on route changes. External platform deep-link registration was not changed.

## Machine-map fields

Each record carries current route, screen ID/class, declaration source, primary domain, shell behavior, legacy status, required payload flag, path parameters, payload evidence, route permission, compatibility behavior, UI-A1 route decision, and A0C reachability. New roots have no current screen ID and are labeled `NEW_PRIMARY_ROOT`.
