# Action Completion Matrix

This is the baseline static action trace for the original 58 production screens. Source scan found 271 callback bindings and 10 direct empty callbacks at census time. S1 adds a schedule builder and replaces the registration flow; therefore the original callback total is not a current full-repository recensus. The S1 controls and current local test evidence are separately recorded below. No phone UI actions were exercised.

| Screen | Action/control | Code path | Backend | Authorization | Test | Status |
|---|---|---|---|---|---|---|
| academic_progress_screen | open progress, refresh/read academic summary | screen → AcademicRepository/providers | grades, enrollments/course registrations | route grades.read or students.progress.read; row RLS | academic_summary_test | PARTIAL/UNTESTED |
| action_plan_screen | load/update plan item | screen → AcademicRepository | action_plan_items | grades.read and advisor/student scope RLS | none end-to-end | PARTIAL |
| attendance_screen | read/record attendance, select course/session | screen → providers/AcademicRepository | attendance, courses | attendance.read/manage + course scope RLS | no UI mutation test | PARTIAL |
| courses_screen | browse/search catalog, open course action | screen → catalog provider/AcademicRepository | courses, semesters | courses.enroll/manage; can_browse_course_catalog/can_manage_course | academic compatibility only | PARTIAL |
| daily_schedule_screen | load schedule/select day | screen → AcademicRepository | schedules, student_course_registrations | schedule.read/schedules.manage and scope RLS | no integration | PARTIAL |
| exam_schedule_screen | view/filter exam timetable | screen → AcademicRepository | exam_schedules | schedule.read/schedules.manage | no integration | PARTIAL; online exam controls absent |
| grades_screen | view grades/select course | screen → AcademicRepository | grades | grades.read/manage and scoped RLS | academic summary only | PARTIAL |
| manage_groups_screen | create/edit groups, add/remove members, tap group | screen → ProfessorRepository | student_groups, group_members, profile_directory | groups.manage and course scope | none | PARTIAL; `manage_groups_screen.dart:295` tap currently no-op |
| manage_tas_screen | assign/remove TA | screen → ProfessorRepository | teaching_assistants, profile_directory | teaching_assistants.manage and scoped RLS | none | PARTIAL; route requires profile extra |
| professor_chat_screen | compose/send message | screen callback → no repository invocation | conversations/messages tables exist | forums.access route + membership RLS | no send-flow test | DEAD_ACTION/BROKEN (`onPressed` empty at :187) |
| professor_dashboard_screen | open dashboard actions/destinations | screen → ProfessorRepository / router | course and professor-scoped tables | route grades.manage OR courses.manage | compatibility only | DEAD_ACTION/PARTIAL (empty tap :58) |
| professor_profile_screen | edit profile, view announcements/groups/files/office hours, upload/download | screen → ProfessorRepository + upload dialog | professor_details, announcements, student_groups, shared_files, office_hours, course_files storage | role permission + course/storage policies | repository compatibility, SQL storage tests | PARTIAL; route requires extra; office-hour workflow incomplete |
| specialization_projects_screen | open project/action | screen → InstitutionalRepository | department_projects | courses.enroll/manage + department scope | none | DEAD_ACTION (empty button :227) |
| subject_results_screen | view subject result | screen → AcademicRepository | grades | grades.read + scoped RLS | none | PARTIAL |
| transcript_screen | view transcript/published grades | screen → AcademicRepository | grades | grades.read + scoped RLS | none | PARTIAL |
| access_pending_screen | sign out/retry or return | screen → AuthController/router | Supabase Auth; role/profile lookup | authenticated special route | auth/router unit tests | PARTIAL |
| forgot_password_screen | submit reset request | screen → AuthController/Supabase Auth | Supabase Auth reset email | public auth endpoint | no end-to-end mail test | UNTESTED |
| guest_registration_screen | validate and create account | screen → AuthController → Supabase Auth | auth.users; handle_new_user trigger; profiles/user_roles | anon signup contract, guest least privilege | auth unit tests only | PARTIAL |
| login_screen | validate, sign in, navigate; open reset | screen → AuthController → Supabase Auth + profile/role reads | auth, profiles, get_my_profile_private, user_roles, role_permissions | current secure Supabase auth + active-role guard | login_screen/sign-in tests | PARTIAL; no live account test in this audit |
| college_portal_screen | open college links/departments | screen → InstitutionalRepository | colleges, departments | profiles.read; query RLS | none | PARTIAL; extra required |
| advisor_approval_screen | approve/reject registration requests | screen → AdvisorRepository | registration_requests + RPC/review operations | registration.review/students.advise + can_review_student | registration model tests only | PARTIAL; result/error transaction not integration-tested |
| dean_advisor_assignment_screen | assign advisor | screen → AdvisorRepository → assign_student_advisor | profiles/user_roles + RPC | students.assign_advisor; RPC validates scope | none | PARTIAL |
| invoices_screen | view invoice details/status | screen → Invoice provider/EnrollmentRepository | invoices, enrollments | finance.read and owner/reviewer RLS | invoice model test | PARTIAL |
| payment_screen | select/submit payment | UI present; no matching payment transaction repository flow found | payment_transactions exists; enforce_payment_integrity exists | finance.read route insufficient to establish payment mutation contract | none | UI_ONLY; payment action has no verified payment processor/transaction boundary |
| registration_screen | load catalog/status, select eligible courses and one global group/section, preview timetable/capacity, review, confirm | screen → RegistrationRepository → `get_my_registration_status`, `get_registration_catalog`, `get_registration_groups`, `get_registration_timetable`, `confirm_student_registration` | courses, prerequisites, semester_gpa snapshot, windows, groups/sections, schedules, student_registrations, student_course_registrations | route capability + database owner checks, RLS, server-time/GPA/prerequisite/capacity/cohort validations in atomic RPC; registration is locked after success | 7 domain rule tests; local 339 pgTAP; CPH2239 catalog/priority/confirmation; two-client Realtime; typed SectionFull mapper test | PARTIAL; synchronized losing-client UI response remains unverified |
| schedule_builder_screen | configure group/sections/capacity; set GPA bands and publish snapshot; set scoped registration window; select server-previewed slot; save/delete schedule | screen → RegistrationRepository → `create_registration_group`, `set_registration_group_capacity`, `set_registration_priority_bands`, `publish_registration_priority_snapshot`, `save_registration_window`, `preview_schedule_time_slots`, `save_schedule_slot`, `delete_schedule_slot` | registration groups/sections/bands/snapshots/windows; courses, semesters, schedules, TAs | database RPC checks Dean college, Department Head department, Professor assigned-course scope; all conflict/capacity validation is server-side | local pgTAP scope/policy/conflict tests; route/navigation/layout tests; CPH2239 Dean/HOD/Professor builder walkthrough | PARTIAL; standalone group-only conflict was not separately staged visually |
| create_post_screen | compose, attach media, publish | screen → feed provider/PostRepository | posts, post_media storage | posts.create, author/policy checks | media path test | PARTIAL |
| feed_screen | refresh, create post, like/comment/share/profile/filter | screen → FeedProvider/PostRepository | posts, post_likes, post_comments, post_media | route permission; RLS and storage policies | responsive/media tests only | BROKEN/PARTIAL; empty controls :199 and :209 |
| control_dashboard_screen | open role cards/management destinations | screen → router and repositories | institutional/academic tables | route guard per destination; server RLS | none | PARTIAL; mixed role card visibility needs matrix tests |
| home_screen | navigate to modules/ID/profile/feed/settings | screen → router | no direct backend for navigation; auth profile data | profiles.read and destination-specific route guards | widget-level layout only | PARTIAL; destinations can be unavailable for particular grants |
| conversation_list_screen | list/open/create conversation | screen → ConversationProvider/Repository | conversations, conversation_members | forums.access + membership/creator RLS | responsive layout only | PARTIAL; create semantics not proven |
| conversation_thread_screen | load/send/reply/react to message | screen → ConversationRepository | messages, message_reactions, conversation_members | membership RLS, message identity/reply checks | layout only | PARTIAL; live send/react flow untested |
| academic_staff_screen | select staff/detail | screen → InstitutionalRepository/profile directory | profile_directory, professor_details | profiles.read; view predicate | directory model only | PARTIAL; extra required |
| college_departments_screen | open department | screen → InstitutionalRepository | departments | profiles.read + college scope | none | PARTIAL; extra required; tap navigates with in-memory state |
| college_details_screen | open college/departments | screen → InstitutionalRepository/static college detail | colleges/departments | profiles.read | none | PARTIAL; extra required |
| colleges_screen | browse/select college | screen → OnboardingRepository | colleges | profiles.read route + RLS | none | PARTIAL; onboarding-named route protected |
| department_detail_screen | view projects/staff | screen → InstitutionalRepository | departments, department_projects, profile directory | profiles.read; projection policies | none | PARTIAL; extra required |
| language_screen | choose app language | local state/provider | device/local preferences | public | device_locale_test | UI_ONLY (local setting path) |
| staff_rating_detail_screen | view staff and launch rating | route state/navigation | profile directory; durable rating contract not found | ratings.submit or grades.read | none | PARTIAL/UI_ONLY; extra required and backend gap |
| style_screen | select style | local style provider | local preferences | public | theme/style tests | UI_ONLY |
| submit_rating_screen | submit rating | screen state; no rating repository/RPC/table found | no verified persistence contract | route accepts ratings.submit OR grades.read; DB has no confirmed permission/table | none | UI_ONLY/DEAD_ACTION risk; extra required |
| theme_screen | select theme | local theme provider | local preferences | public | theme_provider_test | UI_ONLY |
| about_screen | read content/open links | static content | none | profiles.read | none | UI_ONLY |
| change_password_screen | submit new password | screen → AuthController/Supabase Auth | Supabase Auth | authenticated self session | none end-to-end | PARTIAL |
| privacy_policy_screen | view policy | static content | none | profiles.read | none | UI_ONLY |
| profile_screen | edit fields/avatar/save | screen → profile sections → update_my_profile + Storage | profiles, avatars, private profile RPC | profiles.self_edit; storage bucket policy | model/layout only | PARTIAL; upload uses public avatar URL, storage write policy must be evaluated with current bucket config |
| settings_screen | navigate settings, preferences, logout | screen sections/dialogs → local providers/AuthController | user_preferences (where persisted) and Supabase Auth | profiles.self_edit | responsive test | PARTIAL; each preference persistence not verified |
| forums_screen | tap forum/open/create post | screen; row tap no-op | forums/forum_posts exist; SharedRepository read path | forums.access + forum policies | none | DEAD_ACTION/BROKEN (`onTap` empty :90) |
| notifications_screen | mark one/all read | screen → NotificationController → SharedRepository | notifications | notifications.read + owner RLS | typed model only | PARTIAL; `addNotification` local-only, preference management absent |
| placeholder_screen | none | static reusable widget | none | none | widget smoke only | PLACEHOLDER |
| security_screen | enable/disable biometric toggle | local platform/provider; server-authoritative device factor not found | user_sessions/auth state only | route profiles.self_edit; not a server-side auth factor | none | PARTIAL; toggle does not prove biometric gating of protected operations |
| sessions_screen | list/revoke session | screen → SharedRepository | user_sessions | owner/self session RLS | none | PARTIAL; DB row deletion is not proof Supabase refresh/access token revocation |
| support_screen | compose/submit support ticket | screen/local form; no confirmed repository/RPC/table for support tickets | no confirmed persistence relation/function | support.submit route permission | none | UI_ONLY |
| transition_screen | continue delayed navigation | screen → router | none | public | none | UI_ONLY |
| tutorials_screen | browse help content | static/tutorial presentation | none | profiles.read | none | UI_ONLY |
| splash_screen | initialize auth and route | screen → AuthController/router | Supabase Auth/profile/roles | public splash then guarded destination | startup identity/router tests | PARTIAL |
| digital_id_screen | display/share/download student ID | screen + ID theme repository | profile identity + local theme config; no dedicated ID RPC/table found | courses.enroll route; profile scope policies | none end-to-end | PARTIAL; alumni/external roles lack access; output/share validation untested |
| student_dashboard_screen | navigate/read summary and academic cards | screen → academic providers/repository | grades, enrollments, schedules, attendance | route grants grades.read/manage or progress; per-table RLS | academic summary test | PARTIAL |
| welcome_screen | choose sign-in/guest/onboarding path | screen → router/local state | Supabase Auth only after signup/login | public routes then destination guards | widget smoke only | UI_ONLY |

## Empty callbacks confirmed in source

| File and line | Visible action family | Result |
|---|---|---|
| `lib/features/academic/presentation/screens/professor_dashboard_management.dart:65` | management row tap | empty callback |
| `lib/features/academic/presentation/screens/professor_dashboard_screen.dart:58` | dashboard card tap | empty callback |
| `lib/features/academic/presentation/screens/professor_dashboard_actions.dart:30` | action card tap | empty callback |
| `lib/features/academic/presentation/screens/specialization_projects_screen.dart:227` | project action | empty callback |
| `lib/features/academic/presentation/screens/professor_chat_screen.dart:187` | send message | empty callback; no repository send |
| `lib/features/feed/presentation/screens/feed_screen.dart:199,209` | toolbar actions | empty callbacks |
| `lib/features/feed/presentation/screens/feed_post_card.dart:219,374` | post-card action/avatar/profile navigation | empty callbacks |
| `lib/features/shared/presentation/screens/forums_screen.dart:90` | forum row tap | empty callback |

The above are 10 callback locations when the paired lines are counted separately, across 8 files. Other callback bindings may be navigation-only, local-state, or meaningful backend operations; compile success does not establish they work.

## Shared backend trace and authorization findings

- Auth: login/signup/reset flow calls Supabase Auth; current identity reads `profiles`, `get_my_profile_private`, `user_roles`, `role_definitions`, `role_permissions`. Auth state requires authenticated, matching profile ID, active/non-banned profile, and assigned roles. Guest signup is backed by trigger assigning minimal role. Tests cover controller failure/guard behavior, not deployed auth end-to-end.
- Posts: `PostRepository` reads/writes `posts`, `post_likes`, `post_comments`, and `post_media` object storage. SQL policies guard rows; media bucket is private and signed URLs are used. UI no-op controls are outside that functional path.
- Academic: `AcademicRepository` reads/writes courses/grades/schedules/exam_schedules/attendance/action plans and registered course data. Mutations use direct PostgREST where present; RLS and permission/scope helpers are essential. No UI-to-live-RLS integration tests exist.
- Professor: `ProfessorRepository` reads professor details, profiles/directory, departments, TAs, groups, announcements, shared files, office hours; writes TA/group/metadata/file operations. `course_files` is private; database `shared_files` path checks and storage policies protect course scope. CRUD completeness is not established for every displayed section.
- S1 registration: catalog and preview reads use typed repository methods; final confirmation calls `confirm_student_registration` only. The new RPC is atomic and rechecks authoritative values. The S1 local pgTAP suite and concurrency harness exercise database authorization/transaction behavior, but Flutter does not yet have a full backend-driven registration widget journey test. Advisor approval remains a separate, out-of-scope workflow.
- Messaging: conversation repository accesses conversations/members/messages; database functions/policies enforce active member, message identity, and reply scope. UI flow tests are absent.
- Shared: notification/session/file/forum repository touches notifications, announcements, forums/forum_posts, user_sessions, shared_files. A session row deletion is distinct from token invalidation. Forum read path exists, but the visible tap callback does not navigate.

`ACTION_COMPLETION_MATRIX` is a source-level action census. Runtime action success, server error presentation, retry behavior, and RLS rejection UX remain unverified unless covered by the unit/model tests above.
