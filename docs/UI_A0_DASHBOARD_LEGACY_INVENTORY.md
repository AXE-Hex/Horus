# UI-A0 Dashboard and Legacy Function Inventory

Current dashboard routes are retained and documented as existing architecture. Future-domain column is a migration mapping only; nothing has been moved or removed.

## DashboardScreen — `/dashboard` — STUD-058

Purpose: student-oriented aggregated destination with digital identity card, academic grid, enrollment/finance grid, and utility row. Main data: auth profile, college name, academic summary GPA; title and labels are in `student_dashboard_screen.dart` and parts. Route guard admits any `grades.read`, `grades.manage`, or `students.progress.read`; individual card gates are separately checked by AuthState.

| Current function/action | Route/action | UI permission check | Data shown/used | Future domain |
|---|---|---|---|---|
| Digital ID summary card | tap → `/digital-id` with name, student ID, college, specialization, placeholder GPA/level | profiles.read on card control; route currently courses.enroll | full name, student ID, college name, department ID; academic summary GPA is loaded but route extra passes GPA `—`, level `—`; term and expiry display `—` | PROFILE_MORE |
| Transcript | `/transcript` | grades.read | transcript course/semester records | COURSES |
| Academic progress | `/progress` | grades.read | requirement completion and totals | COURSES |
| Degree action plan | `/action-plan` | grades.read | action plan/course progress | COURSES |
| Subject results | `/subject-result` | grades.read | grade/result analysis | COURSES |
| Daily schedule | `/schedule` | schedule.read | scheduled course sections by day | COURSES |
| Attendance | `/attendance` | attendance.read | attendance records and counts | COURSES |
| Exam schedule | `/exam-schedule` | schedule.read | semester exam schedule | COURSES |
| Course registration | `/registration` | courses.enroll | registration catalog/status | COURSES |
| Invoices | `/invoices` | grades.read at dashboard card; target route requires finance.read | invoice list/summary | UNIVERSITY |
| Payment | `/payment` | courses.enroll at dashboard card; target route requires finance.read | invoice summary/payment options | UNIVERSITY |
| Tutorials | `/tutorials` | no card-level permission argument; route requires profiles.read | tutorial contents | SHARED |
| Security | `/biometrics` | profiles.read at card; route requires profiles.self_edit | security/session option links | PROFILE_MORE |
| Notifications | `/notifications` | notifications.read | user notifications | PROFILE_MORE |
| Forums | `/forums` | forums.access | forum member/thread summaries | FEED |
| Support | `/support` | support.submit | support channels | UNIVERSITY |

Evidence: `student_dashboard_academic_sections.dart`, `student_dashboard_action_sections.dart`, `student_dashboard_list_sections.dart`, `student_dashboard_id_section.dart`; route gate in `route_guard.dart`. UI and target route permission mismatches are preserved as findings, not corrected.

## ProfessorDashboardScreen — `/professor-dashboard` — ACAD-011

Purpose: professor summary plus course/group, announcements, quick action and management panels. Route builder accepts optional `ProfessorProfile` extra; screen itself loads `professorProfileProvider`; when null it renders no-data state. Header/profile fields derive from ProfessorProfile.

| Current function/action | Control/target | Permission/source gate | Data | Future domain |
|---|---|---|---|---|
| View professor identity/profile header | `_ImmersiveHeader`; no route | courses.manage OR grades.manage route | professor identity and profile | PROFILE_MORE |
| View stats | Bento cards | same route gate | group student total, rating, TA count, office-hour count/sessions this week | COURSES |
| View urgent announcements | announcement list; header “view all” empty callback | none shown on screen section | profile.announcements | UNIVERSITY |
| Manage/view student groups | header pushes `/manage-groups` with profile extra | route groups.manage; parent route only courses.manage OR grades.manage | group name, student count and group details | COURSES |
| Urgent News quick action | empty `onTap: () {}` | none | no backend call in callback | UNIVERSITY |
| Upload files | opens CourseFileUploadDialog | dialog has own source path; capability not checked at tap here | course file selection/upload | COURSES |
| Messages | pushes `/professor-chat` with profile extra | route forums.access | TA team conversation | MESSAGES |
| Registration requests | conditionally shown when `auth.hasPermission(adviseStudents)`; pushes `/advisor-approval` | students.advise + registration.review route uses any-of | pending request count provider | UNIVERSITY |
| Advisor assignment | conditionally shown when `auth.hasPermission(assignAdvisors)`; pushes `/dean-assignment` | students.assign_advisor route | unassigned student count scoped to auth college ID | UNIVERSITY |
| Manage TAs | pushes `/manage-tas` with profile extra | teaching_assistants.manage route | assigned TA list count | COURSES |
| Shared files | empty `onTap: () {}` | none | profile.sharedFiles count displayed; action has no callback behavior | COURSES |

Evidence: `professor_dashboard_screen.dart`, `professor_dashboard_header.dart`, `professor_dashboard_groups.dart`, `professor_dashboard_announcements.dart`, `professor_dashboard_actions.dart`, `professor_dashboard_management.dart`, and `professor_repository.dart`. Permission and route-gate differences are recorded as implemented.

## ControlDashboardScreen — `/control` — HOME-029

Purpose: capability-filtered shortcuts. Data: signed-in profile fullName and display role names plus localized title/subtitle. Action targets from source tuple list; each target is filtered by `canAccessRouteForState` before display. Settings appbar action is separately exposed.

| Current function/action | Target | UI capability filter | Future domain |
|---|---|---|---|
| /dean-assignment | students.assign_advisor | UNIVERSITY |
| /advisor-approval | registration.review OR students.advise | UNIVERSITY |
| /registration | courses.enroll OR registration.manage | COURSES |
| /courses | courses.enroll OR courses.manage | COURSES |
| /schedule-builder | schedules.manage | COURSES |
| /professor-dashboard | grades.manage OR courses.manage | COURSES + UNIVERSITY |
| /attendance | attendance.read OR attendance.manage | COURSES |
| /invoices | finance.read | UNIVERSITY |
| /home | profiles.read | PROFILE_MORE |
| /settings appbar | profiles.self_edit route | PROFILE_MORE |

Evidence: `control_dashboard_screen.dart:15-86`; route guard capability map. Dashboard shortcut labels sometimes refer to an aggregate destination, but the route path and any-of capability filter are explicit.

## Completeness note

Dashboard unique function mapping is source-based. A future dashboard removal must migrate all rows above, including no-op affordances as unresolved user expectations; this audit does not authorize removal.
