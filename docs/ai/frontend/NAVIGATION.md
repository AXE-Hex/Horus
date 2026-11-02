# HORUS — GoRouter and Information Architecture

## Destination and route source of truth

- Inspect the current approved navigation contract, actual GoRouter declarations, stateful shell branch identities and tests. Do **not** infer branch counts, order, role access or destination names from archived screenshots or design proposals.
- Keep one canonical user-facing destination per capability; preserve contextual deep links and valid legacy compatibility routes without creating competing screens.
- Show navigation appropriate to the authenticated user's verified scopes. Navigation visibility is only a presentation choice; server/database access enforcement is mandatory.

## Route and guard requirements

- Preserve GoRouter stateful shell history, nested routes, deep links, back-navigation semantics and incoming notification links.
- A route guard improves UX but **does not enforce security**. Protected backend operations and private data must be authorized through server/database checks.
- Avoid redirect loops and blank screens during initial auth, token refresh, pending activation, role/scope change or logout.
- For multi-role users, a workspace selector changes visible context only; it does not grant new permissions or auto-escalate privileges.
- Check direct URL access, refreshed browser tabs, bookmark/deep-link entry, browser back/forward, system back and resumed sessions.
- Preserve existing authorized deep-link entry points and a consistent owning feature for each flow.
- Contextual shortcut links are allowed; creating multiple competing implementations for the same operation is not.

## Adaptive navigation

- Compact phones: appropriately dense bottom destinations, overlays and full-screen features when justified (for complex workflows).
- Medium tablets: responsive shell and side rail/navigation pattern appropriate to available width.
- Expanded desktop/web: useful sidebar and wider content composition without simply stretching mobile cards or duplicating sidebar links in the page body.
- Keep semantics, focus management, keyboard shortcuts and RTL destination order consistent with design and platform conventions.

## Navigation change checklist

1. Map current route name/path and owning feature.
2. Inspect guards, shell branch index, redirects and relevant deep-link consumers.
3. Confirm permitted scope and backend access rules.
4. Check compact/medium/expanded and RTL/LTR.
5. Test initial load, back/forward, direct links, missing resource, denied resource and account switch.
6. Avoid branch index changes unless owner explicitly authorizes necessary migration and regression coverage.

Do not add new destinations or privileged functionality based solely on archived plans or speculative future architecture.

## Navigation safety

GoRouter redirect decisions should be consistent with async auth/role state; avoid redirect loops, inaccessible back stacks, duplicate route destinations and stale route state after logout or role changes. Test direct URL access and deep links in addition to in-app taps. UI route guards are an extra layer, never substitutes for RLS or trusted API authorization.

## Deep-link safety and preservation

- Do not permit stale deep links to reveal cached private detail after logout, user switch or role revocation; redirect/deny safely without leaking resource existence.
- Preserve browser refresh/back-forward behavior, state restoration and valid route parameters. Decode/validate route parameters before repository access.
- Verify authenticated, unauthenticated, loading, denied, missing resource, expired session and redirected flows with relevant route tests.

## GoRouter navigation contracts

- Verify actual named routes, nested shell branches, URL patterns, redirect/refresh listeners and deep links before refactoring. An approved UI destination list does not automatically match internal router branches.
- Preserve restoration, browser history and back-button semantics across authenticated/unauthenticated transitions. Ensure nested navigation remains predictable on desktop/web as well as phone.
- Guards may prevent unauthorized UI traversal, but backend RBAC/ABAC/RLS must independently deny direct API calls and tampered URLs.
- Do not create duplicate routes to work around permission bugs. Reconcile route contract changes with bookmarks, tests, localized labels and migration shims as appropriate.
- Test invalid/deleted resource routes, deferred auth refresh, account switching, permission revocation, reload and direct deep links.
