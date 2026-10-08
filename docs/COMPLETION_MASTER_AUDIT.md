# Horus Complete Functional Census — Master Audit

**Audit type:** read-only static repository audit plus read-only inspection of the connected Horus Supabase project's schema, role grants, RLS state, buckets, and function signatures. No application tests were run and no production rows were queried. **Audit date:** 2026-10-01.

## Repository state

| Check | Result |
|---|---|
| Repository | `/home/axe/المستندات/app/Horus` |
| Branch | `restore-ui-pre-edit-safe` |
| HEAD | `232211abd108e7acc252c5007f6d473f33de6eb1` |
| `git status --short` | clean at audit start; no uncommitted files |
| Recent commits | `232211a` Android toolchain; `eb67cc6` Android toolchain; `f38e4a2` test/docs; `bfaf5f2` guarded back navigation; `0b87d93` offline fonts/data compatibility; `033eb7a` profile/ID/settings; `71e21b4` feed/academic; `e4bac5d` auth/navigation; `4039cae` UI foundations; `22b783b` palette compatibility |

No code was modified, no tests were executed, and no commit or push was made. The four audit reports are the only intended output of this task.

## Census totals and counting rules

| Measure | Count | Meaning |
|---|---:|---|
| Production `*_screen.dart` files | 58 | `rg --files lib | rg '_screen\\.dart$'`; includes the reusable placeholder screen |
| GoRouter paths | 58 | Eight flat route modules; parameterized conversation thread counts as one declared route |
| Roles | 21 | `UserRole` enum and live `role_definitions` agree |
| Permission codes | 30 | `RolePermission` enum/live permission vocabulary |
| Callback/action binding occurrences | 271 | Source matches for `onPressed`, `onTap`, `onLongPress`, `onSubmitted`, `onSaved`; includes reusable components and non-screen code |
| Direct no-op callbacks | 10 | Empty callback bodies found by source scan; listed in `ACTION_COMPLETION_MATRIX.md` |
| Flutter test files | 30 | Unit/widget/model/router/config tests, no end-to-end app suite found |
| SQL test files | 8 | pgTAP/security/contract suites under `supabase/tests` |
| `integration_test/` | 0 | Directory not present |

The status counts below are **primary screen classifications** (one per production screen), based on static inspection, not runtime pass/fail. Secondary flags such as `DEAD_ACTION`, `UNTESTED`, and `SECURITY_RISK` can overlap. No screen is called COMPLETE because no end-to-end runtime verification was performed.

| Primary status | Count |
|---|---:|
| COMPLETE | 0 |
| PARTIAL | 43 |
| BROKEN | 3 |
| UI_ONLY | 11 |
| BACKEND_ONLY | 0 (screen classification) |
| MOCK | 0 found as a production screen data source; static presentation data exists in onboarding/profile/ID areas |
| PLACEHOLDER | 1 |
| DEAD_ACTION | 10 action bindings |
| UNREACHABLE | 0 route declarations missing; 12 routes require in-memory `extra` data and therefore cannot be restored from a cold deep link |
| SECURITY_RISK | 0 confirmed client-side bypass found; route guards remain UX only and must not be treated as the security boundary |
| UNTESTED | 58 screens lack end-to-end/live-backend verification in repository tests |

Primary screen status list is provided in `ROLE_COMPLETION_MATRIX.md`; action-level evidence and caveats are in `ACTION_COMPLETION_MATRIX.md` and `DB_UI_GAP_MATRIX.md`.

## Source and live database method

The source audit inspected all 58 production screen paths, the eight route modules, `app_router.dart`, `route_guard.dart`, auth/role code, repositories/providers/controllers, callback bindings, Flutter tests, SQL tests, and migrations. The connected live project was inspected only through schema/metadata and configuration queries. Public relations have RLS enabled in the live snapshot; `profile_directory` is a view (`security_invoker=false`) with restricted projected fields and an internal permission predicate. Storage buckets: `avatars` public; `chat_media`, `course_files`, and `post_media` private. No personal records were read.

The live migration history includes an entry named `003_types_completion` without a corresponding repository migration file; migration history also reports timestamp substitutions for checked-in migrations. Treat this as migration-history drift to reconcile before future deployment. This audit did not apply migrations.

## Screen-by-screen inventory

Route permissions use “any listed permission” in the client guard. The route table below is a client-side gate, not a substitute for table RLS/RPC authorization. “Role scope” is derived from current live grants, so similarly named roles are not merged.

| Screen file (basename; feature directory shown) | Route | Role/permission scope | Data/source summary | Primary status |
|---|---|---|---|---|
| academic/academic_progress_screen.dart | `/progress` | grades.read or students.progress.read | grades, enrollments/registration summaries | PARTIAL |
| academic/action_plan_screen.dart | `/action-plan` | grades.read | action_plan_items | PARTIAL |
| academic/attendance_screen.dart | `/attendance` | attendance.read/manage | attendance, course data | PARTIAL |
| academic/courses_screen.dart | `/courses` | courses.enroll/manage | courses, semesters | PARTIAL |
| academic/daily_schedule_screen.dart | `/schedule` | schedule.read or schedules.manage | schedules and registered courses | PARTIAL |
| academic/exam_schedule_screen.dart | `/exam-schedule` | schedule.read or schedules.manage | exam_schedules; not online-exam attempts | PARTIAL |
| academic/grades_screen.dart | `/grades` | grades.read | grades | PARTIAL |
| academic/manage_groups_screen.dart | `/manage-groups` | groups.manage | student_groups, group_members | PARTIAL; requires route extra |
| academic/manage_tas_screen.dart | `/manage-tas` | teaching_assistants.manage | teaching_assistants, profile_directory | PARTIAL; requires route extra |
| academic/professor_chat_screen.dart | `/professor-chat` | forums.access | shared messaging path; send callback is empty | BROKEN; route extra required |
| academic/professor_dashboard_screen.dart | `/professor-dashboard` | grades.manage or courses.manage | professor repository dashboard data | PARTIAL; empty action present |
| academic/professor_profile_screen.dart | `/professor-profile` | grades.manage or courses.manage | professor_details, departments, groups, announcements, files, office_hours | PARTIAL; route extra required |
| academic/specialization_projects_screen.dart | `/specialization-projects` | courses.enroll/manage | department_projects / institutional data | PARTIAL; empty action present |
| academic/subject_results_screen.dart | `/subject-result` | grades.read | grade result data | PARTIAL |
| academic/transcript_screen.dart | `/transcript` | grades.read | published grades/transcript repository | PARTIAL |
| auth/access_pending_screen.dart | `/access-pending` | any authenticated state (guard special case) | auth/profile state | PARTIAL |
| auth/forgot_password_screen.dart | `/forgot-password` | public | Supabase password reset | PARTIAL; end-to-end mail flow untested |
| auth/guest_registration_screen.dart | `/guest-registration` | public then auth redirect | Supabase sign-up; DB trigger grants guest | PARTIAL |
| auth/login_screen.dart | `/login` | public | Supabase Auth + profile/roles | PARTIAL; screen tests exist, no live auth test run |
| colleges/college_portal_screen.dart | `/college-portal` | profiles.read | colleges/departments; requires extra | PARTIAL |
| enrollment/advisor_approval_screen.dart | `/advisor-approval` | registration.review or students.advise | registration_requests, RPCs | PARTIAL |
| enrollment/dean_advisor_assignment_screen.dart | `/dean-assignment` | students.assign_advisor | profile_directory, assign_student_advisor RPC | PARTIAL |
| enrollment/invoices_screen.dart | `/invoices` | finance.read | invoices | PARTIAL |
| enrollment/payment_screen.dart | `/payment` | finance.read | invoice presentation; no payment transaction path | UI_ONLY |
| enrollment/registration_screen.dart | `/registration` | courses.enroll or registration.manage | courses, sections, registrations, grades | PARTIAL |
| feed/create_post_screen.dart | `/create-post` | posts.create | posts + post_media storage | PARTIAL |
| feed/feed_screen.dart | `/feed` | profiles.read or forums.access | posts, likes, comments, post_media | BROKEN; empty toolbar actions |
| home/control_dashboard_screen.dart | `/control` | any control permission | mixed leadership cards; action data coverage incomplete | PARTIAL |
| home/home_screen.dart | `/home` | profiles.read | auth/profile + navigation destinations | PARTIAL |
| messaging/conversation_list_screen.dart | `/conversations` | forums.access | conversations, conversation_members | PARTIAL |
| messaging/conversation_thread_screen.dart | `/conversations/:conversationId` | forums.access | messages, reactions, memberships | PARTIAL |
| onboarding/academic_staff_screen.dart | `/academic-staff` | profiles.read; requires extra | profile directory/staff details | PARTIAL |
| onboarding/college_departments_screen.dart | `/college-departments` | profiles.read; requires extra | departments | PARTIAL |
| onboarding/college_details_screen.dart | `/college-details` | profiles.read; requires extra | college static/detail data | PARTIAL |
| onboarding/colleges_screen.dart | `/colleges-selection` | profiles.read | colleges | PARTIAL; route is protected despite onboarding name |
| onboarding/department_detail_screen.dart | `/department-detail` | profiles.read; requires extra | departments/projects | PARTIAL |
| onboarding/language_screen.dart | `/language-selection` | public | local preference | UI_ONLY |
| onboarding/staff_rating_detail_screen.dart | `/staff-rating-detail` | ratings.submit or grades.read; requires extra | profile/detail presentation; rating contract incomplete | PARTIAL |
| onboarding/style_screen.dart | `/ui-style-selection` | public | local style preference | UI_ONLY |
| onboarding/submit_rating_screen.dart | `/submit-rating` | ratings.submit or grades.read; requires extra | no confirmed ratings table/RPC | UI_ONLY |
| onboarding/theme_screen.dart | `/theme-selection` | public | local theme preference | UI_ONLY |
| settings/about_screen.dart | `/about` | profiles.read | static content | UI_ONLY |
| settings/change_password_screen.dart | `/change-password` | profiles.self_edit | Supabase Auth password update | PARTIAL |
| settings/privacy_policy_screen.dart | `/privacy-policy` | profiles.read | static content | UI_ONLY |
| settings/profile_screen.dart | `/profile` | profiles.self_edit | profiles + get_my_profile_private/update_my_profile; avatar storage | PARTIAL |
| settings/settings_screen.dart | `/settings` | profiles.self_edit | user_preferences/local settings + navigation | PARTIAL |
| shared/forums_screen.dart | `/forums` | forums.access | forums, forum_posts; tap action no-op | BROKEN |
| shared/notifications_screen.dart | `/notifications` | notifications.read | notifications; preference table has no screen | PARTIAL |
| shared/placeholder_screen.dart | none (reusable) | n/a | static message | PLACEHOLDER |
| shared/security_screen.dart | `/biometrics` | profiles.self_edit | local biometric toggle/platform API boundary | PARTIAL; server not authoritative |
| shared/sessions_screen.dart | `/sessions` | profiles.self_edit | user_sessions metadata and delete action | PARTIAL; revocation semantics not proven |
| shared/support_screen.dart | `/support` | support.submit | no clear persisted support-ticket contract confirmed | UI_ONLY |
| shared/transition_screen.dart | `/transition` | public | route transition/static | UI_ONLY |
| shared/tutorials_screen.dart | `/tutorials` | profiles.read | static/help content | UI_ONLY |
| splash/splash_screen.dart | `/splash` | public | auth state + startup routing | PARTIAL |
| students/digital_id_screen.dart | `/digital-id` | courses.enroll | profile/student identity + locally selected ID theme | PARTIAL |
| students/student_dashboard_screen.dart | `/dashboard` | grades.read/manage or students.progress.read | grades/academic summary | PARTIAL |
| welcome/welcome_screen.dart | `/`, `/welcome` | public | local/onboarding navigation | UI_ONLY |

`PARTIAL` is a conservative finding: a real data path exists, but the complete action/error/auth/runtime journey is not verified or the domain has material missing operations. “UI_ONLY” describes the primary interaction surface; it does not mean every static screen is defective.

## Roles and permissions

The 21 enum roles match the live role definitions. Live permission assignments and per-role gaps are tabulated in `ROLE_COMPLETION_MATRIX.md`. Critical live distinctions: `professor` has groups.manage and teaching_assistants.manage; `lecturer` does not. `teaching_assistant` can manage attendance and upload materials but cannot enter professor dashboard/manage groups/manage TAs routes. Rector has colleges.manage; dean and lower leadership do not. Parent currently has notifications.read only; guest has no permission; recruiter has jobs.read but no jobs UI. Dorm supervisor lacks profiles.read and security officer has only notifications.read/support.submit.

The route guard permits a route if **any** permission in the route's set is present. Database policies/RPCs are the security authority. Guest registration remains public and uses Supabase Auth; the backend trigger assigns the guest role. Live RLS metadata showed RLS on all public tables/partitions inspected; public `avatars` URLs are intentionally public, while the other three buckets are private.

## Routing findings

- 58 unique declarations in eight flat GoRouter modules; no shell route or role-specific navigation shell found.
- Ten public declarations are `/splash`, `/login`, `/forgot-password`, `/`, `/welcome`, `/language-selection`, `/ui-style-selection`, `/theme-selection`, `/transition`, `/guest-registration`.
- `/access-pending` is separately allowed for any authenticated state, including a user with no active role; this is a deliberate access-pending path.
- `/digital-id` is guarded by `courses.enroll`; alumni lack that permission and cannot reach it.
- Several UI features share routes and resolve destinations from permissions, but route-specific variation is limited. Professor, lecturer, and TA are not explicitly separated in the route module; the permission intersection determines access.
- Twelve routes require `state.extra` data (professor profile/dashboard management, college portal/details/departments, department/staff/rating details). A route can be entered in-app with its extra but a cold link/refresh cannot reconstruct it and falls into route error handling.
- Old language/style/theme onboarding routes remain public. `/colleges-selection` is role protected even though its name suggests onboarding.
- No route declaration is missing for the 58 screen files; the reusable `PlaceholderScreen` has no route.
- Route guard is a client UX check. SQL/RLS/RPC remains the real boundary; no conclusion about data safety is inferred from routes.

## Database-to-UI and UI-to-database summary

The live database has significant capabilities without usable production UI: library catalog/borrow/reservation/history; online exam setup/attempts/questions/answers/cheat events/similarity reports; scholarship applications; notification preferences; virtual classes and attendance; payment transactions; shared-file download UX; office-hour management workflow; job board for recruiter/alumni; support-ticket persistence; durable rating submission; robust device/session revocation; and forum thread creation/moderation. Exact table and UI gaps are in `DB_UI_GAP_MATRIX.md`.

Existing UI controls without a verified current backend contract include payment processing against `payment_transactions`, scholarship and library workflows, rating persistence, forum creation/replies, online exam controls, notification preference settings, office-hour booking/publication, support ticket persistence, and settings toggles whose state is local-only. Empty callbacks are dead actions, not functional buttons. See action matrix for paths and evidence.

## Professor role — detailed status

| Feature | UI | Backend | RLS | Tests | Status / blocker |
|---|---|---|---|---|---|
| Dashboard | professor dashboard | professor repository reads summary sources | tables have RLS and course-scope helpers | compatibility/model tests only | PARTIAL; dashboard action callbacks include no-op |
| Assigned courses | course listing/profile views | courses, enrollments, professor/course relation | can_teach_course/can_manage_course scope | no live integration test | PARTIAL; no full roster handoff verified |
| Course roster | embedded in professor tools | enrollments/registrations | scoped helpers | none | PARTIAL; dedicated roster action coverage unclear |
| Grades | grades screen/repository | grades table upsert/select | grades.manage + student/course scope | no write integration test | PARTIAL; write result and policy interaction unverified |
| Attendance | attendance screen/repository | attendance | attendance.manage + course scope | no mutation integration test | PARTIAL |
| Announcements | professor profile section | announcements | permission and author/scope RLS | none | PARTIAL; publication workflow not proven end-to-end |
| Materials/files | upload dialog/profile section | shared_files + private course_files | upload/read policies and path checks | SQL storage tests, no UI integration | PARTIAL; download affordance/path not complete |
| Teaching assistants | manage TAs screen | teaching_assistants, profile_directory | teaching_assistants.manage/course checks | none | PARTIAL; route requires extra; role grants professor only among teaching staff |
| Groups | manage groups screen | student_groups, group_members | groups.manage/course scope | none | PARTIAL; route requires extra |
| Professor chat | professor chat UI | conversations/messages shared repository | conversation membership RLS | messaging layout/model coverage, not send flow | BROKEN; send button empty |
| Posts | shared feed/create-post | posts/comments/likes/media | feed policies + private post_media | feed media/model tests | PARTIAL; feed toolbar and card actions include no-ops |
| Professor profile | professor profile screen | professor_details, profile directory, announcements/files/groups/office_hours | scoped table/storage policies | compatibility tests only | PARTIAL; route requires extra; office-hour workflow incomplete |
| Office hours | profile section | office_hours table | RLS enabled; role/course policy | none | PARTIAL; no complete create/edit/booking flow established |
| Ratings | staff rating/detail screens | no confirmed durable rating capability in live schema | none identified | none | UI_ONLY / missing backend |
| Notifications | shared notification screen | notifications + delivery rows | owner and permission policy | typed records only | PARTIAL; preference controls absent |

## Test coverage and limits

Flutter tests cover auth state/sign-in failure, route guards/back navigation, theme/config, typed row models, registration eligibility/models, academic summaries/professor compatibility, feed media/responsive layout, messaging layout, directory model, settings responsive layout, and shared typed records. Eight SQL suites cover audit regressions, hardening, guest access, contracts, profile/RBAC, RLS authorization, storage authorization, and storage hardening. There is no integration-test directory, no per-role screen-to-RPC suite, and no end-to-end flow for payment, library, exams, scholarships, TA/group management, office hours, notifications preferences, settings security, or session revocation.

This is a static audit. No build, app launch, Flutter test, SQL test, authentication test, or destructive operation was run as part of this census. The local Supabase CLI/PostgreSQL service was not available; connected project metadata was read-only. Therefore database test counts are not re-certified here.

## S1 implementation verification addendum — 2026-10-02

S1 work is present on `feat/s1-student-registration`, based on source `5ac43a9`; it adds one production screen and one route, for 59 production `*_screen.dart` files and 59 route declarations (the original inventory remains the baseline census). Runtime work on 2026-10-02 used CPH2239 with an isolated local-only package. The student registration journey, exact GPA 2.00 priority lock/auto-open, scoped Dean/HOD/Professor builder, visible conflict locking and two-client Realtime capacity update were exercised against local Supabase. S1 remains **INCOMPLETE** because the synchronized losing-client UI response to `SectionFull` was not verified. No S2 work has started. CPH2239 was disconnected at the final adb recheck, so the remaining UI race could not be repeated.

Final checks: Flutter 126/126, coverage 3,405/16,188 (21.0%), local pgTAP 339 tests across 9 files, database lint, Storage/Auth API suite, 12/12 local development accounts, 21 roles × 48 protected route checks with 30 permissions, deterministic last-seat concurrency (one success, one `SectionFull`, final 1/1), and Android Debug/Release APK/AAB, Web Release, Linux Debug/Release. The first manual client race targeted different sections and is not counted. No production DDL/DML was issued. A separate initial IDE launch briefly used remote `.env`; no credentials or write action were entered, but automatic restoration of a saved Auth session means a token refresh cannot be ruled out. All counted runtime evidence came from the verified local-only package. See `S1_STUDENT_REGISTRATION_COMPLETION.md` and `docs/evidence/s1-runtime/` for evidence and limitations.

The original screen classifications and callback census remain the baseline, not a full recensus. No other feature package is marked complete.

## Work package recommendations (not started)

Estimated complexity is relative to the inspected current code. Each package must add role-aware UI/API tests and RLS-backed integration coverage where applicable.

| ID | Scope | Dependencies | Main files | Tables/RPCs | Tests | Complexity |
|---|---|---|---|---|---|---|
| F0 | common completion foundation: contracts, errors, route and permission map, action audit instrumentation | none | auth, router, shared widgets, repositories | permissions, user_roles, role_permissions, profiles | route/authorization/repository integration matrix | LARGE |
| S1 | student course catalog, registration, schedule | F0 | academic/enrollment screens and repositories | courses, semesters, course_sections, schedules, student_course_registrations, registration_requests | student registration lifecycle + RLS | LARGE |
| S2 | grades, transcript, progress, action plans | F0,S1 | academic screens/repository/providers | grades, semester_gpa, action_plan_items; get_my_profile_private | student/advisor/professor access tests | LARGE |
| S3 | attendance and exam schedule | F0,S1 | attendance/exam screens, academic repository | attendance, exam_schedules | scoped read/write + role tests | MEDIUM |
| S4 | Digital ID and profile identity contract | F0 | digital ID/profile screens, auth provider | profiles, user_roles, profile_directory, get_my_profile_private | privacy and role rendering widget/integration tests | MEDIUM |
| P1 | professor dashboard and course roster | F0,S1 | professor dashboard/profile/repository | courses, enrollments, profiles, can_teach_course | professor-vs-lecturer/TA authorization tests | LARGE |
| P2 | grades, attendance, announcements, materials, office hours | P1,S2,S3 | professor profile/tools, upload dialog | grades, attendance, announcements, shared_files, office_hours, course_files; can_upload_storage_course_file | CRUD/storage RLS integration tests | VERY_LARGE |
| P3 | teaching assistants, groups, professor chat/posts | F0,P1 | manage_tas, manage_groups, professor_chat, messaging/feed | teaching_assistants, student_groups, group_members, conversations, messages, posts | each role and scope mutation end-to-end | LARGE |
| A1 | advisor assignment and student advising | F0 | advisor/dean assignment screens/repository | registration_requests, profiles, user_roles; assign_student_advisor, get_advisor_directory | advisor scope + assignment tests | LARGE |
| A2 | registrar workflow and invoice visibility | A1,F0 | registration/invoices/advisor screens | registration_requests, registration_request_courses, invoices | lifecycle/status transitions + RLS | LARGE |
| A3 | librarian workflows | F0 | new library UI/modules | library_items, library_borrows, library_reservations, library_reading_history | librarian/student policy suite | LARGE |
| L1 | rector/dean controls | F0 | control dashboard/leadership screens | colleges, departments, courses, schedules, announcements | one scope test per leadership role | LARGE |
| L2 | department head and assistant HOD scope | L1 | control/professor management UI | departments, courses, teaching_assistants | department boundary/RLS tests | LARGE |
| L3 | academic coordinator schedule/course coordination | L1 | control/schedule/course UI | courses, schedules, semesters | permission-specific tests | MEDIUM |
| L4 | leadership announcements and publication | L1 | announcement composer/list | announcements | create/edit/publish scoped tests | MEDIUM |
| L5 | leadership reporting and staff directory | L1 | institutional screens/directory | profile_directory, courses, departments, profiles | projection/privacy tests | MEDIUM |
| C1 | class representative tools | F0,S1 | new role screen/routes | groups, attendance, forums; course IDs | representative-vs-student mutation tests | MEDIUM |
| C2 | freshman onboarding and first registration | F0,S1 | onboarding/registration | profiles, colleges, departments, courses, student_registrations | onboarding to secure activation | MEDIUM |
| C3 | alumni services | F0 | new alumni/job/forum UI | jobs source (missing), forums, grades, shared_files | alumni RLS and missing contract tests | MEDIUM |
| U1 | shared settings, profile, notifications, devices/sessions | F0,S4 | settings/profile/security/sessions/notifications | profiles, user_preferences, notification_preferences, notifications, user_sessions; update_my_profile | preference, session revocation, profile privacy tests | LARGE |
| AC1 | parent/dependent relationship and parent portal | F0 | new parent UI | no verified link table; profiles/grades/attendance | relationship/RLS negative and positive tests | VERY_LARGE |
| AC2 | student affairs advisor case tools | A1,S2 | advisor UI | action_plan_items, grades, attendance, registration_requests | advisor-boundary tests | LARGE |
| AC3 | registrar lifecycle and approvals | A2 | registrar workspace | registration_requests, student_course_registrations | transaction/idempotence + RLS tests | LARGE |
| AC4 | recruiter/job listings | C3 | new recruiter screens | no verified jobs table/RPC | recruiter isolation + contract tests | LARGE |
| FN1 | finance, payment transaction lifecycle | F0,A2 | payment/invoice UI/repository | invoices, invoice_schedules, payment_transactions; enforce_payment_integrity | provider/webhook/idempotence and policy tests | VERY_LARGE |
| N1 | notifications, preferences, delivery/read status | U1 | notification provider/screen | notifications, notification_deliveries, notification_preferences | preference and delivery integration tests | MEDIUM |
| SEC1 | biometric/device security and session revocation | U1 | security/sessions/auth provider | user_sessions, auth sessions | revocation proves token invalidation + client tests | LARGE |
| SEC2 | RLS/RPC role matrix and schema drift reconciliation | F0 | migrations/test harness/docs | all protected relations, has_permission, get_my_role | full pgTAP matrix across 21 roles | VERY_LARGE |
| EXT1 | guest signup and access pending | F0 | guest registration/access pending | profiles, user_roles, role_permissions, handle_new_user | signup trigger, role activation and anon boundary | MEDIUM |
| EXT2 | external parent/recruiter relationship-backed access | AC1,AC4 | new external portals | relationship/job contracts absent | cross-tenant denial + valid linkage tests | VERY_LARGE |
| EXT3 | public institutional browse and rating feature decision | F0 | onboarding/institutional/rating screens | colleges, departments, profile_directory; rating storage missing | public route/data exposure and rating persistence tests | MEDIUM |
| OPS1 | migration history/schema drift reconciliation | SEC2 | migration metadata/docs/CI | live migration history | clean database replay + deployed schema comparison | LARGE |
| OPS2 | repeatable local/CI Supabase and test environment | OPS1 | CI/scripts/test fixtures | local Supabase schema | isolated migrations, seeded role fixtures, all SQL + integration tests | LARGE |
| Q1 | production screen/action inventory and no-op elimination | F0 | all 58 screen files | relevant contracts per control | widget action callback tests | LARGE |
| Q2 | role-specific navigation and deep-link restoration | F0 | router modules, route extras/screens | role grants, profile_directory | route matrix for 21 roles and cold deep links | MEDIUM |
| Q3 | accessibility, loading/error/empty states and visual regression | Q1,Q2 | screen/widget layers | none | widget semantics/golden/responsive tests | LARGE |

Packages are recommendations only; none was started by this audit.

## Final audit status

At completion of report generation, recheck `git status --short`. Only the four requested documentation files should be added. This audit is not a declaration that Horus features are complete: 58/58 screens remain without end-to-end verification, and critical backend domains have no functional UI.
