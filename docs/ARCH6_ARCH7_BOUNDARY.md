# ARCH-6 / ARCH-7 Boundary

ARCH-6 establishes the University service hierarchy and gives its current
routes canonical, permission-filtered entry points. It does not remove or
rewrite legacy management surfaces.

## Ready for ARCH-7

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
