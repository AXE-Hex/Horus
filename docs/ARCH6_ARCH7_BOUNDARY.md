# ARCH-6 / ARCH-7 Boundary

ARCH-6 establishes the University service hierarchy and gives its current
routes canonical, permission-filtered entry points. It does not remove or
rewrite legacy management surfaces.

## ARCH-7 closure

ARCH-7 has resolved the five University capabilities previously marked
`READY_FOR_ARCH7`: registration review and advisor assignment now have
canonical University Operations entries, Schedule Builder remains reachable
through the authorized Scheduling operation, and the two dashboard-only
shortcuts are merged or retired according to their existing contracts.

Student, Professor, and Control Dashboard widget implementations have been
removed after the owning domains and compatibility route behavior were
verified. `/dashboard`, `/professor-dashboard`, and `/control` retain their
existing route admission checks and redirect to University or Courses;
`/home` redirects to Feed. These paths are compatibility redirects, not active
dashboard destinations. No dashboard screen is a primary navigation item or
signed-in landing.

The dashboard ledger accounts for all 36 unique capabilities. S2 academic
semantics, three S3-dependent read surfaces, and existing scoped/group/file/
forum debt remain explicitly classified; these do not require retaining a
dashboard implementation. See `docs/ARCH7_DASHBOARD_CAPABILITY_LEDGER.md` and
`docs/ARCH7_DASHBOARD_ELIMINATION_REPORT.md`.

## Original ARCH-6 deferrals

- Registration request review (`ENRO-022`, `/advisor-approval`): currently
  functional and permission/scope protected; final institutional workflow
  placement and management UX remain ARCH-7.
- Dean advisor assignment (`ENRO-023`, `/dean-assignment`): current college
  scope and RPC authorization remain; final management UX remains ARCH-7.
- Schedule Builder operational screen (`ACAD-013`, `/schedule-builder`):
  University now exposes the authorized entry. ARCH-7 may complete its
  management-workflow integration; its S1 behavior and server scope are not
  part of that redesign.
- Control Dashboard, Professor Dashboard, and Student Dashboard source remain
  for any capability still awaiting parity. They are not University landing
  destinations.
- Professor urgent institutional-news shortcut remains no-op/product-scope
  debt and requires the ARCH-7 announcement audience decision.

## Explicitly excluded

User/account administration is not part of ARCH-7 migration and must not be
reintroduced. Account state enforcement remains security infrastructure.
Student registration, timetable, transcript, and invoice access are services,
not dashboard cards. Course-scoped work remains Courses-owned.

See `docs/evidence/arch6/dashboard_university_parity.json` for every UI-A1
dashboard function assigned to University and its ARCH-6 / ARCH-7 state.
