# UI-A0 Current Information Architecture

Current source architecture only. Flat GoRouter in `lib/core/router/app_router.dart`; public/auth redirect and any-of route capability guard in `lib/core/router/route_guard.dart`. There is no ShellRoute; HomeScreen is a role/permission-filtered shell. Route aliases/payload requirements are in the route matrix.

```text
Launch `/splash`
├── signed-out → `/welcome` or `/login`
│   ├── `/language-selection` → `/ui-style-selection` → `/theme-selection` → `/transition` → `/login`
│   ├── `/guest-registration`
│   └── `/forgot-password`
├── signed-in, no role → `/access-pending`
└── signed-in, role → resolveInitialDestination
    ├── `/home` — HomeScreen primary shell
    │   ├── feed `/feed` → `/create-post`; post comments/options; full-screen media gallery candidate
    │   ├── messages `/conversations` → `/conversations/:conversationId`
    │   ├── courses `/courses` → `/specialization-projects`
    │   ├── schedule `/schedule` → `/schedule-builder`, `/exam-schedule`
    │   ├── university enrollment `/registration` → `/invoices` → `/payment`; advisor review and dean assignment
    │   ├── digital ID `/digital-id`
    │   └── profile/settings `/settings` → `/profile`, `/change-password`, `/about`, `/privacy-policy`, `/biometrics`, `/sessions`, `/notifications`, `/support`, `/tutorials`
    ├── `/dashboard` — DashboardScreen (student academic/services shortcut aggregate)
    ├── `/control` — ControlDashboardScreen (university control shortcuts)
    ├── `/professor-dashboard` — ProfessorDashboardScreen (professor groups/stats/management)
    │   ├── `/professor-profile`, `/manage-groups`, `/manage-tas`, `/professor-chat` (profile extra required on several routes)
    ├── academic record routes: `/grades`, `/transcript`, `/progress`, `/subject-result`, `/action-plan`, `/attendance`, `/schedule`, `/exam-schedule`
    ├── enrollment routes: `/registration`, `/payment`, `/invoices`, `/advisor-approval`, `/dean-assignment`
    ├── institutional routes: `/colleges-selection` → `/college-portal` → `/college-details`, `/college-departments`, `/academic-staff`, `/department-detail`; `/staff-rating-detail` → `/submit-rating`
    ├── `/forums`
    └── reusable unrouted `PlaceholderScreen` is not a destination
```

## Existing dashboard destinations

`/dashboard`, `/control`, and `/professor-dashboard` are current route names and remain in the inventory. Functional migration mapping is isolated in `UI_A0_DASHBOARD_LEGACY_INVENTORY.md`.

## Navigation evidence and limitations

`routes.json` contains the GoRouter declaration line, route class, literal screen source paths containing target route strings, extra/state producer requirements, and route admission classification. Literal source discovery can miss computed/indirect navigation; those entries are marked ORPHAN only as “no source literal producer found,” not proof of intentional deletion. External platform deep-link configuration/runtime is not verified.
