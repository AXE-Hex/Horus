# F0 Authentication, Roles, Permissions, and Shared Routes

## Contract

Supabase Auth is the identity/session authority. Flutter loads the matching
`profiles` row, active `user_roles`, and `role_permissions` only after Auth
returns a user. The client stores canonical permission codes for route and
visibility decisions; PostgreSQL RLS and protected RPCs remain the data
authorization boundary.

`AuthState.phase` is the single derived lifecycle state:

| Phase | Meaning | Protected navigation |
|---|---|---|
| `initializing` | Auth is restoring an existing local session | Wait on splash |
| `signedOut` | No authenticated user | Public routes only |
| `loadingIdentity` | Auth user exists; profile and grants are loading | Wait on splash |
| `ready` | Matching, active, unbanned profile and role assignments are loaded | Require route capability |
| `noRole` | Active profile has no active role assignment | Access pending |
| `inactive` / `banned` | Profile is blocked | Access pending; no grants |
| `missingProfile` | Profile is absent or does not match Auth user | Access pending |
| `failed` | Identity/grant lookup failed | Access pending; safe error code only |

Sign-out clears identity, permission grants, realtime subscription, expiry
timer, and outstanding identity generation before remote revocation. A token
refresh updates the current Auth user or reloads identity if the user changed.
New account creation continues to rely on the database signup trigger, which
assigns the least-privileged guest role; metadata is not treated as a grant.

## Verified source and local database

The source enums in `lib/core/auth/roles.dart` and the permission-code mapping
in `lib/core/auth/role_extensions.dart` match the fresh-reset local database:
21 active roles and 30 permission catalog entries. All 21 roles and their
actual permission sets are listed below. Local verification was run by
`scripts/database/verify_role_route_matrix.py`.

| Role | Category | Local permission codes |
|---|---|---|
| `rector` | academic leadership | announcements.create, colleges.manage, courses.manage, departments.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, registration.review, schedules.manage, students.advise, students.assign_advisor |
| `dean` | academic leadership | announcements.create, courses.manage, departments.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, registration.review, schedules.manage, students.advise, students.assign_advisor |
| `department_head` | academic leadership | announcements.create, courses.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, registration.review, schedules.manage, teaching_assistants.manage |
| `assistant_hod` | academic leadership | announcements.create, courses.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, registration.review, schedules.manage, teaching_assistants.manage |
| `academic_coordinator` | academic leadership | announcements.create, courses.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, schedules.manage |
| `professor` | teaching staff | announcements.create, attendance.manage, forums.access, grades.manage, groups.manage, materials.upload, notifications.read, posts.create, profiles.read, profiles.self_edit, support.submit, teaching_assistants.manage |
| `lecturer` | teaching staff | announcements.create, attendance.manage, forums.access, grades.manage, materials.upload, notifications.read, posts.create, profiles.read, profiles.self_edit, support.submit |
| `teaching_assistant` | teaching staff | attendance.manage, forums.access, materials.upload, notifications.read, profiles.read, profiles.self_edit, support.submit |
| `registrar_officer` | student affairs | notifications.read, profiles.read, profiles.self_edit, registration.manage, registration.review, support.submit |
| `academic_advisor` | student affairs | attendance.read, grades.read, notifications.read, profiles.read, profiles.self_edit, schedule.read, students.advise, support.submit |
| `librarian` | student affairs | library.manage, notifications.read, profiles.read, profiles.self_edit, support.submit |
| `freshman` | student | attendance.read, courses.enroll, finance.read, grades.read, materials.read, notifications.read, profiles.read, profiles.self_edit, schedule.read, support.submit |
| `regular_student` | student | attendance.read, courses.enroll, finance.read, forums.access, grades.read, materials.read, notifications.read, posts.create, profiles.read, profiles.self_edit, ratings.submit, schedule.read, support.submit |
| `student` | student | attendance.read, courses.enroll, finance.read, grades.read, materials.read, notifications.read, profiles.read, profiles.self_edit, schedule.read, support.submit |
| `class_representative` | student | attendance.read, courses.enroll, finance.read, forums.access, grades.read, materials.read, notifications.read, posts.create, profiles.read, profiles.self_edit, ratings.submit, schedule.read, support.submit |
| `alumni` | student | forums.access, grades.read, jobs.read, materials.read, notifications.read, profiles.read, profiles.self_edit |
| `dorm_supervisor` | facilities | notifications.read, profiles.self_edit, support.submit |
| `security_officer` | facilities | notifications.read, support.submit |
| `guest` | external | *(no permissions)* |
| `parent` | external | notifications.read |
| `recruiter` | external | jobs.read |

Differences among adjacent roles are intentional and preserved. In
particular, professor retains `groups.manage` and `teaching_assistants.manage`
while lecturer does not; teaching assistants do not have `grades.manage`.
Parent does not get dependent academic data without a validated relationship
contract. Recruiter is restricted to `jobs.read`. Guest remains permissionless,
including with adversarial rector metadata in the seeded guest fixture.

## Shared navigation contract

`route_guard.dart` contains a typed `RolePermission` to route capability map.
All 58 GoRouter declarations are classified: 10 public routes and 48
capability entries (including the recoverable `access-pending` route); 47
protected routes were checked for each role against the local grants. A role
may pass a shared capability gate only when its current active grant set
contains the route's mapped capability. A missing or unknown route mapping
fails closed. The route guard is a UX boundary only; RLS/RPC checks remain
mandatory.

Legacy `/language-selection`, `/ui-style-selection`, and `/theme-selection`
remain reachable as public onboarding pages. Defaults stay device language
and `ThemeMode.system`. F0 leaves these pages in place because they are still
explicitly routed; any removal or redirect is a later product cleanup.

Routes that require `state.extra` use the shared `route_arguments.dart` type
reader and show recoverable navigation back to `/splash` when required input
is absent or mistyped. No feature data is synthesized. Current route inventory
contains no duplicate declarations according to the local role-route check.

## Focused tests

- Flutter tests cover role parsing, enum/catalog counts, grant clearing,
  inactive-state denial, permission refresh, guarded routes, public routes,
  and recoverable missing route arguments.
- `scripts/database/verify_role_route_matrix.py` verifies all 21 roles against
  live local role and permission rows, all route declarations, and explicit
  least-privilege negative contracts.
- Existing pgTAP suites cover anonymous and guest boundaries, metadata role
  spoofing, profile ownership, role and permission table mutation protection,
  `has_permission`/`get_my_role`, and inactive, banned, deleted, missing,
  expired, future, and inactive-role cases.
- `scripts/database/verify_development_accounts.py` authenticates the 12
  local fixtures and checks role/permission presence plus the seeded guest
  metadata-spoof case. No credentials or tokens are emitted.

Flutter checks do not prove database authorization. Database checks do not
prove screen-level end-to-end behavior; the 58 screens remain outside F0's
feature completion scope.
