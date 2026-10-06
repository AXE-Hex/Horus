# Horus Project Goals — Canonical Reference

This file is the source of truth for product goals agreed during the implementation audit.
It should be updated after each screen/module review.

## Status legend
- ✅ Achieved
- 🟡 Partially achieved / needs improvement
- 🔴 Not achieved yet

---

## 1. Home + Social Feed

### Product goal
Make the Home experience the university social hub, with a Facebook-like feed adapted to Horus University.

### Agreed capabilities
- Display a live university feed on Home.
- Create posts.
- Support text and media posts.
- Show author identity and role.
- Comments.
- Replies to comments.
- Likes.
- Multiple reactions such as heart/other reactions.
- Share/repost.
- Edit and delete own posts.
- Feed scoped by appropriate university/college/department visibility where applicable.
- Notifications entry point.
- Profile entry point.
- Quick access from Home to important academic services based on permissions.
- Responsive experience across mobile, tablet, and desktop.

### Current implementation observed
- `HomeScreen` currently renders `FeedScreen`.
- Feed loading, refresh, empty state, error state, and skeleton loading are implemented.
- Posts are loaded through `feedProvider` -> `PostRepository`.
- Quick post entry exists for users with post permission.
- Create post flow exists.
- Text/media/link presentation exists in the feed code.
- Likes are implemented with optimistic UI update and rollback on failure.
- Comments are implemented.
- Comment submission refreshes comments and feed state.
- Edit post is implemented.
- Delete post is implemented.
- Author role presentation exists.
- Responsive right-side context panel exists on wider screens.
- Permission-aware shortcuts exist for schedule, grades, registration, notifications, profile, settings, attendance, exams, support, forums, dashboards, and other routes.

### Still missing / incomplete
- Multiple reactions beyond Like are not part of the current implemented interaction flow.
- Share/repost is not implemented as a complete feature.
- Realtime feed updates are not yet confirmed as part of the client flow.
- Comment/reply depth and interaction workflow still need full verification.
- Search/filter/sort/discovery behavior for the feed still needs review.
- Official/verified post identity must be backed by a trusted data contract; it should not be invented in UI.
- Final responsive and screenshot QA is still pending.

### Current status
🟡 Partially achieved / needs improvement

---

## 2. College Portal / University Portfolio

### Product goal
Provide a complete institutional portfolio for each college so students can understand the college, leadership, departments, staff, scale, achievements, and other official information from one trusted place.

### Agreed capabilities
- College identity and overview.
- Founding/establishment information.
- Origins/history.
- Vision and mission.
- Strategic goals.
- Dean and college leadership.
- Academic staff and teaching assistants.
- Scientific/academic departments.
- Head of department information.
- Student and staff counts.
- College achievements.
- Research/publication information where a trusted source exists.
- Department details and navigation.
- Dynamic data backed by the university database rather than duplicated static content.
- Arabic and English presentation.

### Current implementation observed
- `CollegePortalScreen` exists as a dedicated college portfolio page.
- The page contains overview, statistics, about, dean, staff, and departments sections.
- Student, faculty, and teaching-assistant counts are read dynamically from `profile_directory` through `collegeRealTimeStatsProvider`.
- Dean and college staff are loaded dynamically from the profile directory.
- Staff identity includes name, avatar, and role data when available.
- Arabic/English college content is supported.
- College origins, vision, mission, and strategic goals are displayed.
- College establishment data is displayed.
- A department-detail flow exists elsewhere in the application and can show department description, head of department, office/building/floor information, and rating data where available.
- The institutional repository already supports database-backed colleges and departments through the `colleges` and `departments` tables.
- The repository also supports `department_projects`.

### Current data architecture
- **Dynamic/backend-backed:** college people counts, dean, staff directory, institutional college records, institutional department records.
- **Static/local in the current College Portal flow:** college name/catalog selection object, establishment value used by this screen, origins, vision, mission, strategic goals, and department-name list from `colleges_data.dart`.
- This means the current College Portal is a hybrid of authoritative backend data and duplicated static catalog data.

### Still missing / incomplete
- The College Portal does not yet use one canonical database-backed college model for all portfolio information.
- About/history/vision/mission/goals remain static instead of being managed centrally in the database/CMS layer.
- The department list inside the current College Portal is static and is not the same dynamic department-detail workflow used elsewhere.
- Department rows in the current portal are presented visually but do not provide a complete navigation/workspace flow.
- College achievements are not implemented as a complete portfolio section.
- Research/publication information is not implemented; the current repository intentionally avoids misrepresenting shared-file counts as research statistics.
- College projects/department projects are supported by repository infrastructure but are not surfaced as a complete College Portal section.
- Leadership beyond the dean is not presented as a complete organizational structure.
- Staff discovery/filtering by department, academic rank, or role is not yet a complete experience.
- The current staff list query is bounded and the UI does not provide full directory pagination/search.
- College media/gallery/news/official announcements are not integrated into the portfolio.
- The app currently has overlapping college flows (`CollegePortalScreen`, onboarding college details, departments, academic staff), which should be unified into one coherent institutional navigation model.
- Final responsive and screenshot QA is still pending.

### Improvement target
Move the College Portal to a single backend-driven institutional source of truth:
`colleges -> departments -> leadership/staff -> achievements/projects/research/news`,
while keeping role-based access and bilingual presentation.

### Current status
🟡 Partially achieved / needs improvement

---

## 3. Student Dashboard / Academic Hub

### Product goal
Make the student area the operational center of university life: what the student needs today, their courses, schedule, attendance, assessments, academic record, registration, communities, messaging, finance, and university services.

### Expected primary experience
The dashboard should prioritize **current and actionable information**, not behave as a grid of unrelated shortcuts.

Primary priorities:
- Today's next lecture/section/lab and current lecture state.
- Upcoming exam/quiz/deadline.
- Attendance risk or absence warning.
- Important course/university announcement.
- Unread conversations.
- Course workspace entry.
- Registration/advisor status when relevant.
- Financial alert only when an invoice/action actually needs attention.
- Student Digital ID as a fast-access identity function.

### Current implementation observed
- `DashboardScreen` is permission-aware and shows Digital ID, academic, enrollment/finance, and utility sections.
- Digital ID is backed by the authenticated profile and has a dedicated full screen.
- Published grades, transcript, subject score breakdown, GPA/progress, attendance, schedule, exam schedule, courses, registration, invoices, notifications, forums, support, and security all have routes.
- Student schedule is derived from the student's registered course/section/sub-section records.
- Schedule UI already calculates time progress and visually distinguishes active/past sessions.
- Exam schedule is database-backed and has date filtering/countdown presentation.
- Attendance records are database-backed and paginated.
- Registration has a real multi-step flow: course choice, prerequisite checks, section selection, review, advisor request, and request status.
- Conversations support direct/group records, text messages, pagination, last-read state, unread indication, and group rendering.
- Shared-file, announcement, forum, group, and course-related backend building blocks exist in the project.

### Product/architecture findings

#### Academic record duplication
`GradesScreen`, `SubjectResultsScreen`, `TranscriptScreen`, and `AcademicProgressScreen` are largely different presentations of the same grade data.

**Decision:** merge them into one **Academic Record** product area:
- Overview: GPA, completed credits, academic standing/progress.
- Results: coursework/midterm/practical/final breakdown.
- Transcript: semester-by-semester official history.

Keep the underlying functionality, but reduce separate top-level entry points.

#### Action Plan
`ActionPlanScreen` has real database-backed `action_plan_items`, but it is not one of the core everyday student goals and requires authoritative degree-plan data to be trustworthy.

**Decision:** keep the capability for now, but move it under Academic Record / Degree Plan rather than treating it as a primary dashboard card. If Horus University does not officially provide this data, it becomes a future removal candidate.

#### Courses
`CoursesScreen` currently shows enrolled/available courses and basic catalog details only.

**Decision:** keep and evolve it into the **Course Workspace** entry point instead of leaving it as a catalog-only screen.

Target per-course workspace:
- Course overview.
- Professor / TA contacts.
- Announcements.
- Lecture files.
- Section/lab files.
- Course group/chat.
- Quizzes/assessments.
- Grades.
- Attendance.
- Schedule/room.
- Important links/resources.

#### Communities / Forums
The current `ForumsScreen` only lists active forums; the UI does not open a full community/post workflow from the list even though forum-post repository functions exist.

**Decision:** rebuild/replace the current Forums experience as **Communities** rather than keeping Forums as a separate major concept.

Target:
- Communities visible by college/department/eligibility.
- Join/leave where applicable.
- Community feed/posts.
- Member roles/moderation.
- Community group chat where needed.
- Official communities such as problem solving/ICPC and academic clubs.

#### Messaging
The messaging foundation is valuable and should remain.

Current working foundation:
- Conversation list.
- Direct/group distinction.
- Text send.
- Pagination.
- Last-read state.
- Unread indicator.

Still missing:
- New-conversation discovery/start flow.
- Media sending despite `media_url` existing in the message model.
- Reply UI despite `reply_to_id` existing in the model.
- Realtime delivery in the current client flow.
- Presence/online state.
- Complete read/delivered message-status UI.
- Course/community integration.

**Decision:** promote Messaging to a primary Student Hub destination.

#### Schedule
The schedule is a strong feature foundation but has correctness issues.

Confirmed issues:
- Current `LIVE` state compares clock time but does not verify that the slot's day matches today's day, so a slot from another day can be shown active at the same clock time.
- Friday is intentionally absent from the day-picker list because Friday is an official university holiday with no scheduled lectures/sections. This is an expected product rule, not a bug.
- The initial day uses `DateFormat('EEEE')` while stored day keys are English enum names; locale behavior must be normalized so Arabic/localized day names cannot break matching.

Still needed:
- Notification before lecture (target discussed: 15 minutes).
- Start/reschedule/cancellation notifications.
- Robust Upcoming / In Progress / Finished state based on both day and time.
- Exam-period mode that can prioritize exams over normal lecture schedule.
- Calendar integration only if it provides real user value.

**Decision:** keep and upgrade; this should remain a primary feature.

#### Attendance
Current page is primarily a raw paginated attendance-history list.

Still needed:
- Attendance percentage by course.
- Absent/late/excused summary.
- Allowed absence threshold.
- Risk/warning state.
- Course-level drill-down.
- University-policy integration for how attendance is actually recorded.

**Decision:** keep, but redesign around actionable status instead of raw records.

#### Registration
The registration workflow is one of the stronger student flows.

Working foundation:
- Current-semester flow.
- Course selection.
- Prerequisite evaluation.
- Section/sub-section schedule selection.
- Advisor approval request.
- Approved/pending/rejected state.

Important implementation issue:
- `fetchCoursesBySemester(String semester)` currently accepts a semester argument but its course query does not apply a semester filter. This contract must be reviewed against the database model so registration cannot expose an incorrect course set.

**Decision:** keep and harden.

#### Finance / Payment
`InvoicesScreen` is a useful real-data financial view.

The university payment experience is a required product feature and **must remain as a dedicated area**.

### Agreed finance/payment goal
The finance data must be **fully dynamic and student-specific**:
- The university system creates/updates invoices in Supabase automatically.
- Invoices are associated with the correct student account.
- The student's page reads these records automatically from Supabase after authentication.
- No invoice list should be hard-coded or maintained as static local files.
- Student access must remain protected by the existing authorization/RLS model.

The student should be able to see:
- A complete financial ledger/history.
- Total amount currently owed by the student.
- Total amount already paid.
- Any credit/balance owed back to the student by the university.
- Student credit balance is **carried forward** to later semesters/academic years automatically.
- Paid, unpaid, overdue, and refunded/credit states where applicable.
- Credit withdrawal/refund availability is **not yet confirmed** as a university policy and must not be exposed as an available action until verified.
- Due dates and payment history.
- Financial records grouped by academic year so each study year has its own history.
- A global **All** view across all years.
- Filters/views for **Paid** and **Outstanding / Debt**.
- Per-year totals and transaction/invoice history.
- Official payment methods supported by the university:
  - **Bank account / bank transfer.**
  - **Fawry.**
- Payment instructions/reference data required to complete payment.
- Receipt/proof or payment confirmation once the university/payment workflow supports it.

The annual tuition increase is university business data and must not be hard-coded as a visible fixed percentage in the product goal. The system should display the actual invoice amounts provided by the university for each academic year.

### Billing calculation model
Invoices are generated **semester by semester** according to the student's academic billing model and actual registration data.

Supported billing models:
- **Module / semester-package model:** the student is charged for the full set of modules/courses registered for that semester according to the university's configured pricing rules.
- **Credit-hour model:** the invoice is calculated from the number of registered credit hours multiplied by the university-configured price per credit hour, plus any officially configured applicable fees.

Billing rules:
- The app must not calculate tuition from hard-coded percentages or client-side constants.
- Pricing/rates and generated invoice amounts are authoritative university data stored in the backend.
- The invoice must be tied to the student's actual semester registration.
- Different semesters and academic years keep separate financial records.
- If the university changes tuition/rates, the app should display the resulting backend invoice amounts without exposing a fixed annual-increase assumption.

### Current implementation gap
The current repository already reads student invoices from the Supabase `invoices` table filtered by `student_id`, which matches the agreed dynamic direction. However, the current `PaymentScreen` mainly summarizes outstanding invoices and routes back to Invoices. It does not yet represent the full university finance model above, including student credit balance and the agreed bank/Fawry payment workflow.

**Decision:**
- **Keep Invoices.**
- **Keep PaymentScreen as a dedicated feature.**
- Expand Payment into the student's university financial account/payment center rather than deleting or merging it.
- Do not add unrelated payment methods unless the university officially supports them.
- Bank transfer and Fawry are the currently agreed payment methods.

#### Tutorials
`TutorialsScreen` contains three hard-coded tutorial cards. The visible play control has no actual tutorial playback/navigation action.

**Decision:** remove Tutorials from the Student Dashboard now. Keep the route only if there is a near-term plan for real help content; otherwise it is a future deletion candidate. Product help can later live under Settings / Help.

#### Support
The current Support screen is static contact information. It does not implement the agreed ticket workflow.

**Decision:** keep Support as a secondary Help/Settings destination, not a primary Student Hub card. Future target is ticket creation, category, status, replies, assignment, and history.

#### Digital ID
Digital ID is a real student-specific function and should remain.

**Decision:** keep the dedicated Digital ID screen, but consider a more compact dashboard representation so the identity card does not consume disproportionate dashboard space.

### Permission/routing issues found
- Dashboard Invoices shortcut currently checks the grade-view permission instead of the finance permission.
- Dashboard Payment shortcut currently checks course-enrollment permission instead of the finance permission.
- Router-level `/invoices` and `/payment` correctly use `finance.read`, so the dashboard shortcut gating is inconsistent and should be fixed.
- `/dashboard` currently accepts any of `grades.read`, `grades.manage`, or `students.progress.read`; role/product intent should be reviewed so a student-specific dashboard is not exposed to unrelated staff roles just because they can manage grades.

### Recommended dashboard structure

#### Primary: Today
- Current/next class.
- Upcoming exam/quiz.
- Attendance warning.
- Important announcement.
- Unread messages.

#### Primary destinations
- My Courses / Course Workspace.
- Schedule.
- Messages.
- Communities.
- Academic Record.
- Registration.

#### Secondary destinations
- Digital ID.
- Finance / Invoices.
- Notifications.
- Support / Help.
- Security/Profile.

### Merge candidates
- `GradesScreen` + `SubjectResultsScreen` + `AcademicProgressScreen` -> **Academic Record** sections.
- Keep `TranscriptScreen` as a section/route inside Academic Record rather than a separate dashboard card.
- `ActionPlanScreen` -> Degree Plan section, not top-level.
- `PaymentScreen` remains standalone; expand it into the university finance/payment center.
- Current `ForumsScreen` -> replace with Communities.

### Removal / de-prioritization candidates
- Tutorials as a dashboard item: **remove now**.
- Multiple duplicate grade/progress dashboard cards: **remove as independent shortcuts after Academic Record consolidation**.
- Action Plan as a primary dashboard item: **remove from primary dashboard; retain as nested capability pending university validation**.
- Static Support as a primary card: **move to secondary Help/Settings**.

### New functionality that should be added
- Today/Next event module.
- Smart lecture reminders.
- Integrated exam/quiz priority mode.
- Attendance risk summary.
- Communities discovery by college/department.
- Primary Messages entry.
- Course Workspace.
- Course announcements/files/groups/assessments integration.
- Advisor/registration status card when active.
- Finance alert card only when actionable.
- Event-driven notifications tied to academic events.

### Current status
🟡 Partially achieved / needs structural consolidation

---

## 4. Professor Dashboard / Course Workspace

### Product goal
Give professors one operational workspace for every course they teach, with controlled access to course delivery, teaching assistants, student groups, announcements, files, assessments, grades, attendance-related actions, schedule changes, and course communication.

### Expected primary experience
The professor should not need to jump between multiple disconnected profile/dashboard/chat/group screens to run a course.

Primary priorities:
- Today's teaching schedule and upcoming classes.
- Courses currently taught.
- Course-specific student groups/sections.
- Teaching assistants assigned to the professor/course.
- Course announcements.
- Course files/materials.
- Student communication.
- Assessments/quizzes/exams.
- Grade entry and publish workflow.
- Lecture cancellation/rescheduling.
- Registration/advisor tasks only when the professor also has those roles.

### Current implementation observed
- `ProfessorDashboardScreen` exists and loads a database-backed professor profile.
- The dashboard displays student-group totals, professor rating, TA count, office-hour count, recent announcements, groups, file upload, advisor/dean management shortcuts, and TA management.
- Professor profile data is assembled from `profiles`, `professor_details`, `teaching_assistants`, `student_groups`, `announcements`, `shared_files`, and `office_hours`.
- Course file upload is functional and requires selecting one of the professor's courses.
- Upload validation includes authentication, non-empty content/title, a 50 MB limit, supported file types, course-scoped storage paths, and cleanup when metadata insertion fails.
- TA management has a real add/remove flow backed by `teaching_assistants`.
- Advisor/dean registration-management shortcuts are permission-aware.
- The repository contains backend operations for groups and office hours.
- Grade submission exists at repository level through `AcademicRepository.submitGrade`.

### Structural findings

#### Dashboard vs Profile duplication
`ProfessorDashboardScreen` and `ProfessorProfileScreen` overlap heavily in announcements, groups, TAs, files, and office-hours presentation.

**Decision:** separate the concepts:
- **Professor Workspace / Dashboard:** operational teaching actions.
- **Professor Public Profile:** identity, department, rating, office location/hours, public bio, and public-facing information.

Do not keep duplicated management sections in both.

#### Course Workspace
Professor functionality is currently professor-centric rather than course-centric.

**Decision:** create a **Professor Course Workspace** for each course.

Target course workspace:
- Course overview and enrolled sections/sub-sections.
- Lecture/section schedule.
- Student roster.
- Assigned TAs and their course responsibilities.
- Course announcements.
- Files/materials.
- Course group/chat.
- Quizzes/assessments.
- Grade entry and publish controls.
- Attendance management where permitted.
- Cancel/reschedule lecture.
- Course-specific notifications.
- Course analytics only where they represent real university data.

#### Teaching assistants
`ManageTasScreen` has real add/remove functionality, but assignment is currently professor-level.

Current limitations:
- TA email is constructed as an empty string in the available-TA model.
- The current relationship does not clearly express per-course or per-section responsibility in the UI.

**Decision:** keep TA management, but evolve it to course/section assignments where the university workflow requires that specificity.

#### Groups
Group data is real, but `ManageGroupsScreen` is largely a selection UI.

Confirmed gap:
- The contextual **Announcement** action only shows a snackbar; it does not create/send an announcement.
- `ProfessorRepository.createGroup` exists, but code search shows no current UI using it.

**Decision:** keep groups as a course capability, not as a standalone pseudo-management screen unless it provides real create/edit/member operations.

#### Announcements
Professor announcements are loaded and displayed.

Current gap:
- Repository support for announcement creation exists elsewhere, but the current professor workflow does not provide a complete create/edit/publish/expire targeting flow.

**Decision:** announcements belong inside Course Workspace with course/group targeting and notification delivery.

#### Shared files
Course file upload is one of the stronger implemented professor actions.

Current gaps:
- The dashboard Shared Files row has no action.
- Professor profile file open/download controls currently display snackbars instead of performing the actual file-open/download experience.
- File management needs course filtering, delete/archive controls where permitted, and student-side Course Workspace integration.

**Decision:** keep and integrate into Course Workspace.

#### Professor Chat
`ProfessorChatScreen` is currently a placeholder that displays no data.

The application already has a more real messaging system under `/conversations`.

**Decision:** remove/retire the standalone Professor Chat experience and use the unified Messaging system, with course/group conversations surfaced from Course Workspace.

#### Office hours
Office hours are loaded and displayed, and repository add/remove methods exist.

Confirmed gap:
- Code search shows no current UI using `addOfficeHour` or `removeOfficeHour`.

**Decision:** keep office hours as professor-profile data and add management controls only if professors are allowed to maintain them themselves; otherwise they should remain university-managed data.

#### Grades
The data layer supports grade submission, including coursework, midterm, practical, final exam, and publish-related fields in the grade model.

Confirmed gap:
- Code search finds `submitGrade` only in the repository; there is no current professor grade-entry UI using it.

**Decision:** grade management is a required missing feature and should be implemented inside the course workspace with authorization, draft/publish state, auditability, and safeguards against publishing unauthorized changes.

#### Lecture cancellation/rescheduling
No complete professor-facing cancel/reschedule workflow was found in the reviewed UI.

**Decision:** required missing feature.
Target:
- Select affected lecture/section.
- Cancel or reschedule.
- Require date/time/room information for reschedule.
- Persist the change in the backend.
- Notify affected students and TAs.
- Reflect the updated state in student schedules.

#### Assessments / online quizzes
No complete professor workflow for creating and managing online quizzes/exams was found in the reviewed Professor Dashboard flow.

**Decision:** required missing feature if Horus is to support in-app quizzes/exams as agreed.

#### Attendance
Professor workspace does not currently provide a complete course/section attendance management workflow.

**Decision:** add only according to university authority rules. Professor/TA permissions must determine who can record or edit attendance.

### Keep / merge / remove decisions
- **Keep:** Professor Dashboard concept, but refocus it on operational teaching.
- **Keep:** TA management, file upload, announcements, groups, office hours, grades as capabilities.
- **Merge:** course-related management into Professor Course Workspace.
- **Separate:** public Professor Profile from management/dashboard functionality.
- **Remove/retire:** standalone `ProfessorChatScreen` once unified Messaging is wired in.
- **De-prioritize as standalone:** `ManageGroupsScreen` if it remains only a selection UI; group management should live inside Course Workspace.
- **Do not keep fake actions:** snackbar-only actions for announcement/file/open/download should be replaced by real behavior or removed from the UI until implemented.

### New functionality that should be added
- Professor Course Workspace.
- Course/section roster.
- Course-specific TA assignment.
- Real create/edit/target announcement flow.
- Unified course/group messaging.
- Grade entry, draft, approval/publish workflow.
- Quiz/assessment creation and management.
- Lecture cancellation/rescheduling with student notifications.
- Office-hours management if university policy permits professor self-service.
- Real file browsing/open/download/delete/archive workflow.
- Course-specific attendance management based on permissions.
- Event-driven notifications to enrolled students.

### Current status
🟡 Partially achieved / strong backend pieces, incomplete operational workflow

---

## 5. Registration / Advisor / Dean / Control Workflow

### Product goal
Provide a reliable end-to-end course-registration workflow from student course selection through academic-advisor review and final enrollment, with dean/leadership assignment of advisors where needed.

### Expected workflow
1. Student opens registration for the active semester.
2. System shows only eligible courses for that student/semester.
3. Prerequisites are enforced.
4. Student selects course sections/sub-sections and reviews timetable conflicts.
5. Student submits the registration request to the assigned academic advisor.
6. Advisor reviews courses/sections, adds notes, and approves or rejects.
7. **Approval must atomically create/update the student's final course registrations/enrollments.**
8. Student sees the final approved state and the schedule/course workspace updates from the same authoritative registration data.
9. Dean/authorized leadership can assign or remove academic advisors within the correct college scope.

### Current implementation observed
- Registration has a real multi-step student flow for course choice, schedule selection, review, submission, and request-status display.
- Prerequisite evaluation exists.
- Requests are stored in `registration_requests` with line items in `registration_request_courses`.
- Advisor review UI supports All / Pending / Approved / Rejected filters.
- Advisor can approve/reject and attach notes.
- Student can see advisor name, status, notes, semester, requested courses, sections/sub-sections, and resubmit after rejection.
- Dean advisor assignment uses college-scoped student/advisor data and an RPC-backed `assign_student_advisor` operation.
- Search and "unassigned only" filtering exist for dean assignment.
- Route permissions distinguish student registration, advisor review, and dean assignment.

### Critical approval gap
The current advisor approval path only updates:
- request `status = approved`
- advisor notes
- reviewed timestamp

The reviewed current migrations do **not** contain an active `on_registration_request_approved()` function/trigger that materializes the approved request into final registrations. The function name appears only in reset cleanup, not as an active definition.

Therefore the current UI text indicating that courses were registered after approval is stronger than the actual implemented behavior.

**Decision:** approval must be replaced by one authoritative backend transaction/RPC that:
- verifies reviewer authorization,
- re-validates prerequisites and eligibility,
- verifies semester/course/section validity,
- prevents schedule conflicts according to university rules,
- upserts final `student_course_registrations`,
- creates/updates canonical `enrollments` rows,
- marks the request approved,
- records reviewer/time/audit metadata,
- rolls back all changes if any step fails,
- generates the appropriate notifications.

The client should never simulate final registration by status text alone.

### Semester/course catalog issue
`fetchCoursesBySemester(String semester)` currently accepts a semester argument but does not apply that value to the course query.

**Decision:** registration eligibility must be driven by an explicit authoritative semester/course offering model. Do not infer semester availability from an unfiltered global course catalog.

If courses are reusable catalog entities across semesters, introduce/use a semester offering/section relationship rather than adding a misleading semester field to the base course entity.

### Schedule selection
Current registration allows one selected schedule option per selected course.

Still required:
- Detect conflicts between selected course schedules before submission.
- Distinguish lecture, section/tutorial, and lab requirements correctly when a course requires more than one scheduled component.
- Validate section capacity if the university exposes capacity limits.
- Prevent selection of stale/cancelled/unavailable sections.
- Revalidate selected schedules server-side at approval time.

### Advisor review
The Advisor Approval screen is worth keeping.

Improvements required:
- Show academic context useful to a reviewer: prerequisite status, registered/attempted credits, current GPA/standing where policy allows, and schedule conflicts.
- Clearly distinguish advisory notes from rejection reason.
- Require a rejection reason if university policy requires it.
- Prevent duplicate/double approval actions.
- Show an explicit final-enrollment result after approval.
- Add audit history when requests are modified or re-reviewed.

### Dean advisor assignment
The dean assignment flow has real backend operations and is useful.

**Decision:** keep it as a leadership function, not a student/professor feature.

Improvements:
- Show advisor student-load/count to avoid uneven assignments.
- Optional filtering by department/program/year if this reflects university policy.
- Bulk assignment only if the university workflow actually needs it.
- Keep all assignments college-scoped and server-authorized.

### Control Dashboard
`ControlDashboardScreen` is mainly a permission-filtered launcher to other screens rather than a true control/analytics dashboard.

**Decision:**
- Keep it only as a **role-aware leadership/admin launchpad** if users with multiple operational roles need one place to access their tools.
- Do not treat it as a core product dashboard until it has real operational summaries.
- Avoid duplicating Professor Dashboard, Advisor Approval, Dean Assignment, Registration, Courses, Attendance, and Finance as unexplained cards.
- If retained, surface only actionable role-specific items such as pending approvals, unassigned students, unresolved registration exceptions, and finance/academic alerts relevant to that role.

### Keep / merge / remove decisions
- **Keep:** RegistrationScreen.
- **Keep:** AdvisorApprovalScreen.
- **Keep:** DeanAdvisorAssignmentScreen.
- **Keep conditionally:** ControlDashboard as a role-based operations launchpad.
- **Do not add another separate registration-status page:** the student's registration screen should own request + final status.
- **Do not rely on client-only approval sequencing:** final enrollment must be server-side and atomic.

### Required additions
- Atomic approval/final-enrollment RPC/transaction.
- Canonical semester course-offering model.
- Schedule-conflict detection.
- Server-side revalidation at approval.
- Registration audit trail.
- Student/advisor notifications on submit/approve/reject.
- Final enrollment confirmation visible to student.
- Advisor load visibility for dean assignment.
- Capacity/waitlist support only if the university actually uses those rules.

### Current status
🟡 Partially achieved / strong request workflow, but final approval-to-enrollment path is incomplete

---

## Audit rule

For every remaining screen/module, record:
1. Product goal.
2. Expected user workflow.
3. Existing UI.
4. Existing functions/actions.
5. Backend/data source.
6. Security/permissions.
7. What is fully working.
8. What is partial.
9. What is missing.
10. Improvement items.
11. Final status.
