# Role Completion Matrix

Roles and permission grants are taken from the `UserRole` enum and read-only live `role_definitions` / `role_permissions` metadata. UI status is evidence-based static classification; `PARTIAL` or `UNTESTED` does not claim runtime success. `route permissions` means client route guard only. Database RLS/RPC is authoritative.

Legend for status: `PARTIAL` a real path exists but end-to-end proof or material capability is missing; `UI_ONLY` presentation without verified durable backend; `MISSING` no role-specific UI; `UNTESTED` no role-specific integration test. Shared features are listed per role without collapsing role differences.

## Live grant snapshot

| Role | Live permissions |
|---|---|
| rector | announcements.create, colleges.manage, courses.manage, departments.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, registration.review, schedules.manage, students.advise, students.assign_advisor |
| dean | announcements.create, courses.manage, departments.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, registration.review, schedules.manage, students.advise, students.assign_advisor |
| department_head | announcements.create, courses.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, registration.review, schedules.manage, teaching_assistants.manage |
| assistant_hod | announcements.create, courses.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, registration.review, schedules.manage, teaching_assistants.manage |
| academic_coordinator | announcements.create, courses.manage, notifications.read, posts.create, profiles.read, profiles.self_edit, schedules.manage |
| professor | announcements.create, attendance.manage, forums.access, grades.manage, groups.manage, materials.upload, notifications.read, posts.create, profiles.read, profiles.self_edit, support.submit, teaching_assistants.manage |
| lecturer | announcements.create, attendance.manage, forums.access, grades.manage, materials.upload, notifications.read, posts.create, profiles.read, profiles.self_edit, support.submit |
| teaching_assistant | attendance.manage, forums.access, materials.upload, notifications.read, profiles.read, profiles.self_edit, support.submit |
| registrar_officer | notifications.read, profiles.read, profiles.self_edit, registration.manage, registration.review, support.submit |
| academic_advisor | attendance.read, grades.read, notifications.read, profiles.read, profiles.self_edit, schedule.read, students.advise, support.submit |
| librarian | library.manage, notifications.read, profiles.read, profiles.self_edit, support.submit |
| freshman | attendance.read, courses.enroll, finance.read, grades.read, materials.read, notifications.read, profiles.read, profiles.self_edit, schedule.read, support.submit |
| regular_student | attendance.read, courses.enroll, finance.read, forums.access, grades.read, materials.read, notifications.read, profiles.read, profiles.self_edit, ratings.submit, schedule.read, support.submit |
| student | attendance.read, courses.enroll, finance.read, grades.read, materials.read, notifications.read, profiles.read, profiles.self_edit, schedule.read, support.submit |
| class_representative | attendance.read, courses.enroll, finance.read, forums.access, grades.read, materials.read, notifications.read, posts.create, profiles.read, profiles.self_edit, ratings.submit, schedule.read, support.submit |
| alumni | forums.access, grades.read, jobs.read, materials.read, notifications.read, profiles.read, profiles.self_edit |
| dorm_supervisor | notifications.read, profiles.self_edit, support.submit |
| security_officer | notifications.read, support.submit |
| guest | none |
| parent | notifications.read |
| recruiter | jobs.read |

## Per-role completion findings

| Role | Feature | UI | Logic | DB | RLS | Test | Status | Blocker |
|---|---|---|---|---|---|---|---|---|
| dean | registration calendar and schedule builder | `/schedule-builder` | RegistrationRepository scoped management RPCs | registration_windows, registration_groups/sections, schedules, priority bands/snapshots | RPC enforces college scope | local pgTAP scope/conflict tests; CPH2239 course-scope and conflict UI walkthrough | PARTIAL | full leadership workflow not exhaustively exercised |
| department_head | registration calendar and schedule builder | `/schedule-builder` | same scoped management RPCs | registration_windows, groups/sections, schedules | RPC enforces department scope | local pgTAP scope/conflict tests; CPH2239 course-scope UI walkthrough | PARTIAL | full department workflow not exhaustively exercised |
| professor | assigned-course schedule builder | `/schedule-builder` | same RPCs; course assignment checked server-side | schedules, course_sections, course_sub_sections, TAs | RPC requires actual course assignment | assigned/unassigned SQL tests; CPH2239 assigned-course list walkthrough | PARTIAL | full professor tools are outside S1 |
| regular_student | catalog, priority, cohort selection, registration | `/registration` | RegistrationRepository status/catalog/confirm path | courses, course_prerequisites, GPA snapshots, groups/sections, schedules, registrations | RLS + atomic `confirm_student_registration` RPC | local pgTAP; 7 rules tests; phone catalog/priority/confirmation; realtime two-client update | PARTIAL | synchronized losing-client SectionFull UI result remains unverified |
| freshman | catalog, priority, cohort selection, registration | `/registration` | shared student contract; freshman role remains distinct | same registration objects | same student RPC policy | local SQL role boundary, no screen journey | PARTIAL | no full widget/backend/device journey |
| student | catalog, priority, cohort selection, registration | `/registration` | shared student contract; role remains distinct | same registration objects | active student/RLS checks | local SQL role boundary, no screen journey | PARTIAL | no full widget/backend/device journey |
| class_representative | student registration | `/registration` | no elevated registration authority | same student registration objects | RPC derives caller identity; no representative override | local SQL self/foreign user tests | PARTIAL | same student UX remains unverified; representative-specific features are outside S1 |
| alumni | student registration | no route access via course-enrollment capability | no registration authority granted | none exposed through S1 | route/RLS deny | role-route verifier; local role checks | NOT IN S1 | alumni registration eligibility is not established by current product contract |
| rector | institutional controls | shared `/control` | mixed dashboard | colleges/departments/courses/schedules | live RLS + permission helpers | SQL security suites only | PARTIAL | no rector-specific views/workflow tests |
| rector | approvals/advising | shared advisor/dean screens | advisor repository/RPCs | registration_requests; assign_student_advisor | scoped review helpers | no workflow integration | PARTIAL | distinct rector operating flow not established |
| dean | academic controls | shared `/control` | mixed dashboard | departments/courses/schedules | permission/scope helpers | SQL security suites only | PARTIAL | no dean-specific route/behavior |
| dean | advisor assignment | `/dean-assignment` | advisor repository | user_roles/profiles; assign_student_advisor | assignment policy/RPC | none | PARTIAL | route requires permission but no role-specific test |
| department_head | department management | shared `/control`, professor tools | shared controllers | departments/courses/TAs | department scoped RLS | none role-specific | PARTIAL | no department-head shell; group permission absent |
| assistant_hod | department support | shared `/control`, professor tools | shared controllers | departments/courses/TAs | department scoped RLS | none role-specific | PARTIAL | no distinct assistant scope UI or test |
| academic_coordinator | schedules/courses | shared control/courses/schedule | academic repositories | courses/schedules | role + scope policies | none | PARTIAL | dashboard and coordinator workflow not role-specific |
| professor | teaching and grading | professor dashboard/profile, grades, attendance | Academic/ProfessorRepository | courses, enrollments, grades, attendance, announcements, shared_files, groups, TAs, office_hours | scoped RLS/helpers + private course_files | compatibility only | PARTIAL | no end-to-end professor workflow; no-op controls; extras required |
| lecturer | teaching and grading | shared professor dashboard, grades, attendance | shared repositories | same teaching tables | scoped RLS/helpers | no role-matrix integration | PARTIAL | shares professor route, lacks groups.manage and teaching_assistants.manage |
| teaching_assistant | attendance/materials/chat | attendance, profile/chat, forums | academic/messaging repos | attendance, shared_files, messages | scoped RLS/storage | layout/model only | PARTIAL | no TA-specific landing screen; cannot enter professor dashboard |
| registrar_officer | registration review | registration/advisor UI | enrollment/advisor repositories | registration_requests, student_course_registrations | review helpers and RLS | registration models/eligibility | PARTIAL | full registrar queue/status lifecycle untested |
| academic_advisor | student advising | advisor approval, grades/progress | advisor/academic repositories | registration_requests, grades, attendance, action_plan_items | can_review_student/advisor scope | academic summary only | PARTIAL | assignment-based scope and workflow need integration proof |
| librarian | library service | no library screen/route | no library repository found | library_items/borrows/reservations/history | RLS enabled | no tests | MISSING | backend has no Flutter workflow |
| freshman | onboarding/course start | public onboarding plus course/dashboard pages | onboarding/registration repositories | colleges, departments, courses, registrations | courses.enroll + RLS | models/eligibility | PARTIAL | freshman-specific state progression absent; no complete enrollment test |
| regular_student | academics/feed | home, dashboard, academic, feed | academic/feed repositories | grades, courses, attendance, posts | owner/course RLS | model/responsive tests | PARTIAL | no full student journey test |
| student | academics | home/dashboard/academic | academic repositories | grades, course registrations, schedules | owner/course RLS | academic summaries only | PARTIAL | no separate student-vs-freshman behavior; lacks forums/ratings grants |
| class_representative | representative activities | no dedicated screen; shared student/feed/forums | shared repositories | groups/attendance/forums/posts | student and course policies | none role-specific | MISSING/PARTIAL | role grants exceed/ differ from exposed UI; no representative tools |
| alumni | alumni/community/jobs | shared feed/forums/grades; no jobs UI | shared repositories | grades/forums/files; jobs contract absent | grants exist for jobs.read | no alumni tests | PARTIAL | job board has no UI or confirmed backing table |
| dorm_supervisor | dorm operations | no role-specific screen | no relevant repository | no dorm tables found | limited profile/session policies | none | MISSING | role has no operational domain UI/backend |
| security_officer | safety operations | no role-specific screen | no relevant repository | no security incident domain found | limited notifications/support | none | MISSING | no incident workflow; only notifications/support grants |
| guest | public entry/access pending | welcome, guest registration, access pending | Supabase Auth + auth state | profiles/user_roles/role_permissions | guest has no app permission; trigger assigns role | auth unit tests, no signup integration | PARTIAL | activation path and guest restrictions need integration verification |
| parent | dependent view | no parent portal | none | no verified parent-student relation; no data workflow | live role has notifications.read only | none | MISSING | relationship model and safely scoped UI absent |
| recruiter | jobs | no recruiter screen/route | none | no jobs relation/API found | jobs.read grant only | none | MISSING | permission is granted without discoverable job backend/UI |

## Role-group specific notes

### Students

- **Regular Student:** the broadest tested-looking student grants include forums and ratings; no durable ratings backend was found. UI exists for shared academics/feed, but no test drives role-to-screen-to-RLS behavior.
- **Freshman:** has course enrollment and finance/academic read permissions but not forum access or ratings. Onboarding uses public setup pages plus protected college selection; no verified freshman activation state machine.
- **Class Representative:** has additional `posts.create` and `forums.access` but no dedicated dashboard/tooling. Feed/forum actions include no-op taps.
- **Alumni:** has `jobs.read`, but there is no jobs screen or confirmed jobs table/function. Alumni cannot use digital ID because `/digital-id` requires courses.enroll.

### Teaching staff

- **Professor:** detailed dedicated audit is in `COMPLETION_MASTER_AUDIT.md`. Only professor among teaching roles has `groups.manage` and `teaching_assistants.manage`.
- **Lecturer:** can manage grades/attendance, post announcements, upload materials, and access forums, but cannot use groups or TA management routes.
- **Teaching Assistant:** attendance management/material upload/forum access, but no grade management. Dashboard and management routes are inaccessible by live grants; no dedicated TA home.

### Student affairs

- **Academic Advisor:** role can advise assigned students and read scoped academic data; advisor relationship is essential to server-side access.
- **Registrar Officer:** registration.manage/review but no courses.manage; no separately routed registrar console.
- **Librarian:** library.manage is present in DB; no Flutter library screens/repository.

### Academic leadership

- **Rector:** unique colleges.manage. Shared control panel does not establish a complete rector workflow.
- **Dean:** no colleges.manage, but courses/departments/schedules and student review/advisor permissions.
- **Department Head:** can manage TA assignments but has no groups.manage permission.
- **Assistant HOD:** same live permission set as department head; no separate implementation semantics.
- **Academic Coordinator:** course/schedule management, but no registration review or advising permission.

### Facilities, external roles

- **Dorm Supervisor** and **Security Officer** have no corresponding feature tables/screens. Their current permissions are narrow and do not imply implemented operations.
- **Guest** is an auth role without app data permissions. **Parent** lacks verified student-link access and only has notifications.read. **Recruiter** has jobs.read but no job listing contract/UI.

## Live DB vs checked-in permission differences

The live snapshot differs from initial repository role seeding in material places: guest's profile read grant was removed by guest hardening (expected); parent academic/profile grants were removed where no verified dependent relationship exists (security-positive, but parent UX is missing); librarian's materials.upload and dorm/security profiles.read grants from the seed are absent live. Treat live role assignments as current behavior and reconcile seed migrations separately under a future reviewed work package. No migration was changed during this audit.
