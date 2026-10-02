# UI-A0 Current Information Architecture

This documents the current flat GoRouter architecture only. No route or destination is changed.

```text
Launch
└── /splash
    ├── unauthenticated → /welcome → /language-selection → /login or /guest-registration
    ├── authenticated without active role → /access-pending
    └── authenticated with role → resolveInitialDestination(permission/role state)
        ├── /home (permission-adaptive HomeScreen navigation)
        │   ├── /dashboard (student academic surface)
        │   ├── /control (management shortcuts)
        │   ├── /feed → /create-post, media gallery and post workflows
        │   ├── /conversations → /conversations/:conversationId
        │   ├── /courses → /specialization-projects
        │   ├── /schedule → /schedule-builder, /exam-schedule
        │   ├── /registration → /invoices → /payment
        │   ├── /digital-id
        │   └── /settings → /profile, /change-password, /about, /privacy-policy,
        │       /biometrics → /sessions, /notifications, /support, /tutorials
        ├── academic routes: grades, transcript, progress, subject results,
        │   action plan, attendance, schedule, exams, courses, professor dashboard/profile,
        │   TA/group management, professor chat
        ├── enrollment: registration, invoices/payment, advisor approval, dean assignment
        ├── institutional/onboarding: colleges, college portal/details/departments,
        │   staff directory/details, department detail, submit rating
        └── shared: forums, notifications, support, sessions, tutorials
```

## Route behavior

- `lib/core/router/app_router.dart` concatenates route lists and creates one `GoRouter` at `/splash`; there is no `ShellRoute`/nested route shell.
- `lib/core/router/route_guard.dart` applies auth redirects, then any-of permission checks for non-public routes. Unknown protected paths deny by default. This is client navigation authorization; backend RLS/RPC remains authoritative.
- Home destinations are built from current auth role/permission state in `lib/features/home/presentation/screens/home_screen.dart`; `/dashboard` is a role-filtered student entry, while `/control` and `/professor-dashboard` remain current surfaces.
- `/` and `/welcome` both build `WelcomeScreen`. `/conversations/:conversationId` uses a path parameter. Several detail routes require an in-memory `extra` and render route recovery when absent; see route matrix.
- Bottom navigation, tabs and sheet workflows are feature-local and not a global shell. Major tab views currently include Courses, Schedule Builder and Invoices filter tabs.

## Future-domain mapping only

| Current area | Migration mapping (not implemented) |
|---|---|
| Feed, create post | FEED |
| Conversation list/thread, professor chat | MESSAGES |
| Courses, academic records, schedules, exams, professor tools | COURSES |
| Colleges, departments, enrollment, finance, advising, institutional management | UNIVERSITY |
| Profile, digital ID, settings, sessions, security | PROFILE / MORE |
| Login, welcome, onboarding | AUTH |
| Splash, transition, shared states | SYSTEM / SHARED |

Dashboard-named surfaces remain part of the current tree and are itemized in `UI_A0_DASHBOARD_LEGACY_INVENTORY.md`.
