# Horus Project Goals — Canonical Reference

This file is the source of truth for product goals agreed during the implementation audit.
It should be updated after each screen/module review.

> **Reconciliation note (2026-10-08):** Goal-specific current status is recorded in the
> [GOALS-RECONCILIATION report](GOALS_RECONCILIATION_REPORT_20261008.md), which was checked
> against the merged source, ARCH-1 through ARCH-7, S1/S2/S3 contracts and phase tests.
> Detailed "Current implementation observed" sections below retain original product-audit
> context. Where they conflict with the current status/report, the current source and
> canonical phase contract take precedence. Product goals and decisions remain preserved.

> **Phase 2 update (2026-10-09):** The approved SMS recovery implementation and its
> remaining deployment dependencies are recorded in
> [the password recovery implementation report](audits/PHASE2_PASSWORD_RECOVERY_IMPLEMENTATION_REPORT.md).
> The 2026-10-08 recovery observations below are historical where superseded.

## Reconciled status snapshot — 2026-10-08

| # | Goal | Current status | Current evidence / scope |
|---:|---|---|---|
| 1 | Home + Social Feed | 🟡 Partial | `/feed` is the active Feed root; core feed/composer works. Search, filtering, sharing and Realtime remain unavailable/debt. |
| 2 | College Portal / University Portfolio | 🟡 Partial | University directory routes and live directory reads exist; portfolio still mixes static catalog content and has missing portfolio sections. |
| 3 | Student Dashboard / Academic Hub | 🟡 Partial, domain capabilities retained | Dashboard screen was intentionally retired in ARCH-7; its working capabilities were mapped into the five primary domains. Cross-domain student hub priorities remain incomplete. |
| 4 | Professor Dashboard / Course Workspace | 🟡 Partial, dashboard retired | Dashboard is a compatibility redirect to Courses; course workspace and S2-2 grade entry exist, while roster, attendance operations, assessments, and course-linked messaging remain incomplete/future. |
| 5 | Registration / Advisor / Dean / Control Workflow | 🟡 Partial overall; S1 registration complete | S1 student registration and Schedule Builder are COMPLETE. The separate advisor-request approval/materialization path and remaining leadership workflow gaps are not certified by S1. |
| 6 | Authentication / Profile / Settings / Security | 🟡 Partial | Auth/profile/settings foundations exist; recovery, preference synchronization, session revocation, and inert security controls remain gaps. |
| 7 | Student Course Workspace | 🟡 Partial | ARCH-5 establishes a course-contextual workspace with overview, posts, materials, read-only attendance, schedule, and exams; assignments, grades (S2), and other integrations remain unavailable/debt. |
| 8 | Messaging | 🟡 Partial | Direct/group text conversations and read state work; creation, attachments, replies, presence, delivery states, course/community association, and client Realtime remain incomplete. |
| 9 | Communities / Student Life | 🔴 Not implemented as a product workflow | Forums remains a read-only compatibility list; a complete Communities experience has not been implemented. |
| 10 | Product Architecture — Two-App Split | 🟦 Future, not started | The current integrated five-domain app remains canonical. A client split requires a separately authorized migration. |
| 11 | Visitor Experience / Onboarding / Public University Browsing | 🟡 Partial | Auth/onboarding and authenticated directory exist; a public-safe visitor backend contract and coherent public journey remain future work. |
| 12 | Support / Help / Shared Service Flows | 🟡 Partial | Support is informational/contact content; a persisted ticket workflow is not implemented. |
| 13 | Notifications / About / Privacy / Tutorials | 🟡 Partial | Notification records and read actions exist; action routing/preferences/delivery are incomplete. About/privacy exist; tutorials remain presentation-only. |
| 14 | Specialization / Department Projects | 🟡 Partial | Backend-backed project catalog exists; complete project detail/collaboration workflow is absent. |
| 15 | Academic Records / Progress / Schedule / Attendance | 🟡 Partial across phases | S1 registration/scheduling is complete; current records are read surfaces. Authoritative grades/progress are S2 (only S2-1/2 implemented); attendance enforcement/exam operations are S3 and not started. |
| 16 | Legacy Routes / Navigation Consolidation | ✅ Consolidated with compatibility debt | ARCH-7 removed active dashboard screens and mapped routes to five domains; guarded legacy redirects and feature compatibility routes remain intentionally. `/feed` is canonical; `/home` redirects to it. |
| 17 | Student Digital ID / Identity Card | 🟡 Partial | Authenticated profile-backed identity display exists; it is not a verified/scannable credential and must not be described as one. |
| 18 | Final Project-Wide Audit / Execution Backlog | 🟡 Audit complete; backlog open | The audit is evidence-complete; implementation, security/data, quality, and release backlog items remain. |
| 19 | Repository-Wide Coverage Audit — Missing Domains and Non-UI Contracts | 🟡 Audit complete; backlog open | Domain/contracts were inventoried; backend-only, blocked, platform, localization, documentation, and typed-data work remains. |

The detailed evidence, confidence limits, priorities and dependencies are in the linked reconciliation report.

## Status legend
- ✅ Achieved
- 🟡 Partially achieved / needs improvement
- 🔴 Not achieved yet
- 🟦 Future / not started

---

## 1. Home + Social Feed

### Product goal
Make the Home experience the university social hub, with a Facebook-like feed adapted to Horus University.

**Current route contract:** “Home” is the original product name for the social hub. In the current app, Feed is the primary destination at `/feed`; `/home` is a guarded compatibility redirect. Do not interpret the product label as a request to restore a Home route or dashboard.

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
- `FeedScreen` is the current primary Feed root at `/feed`; `/home` is a guarded compatibility redirect and the old `HomeScreen` widget has been removed.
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
- Feed uses a bounded post reading width, lazy sliver rendering, and responsive layout coverage; device/runtime visual certification remains separate.
- ARCH-7 retired dashboard-only shortcut layouts after mapping retained capabilities to their owning primary domains. Feed no longer claims an active dashboard shortcut grid.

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

**Architecture reconciliation:** this remains the student-facing product intent, but a Dashboard screen or primary destination is not part of the current approved architecture. ARCH-7 distributed working capabilities across Feed, Messages, Courses, University, and Profile / More. Any future cross-domain prioritization must fit that architecture and must not recreate a Dashboard destination without explicit product/architecture authorization.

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

### Historical implementation observed (pre-ARCH-7)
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

**Architecture reconciliation:** the professor dashboard screen has been retired; `/professor-dashboard` is a guarded compatibility redirect to Courses. The operational goal remains represented by the shared Course Workspace and University Operations capabilities, not a role-specific application or primary destination.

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

### Historical implementation observed (pre-ARCH-7)
- `ProfessorDashboardScreen` was a database-backed professor dashboard; ARCH-7 has retired the screen and redirects `/professor-dashboard` to Courses.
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
The earlier audit described `ProfessorChatScreen` as a placeholder. ARCH-4/7 now route the compatibility surface into the shared Messages conversation flow; this is not a separate professor messaging product.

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
- **Keep:** the professor operational teaching capability, implemented within Courses and University Operations; the dashboard screen itself is retired under the approved five-domain architecture.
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

### Current phase reconciliation (2026-10-08)
The student registration and Schedule Builder contract is S1 and is **COMPLETE**. The current S1 path selects courses and one semester-wide cohort, reviews server-backed eligibility/priority/capacity/schedule, then confirms once through the atomic `confirm_student_registration` RPC. Success locks that semester registration; S1 has no post-confirmation student add/drop or cohort-change operation. S1 does not require an advisor approval step before this confirmation. The older advisor-request workflow described below is a separate retained path and its approval-to-final-enrollment behavior is not certified as the S1 source of truth. Keep that workflow gap explicit; do not weaken or reinterpret the completed S1 contract.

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

### Advisor-request implementation observed (separate from S1)
- Registration has a real multi-step student flow for course choice, schedule selection, review, submission, and request-status display.
- Prerequisite evaluation exists.
- Requests are stored in `registration_requests` with line items in `registration_request_courses`.
- Advisor review UI supports All / Pending / Approved / Rejected filters.
- Advisor can approve/reject and attach notes.
- Student can see advisor name, status, notes, semester, requested courses, sections/sub-sections, and resubmit after rejection.
- Dean advisor assignment uses college-scoped student/advisor data and an RPC-backed `assign_student_advisor` operation.
- Search and "unassigned only" filtering exist for dean assignment.
- Route permissions distinguish student registration, advisor review, and dean assignment.

### Separate advisor-request path — unresolved
The retained advisor-request approval path only updates:
- request `status = approved`
- advisor notes
- reviewed timestamp

The reviewed current migrations do **not** contain an active `on_registration_request_approved()` function/trigger that materializes the approved request into final registrations. The function name appears only in reset cleanup, not as an active definition.

This does not invalidate or replace the separate S1 atomic student-confirmation flow. UI text that implies this advisor-request path materialized final registration is stronger than the verified implementation and remains a debt item.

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

### Catalog contract review
The repository still contains an unused `fetchCoursesBySemester(String semester)` method whose query does not apply the semester argument. A current source search found no callers, so this is a legacy repository defect and not evidence that the verified S1 confirmation path uses an unfiltered catalog. Keep the issue recorded for any future caller/reuse review; do not treat the method as the active S1 data contract.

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
🟡 Partial overall; S1 student registration and Schedule Builder are COMPLETE. The separate advisor-request approval/materialization path and remaining leadership workflow improvements are incomplete or not certified.

---

## 6. Authentication / Profile / Settings / Security

### Product goal
Provide a secure university-account experience with simple login, trustworthy recovery, least-privilege onboarding, controlled profile editing, real notification preferences, and genuine—not decorative—security controls.

### Authentication

#### Login
`LoginScreen` is a real Supabase email/password login flow.

Current strengths:
- University email validation.
- `@horus.edu.eg` normalization.
- Debug-only `@horus.local` support.
- Auth error mapping.
- Permission/role-aware initial destination.
- Account/profile/role authorization is reloaded from canonical database records rather than trusting client metadata.

**Decision:** keep.

#### Self-signup / "Guest Registration"
The current `GuestRegistrationScreen` performs a real Supabase signup and requires a university-domain email.

Security behavior is good:
- New self-signups receive only the canonical `guest` role.
- Raw user metadata is not trusted for authorization.
- Guest role does not receive academic/profile-directory/finance/registration/forum permissions.

**Decision:** keep the least-privilege flow, but rename/reframe it from **Guest Registration** to something clearer such as **Account Activation / Access Request**.

Target flow:
- Verify university email ownership.
- Create a least-privilege account.
- Keep the user outside protected academic resources until the university links/approves the official role/profile.
- Show clear pending/activation status.
- Never let the client self-assign student/staff roles.

#### Access Pending
`AccessPendingScreen` is useful for authenticated users whose profile/authorization is not ready or cannot be loaded.

**Decision:** keep as an exception/onboarding state, not as a primary navigation destination.

### Password recovery
The earlier audit found a simulated online request and proposed an email-link reset.
The approved Phase 2 implementation replaces that plan with server-matched email,
student ID and previously verified phone, a private university ID image, SMS OTP,
and a single-use server-side password reset. Local end-to-end validation passes.
Live self-service delivery remains **blocked** until the SMS provider and recovery
HMAC secret are configured and accounts have verified Auth phone numbers. Accounts
without a verified phone use the separate future IT-assisted route. The
[implementation report](audits/PHASE2_PASSWORD_RECOVERY_IMPLEMENTATION_REPORT.md)
tracks the security controls and deployment limits.

### Change password
`ChangePasswordScreen` performs a real authenticated Supabase password update.

Current issue:
- Signup requires at least 12 characters, while Change Password allows 6. Security policy is inconsistent.

**Decision:** keep but normalize one password policy across signup/reset/change-password.
Recommended target:
- At least the same minimum used during signup.
- Strength validation.
- Re-authentication/recent-auth challenge for sensitive credential changes when supported by the chosen auth policy.
- Security notification after password change.

### Profile
`ProfileScreen` uses the secure `update_my_profile` RPC.

Current editable fields:
- Full name.
- Phone.
- Bio.
- Avatar.

Correctly immutable/read-only in the client:
- University email.
- National ID.

**Decision:** keep this model.

Improvements:
- Validate/normalize phone values.
- Enforce server-side limits for name/bio.
- Define whether full name is student-editable or university-controlled according to official policy; do not let UI policy diverge from university records.
- Avatar replacement/removal needs complete storage lifecycle handling.
- Current "Remove photo" interaction does not clearly delete/clear an already persisted remote avatar; implement true removal if allowed.
- Avoid orphaning old avatar objects after repeated replacements.

### Settings
Current working settings:
- Theme mode works and persists locally.
- Language switching works.
- Logout is real.
- Links to Profile, Notifications, About, and Privacy exist.

#### Language scope
The selector currently exposes Arabic, English, German, and Chinese.

The agreed product scope is Arabic + English.

**Decision:** expose **Arabic and English only** unless German/Chinese become an officially supported, fully translated product requirement.

#### Notification setting mismatch
The Settings notification toggle currently writes only:
`SharedPreferences['notifications_enabled']`.

However, the database already has:
- `user_preferences.notifications_on`
- `notification_preferences.in_app_enabled`
- `email_enabled`
- `sms_enabled`
- `push_enabled`
- event/channel overrides
- quiet hours

No current client code was found using those database preference tables.

**Decision:** replace the local-only toggle with canonical backend notification preferences, optionally caching locally for UX.

Target preferences:
- In-app.
- Push.
- Email if the university uses it.
- SMS only if officially supported.
- Event-level controls: lecture reminders, schedule changes, exams/quizzes, grades, finance, announcements, security.
- Quiet hours where appropriate.
- Preferences should follow the user across devices.

### Notifications Center
`NotificationsScreen` is backed by real Supabase notification records and supports mark-read / mark-all-read.

**Decision:** keep and expand.

Current gaps:
- Notification records contain `action_url` and metadata, but the presentation model currently drops them.
- Tapping a notification marks it read but does not navigate to the relevant course, invoice, exam, message, registration request, etc.
- Current UI category mapping is generic and does not preserve a robust academic/finance/social/security event taxonomy.
- No realtime/subscription behavior was confirmed in the reviewed notification client flow.

Target:
- Deep-link/action routing.
- Correct event/category typing.
- Unread badge/count.
- Realtime delivery where appropriate.
- Event-driven generation from schedule changes, grades, attendance warnings, finance, messages, registrations, and security events.

### Security page
The current `SecurityScreen` is largely decorative:
- Biometric login switch is hard-coded ON with no functional `onChanged`.
- 2FA switch is hard-coded OFF with no functional `onChanged`.
- Change Password row has an empty callback.
- Active Sessions navigation opens a screen, but session-control semantics are incomplete.

**Decision:** do not expose fake security controls.

Keep a Security area only with features that actually work:
- Change password.
- Active sessions/devices once real.
- Biometric app unlock only after real local-auth implementation.
- 2FA only after real enrollment/challenge/recovery implementation.

Until implemented, hide Biometrics and 2FA rather than displaying inert switches.

### Sessions / device management
The database contains a `user_sessions` table and the repository contains `revokeSession()`.

However:
- No current client code was found creating/updating `user_sessions`.
- `SessionsScreen` only displays rows; it provides no revoke action.
- `revokeSession()` only flips the custom database row's `is_active` flag.
- No reviewed code links that flag to invalidating the actual Supabase Auth refresh/access token.

Therefore the current feature must not be represented as authoritative active-session security management.

**Decision:** hide/de-prioritize Sessions until it is connected to real session lifecycle and token revocation.

Target:
- Register trusted device/session metadata from a secure source.
- Show current device distinctly.
- Show last active time and meaningful device identity.
- Revoke other sessions using the actual auth/session mechanism.
- Keep custom audit/device metadata synchronized with real auth state.
- Security notification for new login/device and revocation.

### Fake / placeholder Settings actions
Current settings contain several UI actions that do not perform the claimed operation:
- **Test Notification** only displays a local snackbar.
- **Rate the App** only displays a thank-you snackbar.
- **Send Feedback** collects input/rating but only displays a success snackbar; no submission is persisted.
- Support contact options close the sheet without launching a verified channel.
- The displayed support phone is placeholder-like and must not be treated as an official contact without verification.

**Decision:**
- Remove/hide these actions until they are real.
- Feedback should submit to a backend/support system if retained.
- Rate App should open the real platform store listing when production distribution exists.
- Test Notification should only exist for developer/admin diagnostics, not normal users.
- Support should use verified official university contact details or the future ticket system.

### Keep / merge / remove decisions
- **Keep:** Login.
- **Keep/reframe:** Guest Registration -> Account Activation / Access Request.
- **Keep:** Access Pending.
- **Keep:** Forgot Password; local implementation is complete, with live SMS deployment pending.
- **Keep:** Profile.
- **Keep:** Settings.
- **Keep:** Change Password.
- **Keep:** Notifications Center.
- **Rebuild/trim:** Security.
- **Hide until real:** Biometrics, 2FA, Sessions/device revocation.
- **Remove/hide until implemented:** fake Test Notification, fake Rate App, fake Feedback success, unverified support actions.
- **Limit languages:** Arabic + English unless product scope changes.

### Current status
🟡 Core auth/profile are strong; recovery is locally implemented but live SMS delivery is pending. Preferences and other security UX still contain placeholder behavior.

---

## 7. Student Course Workspace

### Product goal
Turn **My Courses** into the student's single operational entry point for each approved course, instead of a catalog card that only shows name/code/credits.

The Course Workspace should connect the academic data and communication already distributed across Horus into one course-scoped experience.

### Core product rule
**Courses and Registration are different products:**
- **Registration** owns discovery/eligibility/prerequisites/available offerings/section choice and approval.
- **My Courses** owns only the courses the student is **finally approved/enrolled in** and their active academic workspace.

Do not duplicate the available-course catalog inside My Courses.

### Current implementation observed
`CoursesScreen` currently has two tabs:
- Enrolled.
- Available.

The enrolled/available split is built from the global course catalog plus the student's `enrollments`.

On larger screens the current UI displays a panel named like a workspace, but it only contains:
- Course code.
- Course name.
- Credit hours.
- Description.

There is no actual per-course route such as `/courses/:courseId`, and no student Course Workspace screen was found.

### Enrollment-state issue
The current `courseCatalogProvider` treats both:
- `EnrollmentStatus.approved`
- `EnrollmentStatus.pending`

as enrolled courses.

**Decision:** pending requests/enrollments must not unlock or appear as a fully enrolled Course Workspace.

Target states:
- **Approved** -> visible in My Courses and can access private course resources.
- **Pending** -> shown only as registration/request status.
- **Rejected / Cancelled / Withdrawn** -> no active Course Workspace.
- **Available/eligible** -> shown in Registration, not My Courses.

This also aligns product behavior with course-resource RLS, which is based on approved enrollment for private course access.

### Available Courses duplication
The Available tab in `CoursesScreen` duplicates responsibilities already owned by `RegistrationScreen`.

**Decision:** remove the Available tab from My Courses after the registration flow becomes the authoritative offering/eligibility source.

The student should not have two different places making different claims about which courses are available.

### Backend building blocks already available

The database already contains substantial course-scoped infrastructure:

#### Course identity / offering
- `courses`
- `course_sections`
- `course_sub_sections`
- `schedules`
- professor relationship
- credit hours
- semester / semester_id legacy/current fields

#### Course files
- `shared_files.course_id`
- secure course-scoped storage model
- file type/size/title metadata

#### Announcements
- `announcements.course_id`
- priority
- pinned state
- expiry
- bilingual title/content

#### Academic records
- published grades by course
- attendance by course
- exam schedule by course
- lecture/section/lab schedule by course

#### Teaching staff
- professor relationship
- `teaching_assistants.course_id` exists

#### Student groups
- `student_groups.course_id`
- `group_members`

#### Virtual classes
- `virtual_classes.course_id`
- provider/join URL
- schedule/status
- recording URL
- attendance data

These are useful backend foundations, but most are not currently exposed through a student Course Workspace.

### Course Workspace target

Each approved course should have one course page/workspace with the following areas.

#### 1. Overview
- Course name/code.
- Credit hours.
- Current semester.
- Professor.
- Assigned TA(s).
- Student's section/sub-section.
- Next lecture/section/lab.
- Room/building or online session.
- Important pinned announcement.
- Upcoming assessment/exam where available.

#### 2. Schedule
Course-filtered schedule only:
- Lecture.
- Tutorial/section.
- Lab.
- Online class.
- Updated/cancelled/rescheduled state once the schedule-change workflow exists.

Do not duplicate the full university schedule UI; show only this course here and deep-link to the main Schedule if needed.

#### 3. Announcements
Use the existing course-scoped `announcements` data.

Target:
- Pinned first.
- Priority indicator.
- Arabic/English content.
- Expiration handling.
- Deep links from Notifications.
- Professor/authorized-staff identity.

#### 4. Materials / Files
Use `shared_files` filtered by the course.

Target:
- Lecture materials.
- Section/tutorial materials.
- Lab materials.
- PDFs/slides/docs/images/video where supported.
- File title/type/size/upload date/uploader.
- Real open/download action.
- Search/filter if the list becomes large.

The current backend does not explicitly classify a shared file as lecture vs section vs lab.

**Decision:** add a trusted material category/type or folder/module structure if the university needs this distinction, rather than inferring it from file names.

#### 5. Course communication
Course Workspace should expose the correct course/group conversation entry.

Do not build another independent chat implementation inside Courses.

**Decision:** integrate with the unified Messaging system that will be audited next.

Target:
- Official course group/chat where applicable.
- Professor/TA contact entry according to communication policy.
- Group conversations scoped to the student's course/section.

#### 6. Grades
Display **published** course-specific student grades only:
- Coursework/year work.
- Quiz components when implemented.
- Midterm.
- Practical/lab.
- Final.
- Total/letter grade.

This should be a course-specific view of the canonical Academic Record, not a second grades database or duplicated calculation.

#### 7. Attendance
Course-specific attendance:
- Present / absent / late / excused history.
- Course attendance percentage.
- Absence count.
- Warning/risk state according to official policy.

This should reuse the canonical attendance data.

#### 8. Exams / assessments
Current backend supports physical exam schedules but does not contain a complete quiz/assignment domain model.

**Decision:**
- Show existing course exam schedule now.
- Do not display fake Quiz/Assignment tabs until there is a real backend workflow.
- Add proper assessment entities later for quizzes/assignments/online exams, attempts, deadlines, grading, and results.

#### 9. Virtual classes
The backend already contains `virtual_classes`, but no student UI using them was found.

**Decision:** surface virtual classes inside the Course Workspace only when relevant.

Target:
- Upcoming online class.
- Join action.
- Status.
- Time/duration.
- Recording after publication.
- Never expose privileged host credentials to students.

### Missing student-side wiring
Although the backend has course announcements, shared files, groups, virtual classes, grades, attendance, and schedules, the current student client does not connect these pieces into the Courses experience.

Code search found:
- No student UI calling course-scoped `getAnnouncements()`.
- No student UI calling course-scoped `getSharedFiles()`.
- No student UI for `virtual_classes`.
- No student group UI connected from a course.
- No course detail route.

**Decision:** this is a major missing product workflow, not simply a visual redesign.

### Catalog / semester architecture
The base `courses` table currently includes legacy `semester` and `semester_id`, while sections and schedules also have semester scope.

As already recorded in the Registration audit, the long-term source of truth should distinguish:
- reusable course catalog identity,
- semester offering,
- sections/sub-sections,
- professor/staff assignment,
- schedules.

**Decision:** Course Workspace must open the student's **approved offering for that semester**, not an ambiguous timeless course record.

### Keep / merge / remove decisions
- **Keep:** My Courses as a primary Student Hub destination.
- **Rebuild:** current `CoursesScreen` around approved courses.
- **Remove from My Courses:** Available Courses tab after Registration owns availability.
- **Add:** `/courses/:courseId` or equivalent course-offering workspace route.
- **Merge into workspace as course-scoped views:** materials, announcements, schedule, grades, attendance, exam information, virtual class.
- **Do not duplicate:** full Grades, Attendance, Schedule, or Messaging systems; Course Workspace should reuse/deep-link their canonical data.
- **Do not add fake tabs:** quizzes/assignments until backend support exists.
- **Do not grant workspace access to pending enrollments.**

### Recommended student workspace navigation
A compact structure is preferable to a large number of cards:

1. **Overview**
2. **Materials**
3. **Announcements**
4. **Academic**
   - Grades
   - Attendance
   - Exams/assessments
5. **People & Chat**
   - Professor
   - TA(s)
   - Course/group messaging

Schedule/virtual-class information should be surfaced contextually in Overview and Academic rather than creating unnecessary standalone tabs unless content volume requires it.

### Priority implementation order
**P0**
- Approved-course-only My Courses.
- Real course detail/workspace route.
- Course overview.
- Course schedule.
- Course announcements.
- Course files.
- Professor/TA identities.
- Course-specific grades and attendance.

**P1**
- Course/group Messaging integration.
- Student-group/section integration.
- Virtual classes.
- Course notification deep links.
- Attendance warning summary.

**P2**
- Full quizzes/assignments/online assessment domain after backend design.
- Rich course analytics only if they serve a real student need.

### Current status
🟡 Backend foundations are substantial, but the student Course Workspace itself is largely missing

---

## 8. Messaging

### Product goal
Provide one unified university messaging system for direct and group communication across students, professors, TAs, advisors, courses, and communities.

### Current implementation observed
The messaging module is real and database-backed.

Working today:
- Conversation list.
- Direct and group conversation rendering.
- Text-message sending.
- Message pagination / load older.
- Conversation pagination.
- Last-read tracking.
- Unread indicator.
- Member-scoped RLS.
- Sender identity in group conversations.
- Responsive split-pane layout on wider screens.

The database already supports more than the current UI:
- `media_url`
- `reply_to_id`
- message `status`
- edit/delete fields
- `message_reactions`
- realtime publication for `messages` and `conversations`

### Major gaps

#### No new-conversation flow
There is no current client flow to:
- find a university member,
- start a direct conversation,
- create a group,
- select members,
- attach a conversation to a course/community.

The RLS/schema allow creator-owned conversation creation and membership insertion, but the client repository has no creation API.

**Decision:** add a controlled conversation-creation workflow instead of relying on pre-created rows.

#### Realtime not wired in client
The database publication includes messages/conversations, but the current UI still uses explicit refresh/provider invalidation.

**Decision:** add realtime subscriptions to the active conversation and conversation list.

#### Media / voice
The data model has `media_url`, but `sendMessage()` only accepts text.

**Decision:** add secure media attachments later through the existing conversation-scoped storage rules.

Agreed target includes:
- images/files,
- voice recordings/messages,
- upload progress,
- file/type limits,
- secure cleanup.

#### Replies
Schema and validation support `reply_to_id`, but the current UI does not expose reply selection or reply preview.

**Decision:** implement reply UI using the existing field; do not create a parallel reply model.

#### Reactions
`message_reactions` exists in the database, but no client UI/repository flow uses it.

**Decision:** optional P1 feature after realtime/replies/media are stable.

#### Status / receipts
The schema has message statuses, but the current UI only renders content/time.

Target:
- sent,
- delivered where technically meaningful,
- read,
- edited/deleted state.

Do not fake delivery/read state if the backend has not recorded it.

### Course integration
Messaging must be the single chat engine used by Course Workspace.

Target course behavior:
- official course conversation where applicable,
- section/group conversations,
- professor/TA contact paths,
- membership derived from approved course/section relationships,
- removal/access updates when enrollment changes.

Do not restore a separate `ProfessorChatScreen`.

### Community integration
Communities may expose a community/group conversation where needed, but should reuse Messaging rather than implement another chat system.

### Permission/security direction
Current member-scoped message RLS is a strong base.

Creation flow must additionally enforce:
- eligible user/member types,
- course/community membership where scoped,
- creator/admin membership rules,
- no arbitrary addition to protected academic groups,
- server-authoritative membership for official course conversations.

### Keep / merge / remove decisions
- **Keep:** ConversationListScreen.
- **Keep:** ConversationThreadScreen.
- **Remove/retire:** standalone ProfessorChat after migration.
- **Add:** new-conversation/member discovery flow.
- **Add:** realtime.
- **Add:** reply/media/voice/status features incrementally.
- **Integrate:** Course Workspace and Communities into the same messaging backend.

### Current status
🟡 Strong database/RLS foundation and usable text chat; creation, realtime, media, replies, and product integration are incomplete

---

## 9. Communities / Student Life

### Product goal
Create a real student-life/community layer for official and interest-based university groups, separate from course delivery.

Examples include:
- ICPC / problem solving.
- College clubs.
- Specialization communities.
- Academic interest groups.
- Official student activities.

### Current implementation observed
The current `ForumsScreen` only lists active forums with:
- name,
- description,
- category icon.

The list items do not open a forum/community experience.

The repository already has:
- `getForums()`
- `getForumPosts()`
- `createPost()`

The database also has:
- `forums`
- `forum_posts`
- `student_groups`
- `group_members`

However, these currently represent different concepts and are not unified into a complete Communities product.

### Product separation

#### Course groups
`student_groups.course_id` and `group_members` are academically scoped groups.

**Decision:** course groups belong to **Course Workspace**, not the general Communities catalog.

#### Student-life communities
General communities should represent clubs/interest/college/specialization communities.

**Decision:** rebuild the current Forums concept into **Communities** rather than keeping a read-only forum list.

### Required community model
A complete community should support:
- identity/name/description/avatar/banner,
- official vs student-created status if allowed,
- college/department/specialization scope,
- eligibility rules,
- membership state,
- join/request/leave behavior,
- member roles/admin/moderator,
- community posts/feed,
- pinned announcements,
- optional unified Messaging group,
- moderation/reporting,
- active/inactive/archive state.

### Current forum limitations
- No community detail screen.
- No forum-post list screen exposed from ForumsScreen.
- No join/leave membership workflow.
- No member directory.
- No moderation UI.
- No community discovery/filtering.
- No relationship to college/department eligibility in the current forum model.
- No community-specific chat integration.

### Forums vs Communities decision
**Decision:** do not keep both as competing top-level concepts.

Recommended direction:
- Rename/rebuild `ForumsScreen` -> `CommunitiesScreen`.
- Keep/reuse forum-post infrastructure only if it fits the final community feed model.
- Extend or replace the current `forums` table with proper community identity/membership data.
- Keep academic `student_groups` course-scoped and separate.

### Discovery target
Student should be able to browse:
- My Communities.
- Recommended/eligible Communities.
- College communities.
- Department/specialization communities.
- Official university clubs.

Search/filter should be added only when the volume justifies it.

### Membership
Membership must be server-authoritative.

Target states:
- joined,
- eligible to join,
- request pending if approval is required,
- not eligible,
- blocked/removed where moderation requires it.

Do not infer community membership from simply viewing a forum.

### Posts
Community posts should support:
- author identity,
- text/media where appropriate,
- pinned posts,
- comments/replies,
- moderation,
- permissions based on membership/role.

Where practical, reuse the social-feed interaction patterns rather than building an entirely different post system.

### Keep / merge / remove decisions
- **Replace/rebuild:** ForumsScreen as Communities.
- **Keep separately:** course-scoped `student_groups` inside Course Workspace.
- **Reuse selectively:** forum-post backend pieces.
- **Do not keep:** a dead-end forum list that cannot be opened.
- **Add:** community membership and detail flow.
- **Integrate optionally:** Messaging for community group chat.

### Current status
🔴 Product experience not implemented yet; only partial forum/group backend primitives exist

---

## 10. Product Architecture — Two-App Split

### Status / execution rule
This section is a **future architecture decision only**.

Current reality:
- Only the current Horus application exists today.
- A separate Horus Admin App has **not been created yet**.
- The existing codebase must continue to be treated as the current working application during this audit.

AI/automation rule:
- Do **not** create, split, migrate, rename, or reorganize the repository into two apps automatically because this section exists.
- Do **not** assume an Admin App already exists.
- Do **not** move current screens/features out of the existing app until the user explicitly starts the future Admin App implementation phase.
- Continue auditing and improving the current app normally.
- Use the two-app split only as a **classification/planning target** when deciding which future app should own a feature.
- Any actual repository split, new app scaffolding, auth-boundary implementation, or screen migration requires an explicit user instruction.

### Decision
Horus is planned to be split in the future into **two separate applications** that use the same authoritative academic data source while maintaining separate privileged admin authentication boundaries.

### App A — Horus User App
Audience:
- Visitors / guests.
- Students.
- Professors / lecturers.
- Teaching assistants and ordinary teaching staff.
- Other non-administrative university users that need normal academic or communication workflows.

Primary responsibilities:
- Public/university/college browsing for visitors where allowed.
- Authentication and account activation.
- Home / Social Feed.
- Student Dashboard / Academic Hub.
- My Courses / Student Course Workspace.
- Professor Course Workspace.
- Schedule.
- Attendance.
- Grades / Academic Record.
- Exams / assessments.
- Registration.
- Advisor review when the advisor role is part of the academic workflow.
- Messaging.
- Communities.
- Notifications.
- Digital ID.
- Profile / Settings / Security.
- Student Finance / Payment / Invoices.
- Teaching actions such as course materials, announcements, grades, attendance, TA/course-group management, and lecture changes when permitted.

### App B — Horus Admin App
Audience:
- Admin.
- Super Admin.
- Trusted university operations / privileged management roles.
- Internal developer/operations access only where explicitly required.

Primary responsibilities:
- User/account administration.
- Role and permission assignment.
- College/department/course master-data CRUD.
- Semester and academic-structure administration.
- System-wide scheduling/configuration tools.
- Finance administration: invoice generation/management, payment reconciliation, university billing rules.
- Administrative registration exceptions/overrides where policy permits.
- Institutional content management.
- Moderation and abuse-management tools.
- Audit/security/admin reporting.
- System settings and operational configuration.
- Other high-privilege actions that ordinary students/faculty should never receive in the User App.

### Important role rule
A person's job title does not by itself decide which app owns a feature.

Use **task sensitivity**:
- Teaching/academic interaction -> User App.
- System administration / institutional configuration / privileged CRUD -> Admin App.

Examples:
- Professor entering grades -> User App.
- Professor uploading course materials -> User App.
- Academic advisor reviewing a student's registration -> User App, if this is a normal academic duty.
- Creating/deleting university roles -> Admin App.
- Creating a college/department/course master record -> Admin App.
- Assigning system-wide permissions -> Admin App.
- Generating/adjusting official student invoices -> Admin App.
- Student viewing/paying their invoice -> User App.

A person with both academic and administrative responsibilities may use both apps, but the Admin App must use a **separate privileged identity/authentication boundary** from the normal User App account.

### Backend and identity architecture
Both apps may share the **same authoritative academic data source**, but they must **not share the same authentication boundary or credentials for privileged administration**.

#### User App identity
Used by:
- students,
- professors,
- TAs,
- ordinary staff,
- guests/visitors where applicable.

Compromise of a User App account must **not** grant the attacker an authentication path into the Admin App.

#### Admin App identity
Admin access must use a **separate privileged identity/account**, even when the same human is also a professor or staff member.

Rules:
- Do not reuse the professor/student User App password as the Admin App credential.
- Admin eligibility must be explicitly provisioned by trusted operations.
- Require phishing-resistant MFA where possible (passkey/WebAuthn/security key preferred; TOTP as fallback).
- Require recent re-authentication for destructive/sensitive actions.
- Consider trusted-device / managed-device restrictions for privileged roles.
- Record admin logins and privileged actions in an audit trail.
- Lock or revoke admin identity independently from the normal university user account.

A professor who is also an administrator therefore has:
- normal User App identity for academic work,
- separate Admin App identity for privileged administration.

Stealing the User App email/password alone must not be sufficient to authenticate to the Admin App.

### Data/backend separation
The academic/business data may remain in the main Supabase data source, but privileged admin writes should be mediated through a trusted backend boundary.

Preferred architecture:
- User App -> normal Supabase Auth + RLS/RPC.
- Admin App -> separate privileged authentication boundary.
- Admin App privileged actions -> trusted backend/Edge Function/API.
- Trusted backend -> main database using server-side credentials and explicit authorization checks.

This provides stronger isolation than putting `service_role` or any database master secret inside the Admin App.

### Security rule
The Admin App must **never** contain a Supabase `service_role`, database password, or other master secret.

UI hiding is not an authorization boundary, and possession of a normal university account must never be accepted as proof of admin authority.

### Codebase structure target
Prefer a monorepo/shared-code architecture rather than two duplicated projects.

Suggested structure:

```text
apps/
  horus_user/
  horus_admin/

packages/
  horus_core/
  horus_auth/
  horus_data/
  horus_design_system/
  horus_models/
```

Shared packages may contain:
- models/contracts,
- Supabase client abstractions,
- authentication primitives,
- design tokens/components,
- localization primitives,
- common validation.

App-specific navigation, screens, and privileged workflows remain isolated.

### Existing screen migration implications
Likely User App:
- Home / Feed.
- College / University browsing.
- Student Dashboard.
- Courses / Course Workspace.
- Professor Dashboard / Professor Course Workspace.
- Schedule / Attendance / Grades.
- Registration.
- Advisor approval where it is a normal academic function.
- Messaging / Communities.
- Finance viewing/payment.
- Profile / Settings / Notifications.

Likely Admin App:
- Control Dashboard, if retained.
- Role/user administration.
- Institutional master-data CRUD.
- System-level course/semester setup.
- Dean/admin assignment tools when they are institutional administration rather than ordinary academic work.
- Finance/invoice administration.
- Global moderation.
- Audit/security/system configuration.

The final mapping should be completed screen-by-screen during the remaining audit.

### Developer role caution
"Developer" should not be treated as a normal university business role unless there is a real operational need.

Preferred:
- keep developer/ops privileges internal,
- minimize production access,
- use auditable privileged operations,
- avoid broad permanent superuser access from a mobile/desktop client.

### Benefits of the split
- Smaller, clearer User App.
- Lower chance of exposing dangerous admin controls to ordinary users.
- Cleaner navigation and product identity.
- Easier security review.
- Easier release/testing scope.
- Admin UX can optimize for tables, bulk actions, review queues, and desktop workflows without compromising the student/faculty experience.

### Risks to avoid
- Duplicating the same business rules in both apps.
- Forking models and API contracts.
- Using different authorization logic between apps.
- Treating the Admin App as trusted merely because it is a separate executable.
- Embedding privileged backend secrets in the Admin App.

### Current status
🟦 **Future architecture agreed, not implemented yet.** Current work remains on the existing Horus app until an explicit split/build instruction is given.

---

## 11. Visitor Experience / Onboarding / Public University Browsing

### Product goal
Provide a clear public/visitor path into Horus so a person can explore the university, colleges, departments, and public academic information without being forced into a student login flow.

### Current implementation observed
- `SplashScreen` correctly resolves the authenticated user's initial destination after auth loading finishes.
- `WelcomeScreen` is visually complete, but both primary actions currently lead to `/login`.
- `CollegesScreen` displays the college directory from static local `allColleges` data and opens `/college-portal`.
- College/departments/staff screens are split across overlapping onboarding/institutional flows.
- Academic staff directory already uses real profile-directory data when a valid college ID is available.
- Department detail uses real institutional department data and rating summary where available.
- Rating/review screens are incomplete: `SubmitRatingScreen` explicitly reports reviews unavailable, while `StaffRatingDetailScreen` still presents a rate action and expects map-shaped placeholder-style staff data.

### Visitor entry decision
The public experience should not present two buttons that perform the same action.

**Decision:** Welcome should have two distinct primary paths:
- **Sign in / University account** -> Login.
- **Explore Horus University** -> public visitor browsing.

A visitor should be able to browse public institutional content without creating an account.

### Public visitor scope
Visitors may access only public/non-sensitive information such as:
- University overview.
- Colleges.
- Departments/programs.
- Public leadership and academic-staff profiles where officially published.
- Vision/mission/history.
- Public achievements, news, activities, and contact/location information once backed by trusted data.

Visitors must not receive access to:
- student records,
- course private workspaces/materials,
- messaging,
- grades,
- attendance,
- registration,
- invoices/payment records,
- internal groups,
- privileged profile-directory fields.

### College directory / portfolio duplication
The current visitor/onboarding college flow overlaps with `CollegePortalScreen` and older onboarding detail screens.

**Decision:** converge on one public institutional hierarchy:
`University -> Colleges -> Departments -> Public staff/leadership`.

Do not maintain separate duplicated college-detail products for onboarding vs authenticated users.
The same public institutional source of truth should be reusable before and after login, with authenticated-only actions layered on top where relevant.

### Static college data
`CollegesScreen` currently depends on `allColleges` / local static college metadata.

**Decision:** static assets may remain for presentation fallbacks (theme/image), but authoritative college identity/content should move to the institutional backend already used elsewhere.

Avoid duplicated names, establishment dates, departments, and leadership information in local Dart constants when the backend owns the same data.

### Academic staff directory
The current `AcademicStaffScreen` uses real directory data and role filtering.

**Decision:** keep the public staff-directory concept, but define a public-safe profile contract.
Only fields explicitly approved for public display should be queryable before login.
Do not expose internal contact, identity, role-assignment, or operational fields merely because they exist in `profiles`.

### Staff ratings / reviews
The current rating experience is inconsistent:
- detail UI shows rating metrics and a "Rate this Professional" action,
- submission UI states reviews are unavailable,
- no complete trusted review workflow is currently implemented.

**Decision:** hide/remove staff-rating submission and rating-detail routes from the production visitor experience until a real product policy and backend exist.

If ratings are introduced later, require:
- authenticated eligible reviewers,
- one clear review policy,
- abuse/moderation controls,
- duplicate/self-rating prevention,
- auditability,
- privacy and staff-governance approval,
- real database-backed aggregates/reviews.

Do not show fabricated/default ratings or actions that cannot complete.

### Splash / startup
`SplashScreen` has real auth-state routing and should remain.

Improvement target:
- keep startup deterministic,
- avoid artificial delay beyond what is necessary for branding/auth resolution,
- authenticated users should bypass visitor onboarding,
- unauthenticated users should land on the Welcome/Public entry point.

### Transition screen
The generic transition screen is not a product destination by itself.

**Decision:** keep only where it provides a real locale/refresh/navigation transition; do not use it to hide slow or unclear routing logic.

### Keep / merge / remove decisions
- **Keep:** Splash.
- **Keep and redesign action hierarchy:** Welcome.
- **Keep:** public Colleges discovery, but make it backend-driven.
- **Merge:** duplicate college/onboarding detail flows into the canonical College Portal / institutional hierarchy.
- **Keep:** public-safe Academic Staff directory.
- **Hide/remove for now:** staff rating submission/detail experience until genuinely implemented.
- **Keep conditionally:** TransitionScreen only for real transition use cases.

### Priority implementation order
**P0**
- Add a real **Explore University** visitor path from Welcome.
- Make Login and Explore distinct actions.
- Define public route guard rules.
- Reuse canonical College Portal/institutional backend for visitor browsing.
- Remove/hide incomplete staff-rating actions.

**P1**
- Replace static college authority data with backend records.
- Add public-safe department/staff navigation.
- Add public achievements/news/contact data when authoritative sources exist.

### Current status
🟡 Public browsing pieces exist, but the visitor journey is not yet coherent and contains duplicated/static/incomplete flows.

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


---

## 12. Support / Help / Shared Service Flows

### Product goal
Provide a secondary Help & Support area for students, professors, staff, and visitors without presenting non-functional support actions as complete features.

### Current implementation observed
- `SupportScreen` exists at `lib/features/shared/presentation/screens/support_screen.dart`.
- It currently shows four visual support categories: email support, student affairs, financial aid, and library.
- The category cards have no navigation or action handlers; they are presentation-only.
- Contact details are hard-coded in the client:
  - `support@hue.edu.eg`
  - `19XXX`
- The `/support` route exists in `shared_routes.dart`.
- The route inventory associates Support with `support.submit`, but the current client does not implement ticket submission.
- The canonical database contract explicitly states that there is **no active `support_tickets` table and no active ticket-submission flow**.
- Legacy reset SQL still contains a defensive `DROP TABLE IF EXISTS public.support_tickets`, which must not be interpreted as evidence that the table currently exists.
- Tutorials remain a separate shared route, but the Student Hub decision is still to remove Tutorials from primary navigation until real help content exists.

### Decisions
- **Keep Support**, but as a secondary destination under **Settings / Help**, not as a primary Student Hub feature.
- Do not present the existing four category cards as actionable services until they have real destinations/workflows.
- Hard-coded support contact data should move to authoritative backend/configuration data so university contact changes do not require an app release.
- Do not build UI that claims ticket creation, assignment, replies, or status tracking until the backend contract exists.
- When the university support workflow is implemented, the target Help Center should support:
  - Create support ticket.
  - Category/department routing.
  - Ticket status.
  - Replies/history.
  - Attachments where required.
  - Assignment/escalation on the administrative side.
  - Student/user-visible ticket history.
- Any future ticket system must have explicit RLS/authorization and audit rules before client actions are enabled.
- `support.submit` should be reviewed when the real backend workflow is designed; a permission name alone is not sufficient evidence of an implemented capability.
- Existing contact-only support can remain available meanwhile, but labels should clearly communicate that these are contact channels rather than interactive ticket functions.

### Current status
🟡 Partially achieved / contact information only; transactional support workflow not implemented.


---

## 13. Notifications / About / Privacy / Tutorials

### Notifications

#### Current implementation observed
- Notifications are loaded from Supabase through `notificationControllerProvider -> SharedRepository.getNotifications(userId)`.
- Per-notification read state is persisted through `markAsRead(id)`.
- `Mark all as read` is persisted through the repository as well.
- The current UI supports loading, empty, error, unread styling, and broad visual categories.
- Tapping a notification currently marks it as read, but does **not** navigate to the related course, invoice, message, security event, or academic item.
- The current client maps backend notification type into broad client categories, so richer product-specific routing/context is not yet present.

#### Decision
- **Keep Notifications as a real product feature.**
- Add deep-link/navigation metadata so notifications can open their source object when appropriate.
- Target categories should align with real university events, including academic, finance, registration, messaging/community, and security.
- Realtime/push delivery should be treated separately from the in-app notification inbox and must be implemented explicitly rather than assumed.
- Notification preferences must control real server/client behavior before exposing detailed toggles.

### About

#### Current implementation observed
- The About screen is informational and local/static.
- It displays:
  - Horus Portal.
  - Hard-coded version `v1.0.0`.
  - Horus University.
  - `GT-AXE Team`.
  - Flutter / Dart.
  - Supabase.
  - A static copyright line.

#### Decision
- Keep About as a secondary Settings item.
- App version/build should come from application package metadata rather than a hard-coded display string.
- Technical stack details are optional product information and should not be treated as authoritative university content unless intentionally approved.
- University/legal ownership wording must be reviewed before release.

### Privacy Policy

#### Current implementation observed
- The Privacy Policy is stored as hard-coded Arabic and English strings in the Flutter source.
- The screen claims specific data practices, security controls, user rights, and sharing rules.
- It contains hard-coded contact/location data, including a privacy email and a Cairo address.
- It shows a hard-coded "last updated" label.

#### Decision
- **Do not treat the current text as the final legal privacy policy.**
- Privacy/legal content must be approved by the university/legal owner before production release.
- Move policy content to an authoritative remotely maintainable source or managed configuration/CMS so legal updates do not require an app binary release.
- The UI must not make guarantees such as deletion/export rights, third-party sharing rules, or security claims unless those guarantees are actually supported by university policy and implementation.
- Contact information and last-updated date must be authoritative, not hard-coded placeholders.
- Keep the Privacy Policy route, but classify its current content as draft/product placeholder pending formal approval.

### Tutorials

#### Current implementation observed
- Tutorials are three hard-coded cards:
  - Navigating Horus.
  - Degree Planning.
  - E-Payment Guide.
- The play icon has no tap handler and no video/content destination.
- No tutorial content, playback, progress, or help article workflow is implemented.

#### Decision
- Remove Tutorials from primary navigation.
- Do not present the current screen as a functioning tutorial center.
- If help content is added later, merge it into the broader **Help Center** rather than maintaining a separate empty Tutorials product.
- Future help content may include searchable articles, contextual guides, videos, and FAQs, but only when real content is available.

### Current status
- Notifications: 🟡 Real backend feature, incomplete action/deep-link experience.
- About: 🟡 Informational screen, requires dynamic metadata and release-content review.
- Privacy Policy: 🔴 Current text is not production-authoritative legal content.
- Tutorials: 🔴 Presentation-only placeholder; remove from primary navigation.


---

## 14. Specialization / Department Projects

### Product goal
Give authenticated students and academic staff a trustworthy view of projects that belong to their department, without presenting the current read-only catalog as a full project collaboration workspace.

### Current implementation observed
- `SpecializationProjectsScreen` resolves the signed-in user's `departmentId` from the canonical auth profile.
- If no department is assigned, the screen shows an empty/no-project state.
- Projects are loaded from Supabase through `AcademicRepository.getDepartmentProjects(departmentId)`.
- The repository queries the real `department_projects` table and returns:
  - project id,
  - department id,
  - Arabic/English title,
  - Arabic/English description,
  - status,
  - creation date.
- The UI currently renders read-only project cards with title, description, status, and creation date.
- There is no project detail route, membership, supervisor assignment, files, milestones, submissions, comments, chat, or project actions in the current client.
- The current database model is also intentionally minimal and does not contain those collaboration concepts.

### Security / authorization observed
- `department_projects` has RLS enabled and forced.
- Authenticated users may read projects only when their profile belongs to the same department, or when they can manage that department.
- Create/update/delete is restricted through `can_manage_department(department_id)`.
- Therefore the main current gap is product depth, not an open client-side authorization bypass.
- The route inventory currently associates `/specialization-projects` with course permissions, but the real database authorization is department-scoped; route permission metadata should be aligned with the actual backend contract instead of implying course enrollment controls access.

### Decision
- **Keep the feature**, but define it accurately as a **department project catalog** in the current version.
- Keep it as a **secondary academic/department destination**, not a primary Student Hub destination.
- Do not describe the current screen as a project workspace or collaboration system.
- Do not invent project members, supervisors, deadlines, progress, submissions, or files in the UI until the backend owns those concepts.
- Preserve department-scoped access.
- Department-level create/edit/archive actions are privileged academic/administrative operations and must remain protected by backend authorization; UI visibility alone is never sufficient.
- Project status should continue to come from the backend contract (`active`, `completed`, `paused`, `cancelled`).

### Future expansion, only if Horus needs real project collaboration
A later project workspace may add explicit backend entities for:
- project members / teams,
- supervisor or mentor assignment,
- academic year / semester,
- project category/type,
- milestones and deadlines,
- deliverables/submissions,
- shared files,
- announcements/comments,
- optional Messaging integration,
- archival/history and audit events.

These are **future product additions**, not features that should be fabricated from the current `department_projects` table.

### Keep / merge / remove decision
- **Keep:** backend-driven department project list.
- **Keep:** bilingual project title/description and backend lifecycle status.
- **Improve:** empty/error/loading states and navigation placement.
- **Align:** route permission metadata with department-scoped authorization.
- **Do not add yet:** collaboration/workspace actions without a real backend contract.
- **Future:** a dedicated Project Workspace only after its domain model and permissions are designed.

### Current status
🟡 Real backend-backed feature, but currently only a read-only department project catalog; collaboration/workspace behavior is not implemented.


---

## 15. Academic Records / Progress / Schedule / Attendance

### Product goal
Keep the student's official academic information complete and easy to understand without scattering the same grade data across multiple unrelated navigation destinations.

### Current implementation observed

#### Grades
- `GradesScreen` uses the real `studentGradesProvider`.
- It shows a compact course result list with course identity, semester, credit hours, and published letter grade.

#### Subject Results
- `SubjectResultsScreen` uses the same real `studentGradesProvider`.
- It adds the detailed grade breakdown: coursework, midterm, practical, final exam, and total.
- It is therefore a detailed view of the same grade domain rather than an independent backend product.

#### Transcript
- `TranscriptScreen` uses the same real grade source.
- It groups published course results by semester and provides the student's historical academic journey.

#### Academic Progress
- `AcademicProgressScreen` uses `academicSummaryProvider`, which derives academic summary information from the student's real grade data.
- It currently presents cumulative GPA and recorded credits when published grade data exists.

#### Action Plan
- `ActionPlanScreen` is backed by the real `action_plan_items` table.
- The student may read their own plan.
- RLS allows an eligible advisor/reviewer to manage the plan only when the advisor permission contract is satisfied.
- This is an advising workflow, not simply another grades screen.

#### Daily Schedule
- The student schedule is built from the student's course registrations and the real `schedules` table for the current semester.
- Schedule access is course-scoped by backend authorization.

#### Exam Schedule
- `ExamScheduleScreen` reads the real `exam_schedules` data for the selected/current semester.
- Backend read access follows course access.

#### Attendance
- `AttendanceScreen` uses the real student attendance provider and paginated attendance records.
- Student reads are owner-scoped and require the attendance read capability.
- Teaching/management access is separately protected by backend permissions and course scope.

### Consolidation decision

#### Academic Records Hub
Keep the information from:
- Grades,
- Subject Results,
- Transcript,
- Academic Progress,

but converge them into a coherent **Academic Records** experience instead of treating all four as equal standalone destinations.

Recommended information architecture:
- **Overview** -> cumulative GPA, recorded/earned credits, summary.
- **Current Results** -> current/published course results.
- **Course Detail** -> component breakdown for a selected course.
- **Transcript** -> semester-by-semester official history.

The existing screens may remain as implementation routes during migration, but navigation should present one academic-records concept.

### Action Plan decision
- **Keep Action Plan**, but place it under **Academic Advising / Student Planning**, not inside the grade/transcript hierarchy.
- Student view remains read-only unless a specific student action is deliberately designed.
- Advisor edits remain backend-authorized and auditable.
- Do not merge advisor recommendations into general grades merely because both are academic data.

### Schedule decision
- **Keep Daily Schedule** and **Exam Schedule** as real features.
- Present them through one broader **Schedule** area with clear subviews for classes and exams.
- Course Workspace may also surface the course-specific schedule/exam information, while the global Schedule area remains the cross-course aggregate.

### Attendance decision
- **Keep Attendance**.
- Maintain a global attendance summary/history for the student.
- Also expose course-specific attendance inside the Student Course Workspace so the student can understand attendance in context.
- Do not duplicate or fork attendance data; both views must use the same backend source.

### Security decisions
- Published-grade visibility must continue to be enforced by backend RLS; the UI must not expose unpublished student grades.
- Detailed grade component screens must not bypass the same grade authorization used by summary screens.
- Attendance remains owner/course/role scoped according to backend policy.
- Action-plan management remains advisor scoped; a student-facing route must not imply edit authority.
- Schedule/exam visibility must continue to derive from actual course access.

### Keep / merge / remove decisions
- **Keep:** all official academic data sources.
- **Merge navigation:** Grades + Subject Results + Transcript + Academic Progress -> Academic Records.
- **Keep separately:** Action Plan under Advising.
- **Merge navigation:** Daily Schedule + Exam Schedule -> Schedule.
- **Keep:** Attendance, with both global and course-context views.
- **Remove later:** redundant top-level navigation entries after the consolidated hubs exist; do not delete working backend-backed routes before replacements are complete.

### Current status
🟡 Core academic records, action plan, schedules, exams, and attendance are backed by real data; the main remaining problem is fragmented information architecture and duplicated navigation around the grade domain.

---

## 16. Legacy Routes / Navigation Consolidation

### Product goal
Keep navigation aligned with the product decisions already recorded in this document, remove duplicate entry points, and prevent legacy or placeholder routes from being treated as independent features.

### Current implementation observed

#### Home / Feed compatibility
- `/feed` is the current Feed root and primary destination.
- `/home` is an admission-guarded compatibility redirect to `/feed`; the `HomeScreen` widget is retired.
- The two paths do not represent equal first-class navigation entries.

#### Welcome duplication
- `/` and `/welcome` both render the same `WelcomeScreen`.
- This is a route alias rather than two different product screens.

#### Professor Chat
- `/professor-chat` remains a compatibility surface into the shared Messages conversation flow; it is not a separate professor messaging workflow.
- The canonical Messaging product already exists at `/conversations` and `/conversations/:conversationId`.

#### Forums
- `/forums` is still registered and reads the existing forums list.
- The current screen only lists forum records and does not open a complete community experience.
- This conflicts with the earlier product decision that the old Forums concept should become a future unified Communities experience rather than remain a separate product beside Messaging.

#### Tutorials
- `/tutorials` is still registered even though the current screen is static presentation-only content with no playable/openable tutorial behavior.
- Earlier product review already decided that Tutorials should leave primary navigation and later merge into a real Help Center only when real content exists.

#### Biometrics route naming
- `/biometrics` opens the generic `SecurityScreen`.
- Biometric authentication is not currently implemented as a complete backend/device security feature.
- The route name therefore overstates the feature and is inconsistent with the actual screen.

#### Academic route fragmentation
- `/grades`, `/subject-result`, `/transcript`, and `/progress` remain separate implementation routes.
- These routes use the same academic-record domain and are already planned to converge under one Academic Records experience.
- `/schedule` and `/exam-schedule` are similarly separate implementation routes that should be presented under one Schedule area.
- Working routes should not be deleted before consolidated replacement navigation exists.

#### Specialization Projects permission metadata
- `/specialization-projects` is currently mapped in the route guard to course permissions.
- The real data authorization is department-scoped in the backend.
- Route metadata should be aligned with the real department authorization contract rather than implying course enrollment is the security boundary.

### Decisions

#### Canonical routes
- **Canonical social destination:** `/feed`, as declared by the current primary-destination and route-domain contracts.
- Keep `/home` as a guarded compatibility redirect to `/feed` while preserving its legacy admission check.
- Keep only one canonical Welcome destination; `/welcome` may remain temporarily as a compatibility alias but should not appear as a separate product destination.

#### Messaging consolidation
- Retire `ProfessorChatScreen` as a separate product.
- Professor/student/course/community messaging must use the unified Messaging system.
- `/professor-chat` should eventually redirect into the canonical conversations flow or be removed after callers are migrated.

#### Community consolidation
- Do not maintain Forums and Communities as two separate products.
- Remove `/forums` from primary navigation.
- Keep legacy forum data only as migration/reference data until the future Communities domain is explicitly designed and implemented.
- Do not fabricate a Community detail/feed workflow from the current list-only screen.

#### Tutorials / Help
- Remove `/tutorials` from primary navigation.
- Keep the current route only temporarily if needed for compatibility while callers are removed.
- Future tutorials belong inside a real Help Center with actual articles/videos/actions.

#### Security route naming
- Do not advertise `/biometrics` as a real biometric feature.
- The current Security screen should be reached through a neutral security/account-security destination.
- A true biometrics route should only exist after device authentication behavior, persistence, failure handling, and security policy are implemented.

#### Academic consolidation
- Navigation should expose **Academic Records** rather than four equal grade-related destinations.
- Navigation should expose **Schedule** with class/exam subviews rather than two equal top-level destinations.
- Existing implementation routes may remain temporarily during migration.
- Remove legacy top-level entries only after consolidated destinations fully preserve functionality.

#### Route authorization
- Client route permissions are a navigation convenience only; Supabase RLS/RPC remains the security authority.
- Route permission metadata must describe the same domain boundary enforced by the backend.
- Fix the specialization-projects route metadata so it no longer implies course permissions control department-project access.

### Keep / merge / remove decisions
- **Keep:** `/feed`, canonical Messaging routes, account/security, real academic data routes during migration.
- **Merge:** grade/progress/transcript destinations into Academic Records navigation.
- **Merge:** class + exam schedule into one Schedule navigation area.
- **Compatibility redirect:** `/home` to `/feed`.
- **Retire separate feature:** `/professor-chat`.
- **Remove from primary navigation:** `/forums`, `/tutorials`.
- **Rename/reframe:** `/biometrics` to neutral security until actual biometrics exists.
- **Compatibility only:** duplicate Welcome route until callers are migrated.
- **Align:** route permission metadata for department projects with the backend authorization model.

### Implementation rule for AI agents
This section is a product/navigation decision record, not authorization to perform a broad route deletion refactor automatically.
- Preserve working behavior while migrating callers.
- Change one route family at a time.
- Add redirect/compatibility handling where needed.
- Update route-guard tests with every route contract change.
- Do not weaken RLS, permissions, or backend checks to make route migration easier.
- Do not implement the future separate Admin App unless explicitly requested.

### Current status
✅ Primary navigation consolidation is implemented: ARCH-7 removed active dashboard screens and preserved guarded compatibility redirects. Remaining compatibility/detail routes and future academic/community consolidation remain documented debt; `/feed` is canonical and `/home` redirects to it.

---

## 17. Student Digital ID / Identity Card

### Product goal
Keep the Digital ID as a fast student identity surface backed only by trusted authenticated profile data. Do not present visual identity features as verification features unless a real verification contract exists.

### Current implementation observed
- `DigitalIDScreen` reads the canonical authenticated `auth.profile`; it does not trust route-provided identity fields.
- The current card displays the student's name, roles, and `studentId`.
- When the authenticated profile or `studentId` is missing, the full Digital ID screen shows an unavailable state instead of fabricating an identifier.
- Existing widget tests explicitly verify that a missing identifier does not fall back to a fake value and that the identity surface remains usable at 320 px with large text in English and Arabic.
- Historical dashboard-card finding: the active dashboard screens have since been removed by ARCH-7. Digital ID now lives under Profile / More; the old dashboard-card parity item is no longer a current screen requirement.
- `DigitalIDScreen.studentData` and the `state.extra` map passed by `/digital-id` are currently unused by the identity rendering path.
- Translation resources contain labels for QR, share, download, verification, and themes, but the current implementation does not provide a real QR verification flow, signed credential, expiry, revocation, or verification endpoint.
- Route permission metadata currently protects `/digital-id` with `courses.enroll`, which is a course-enrollment capability rather than the actual identity/profile authorization boundary.

### Decisions

#### Canonical identity source
- Keep `auth.profile` as the only client-side source for the signed-in user's Digital ID.
- Do not accept student name, identifier, role, college, or identity status from navigation extras as authoritative identity data.
- Remove the unused `studentData` / route-extra identity parameter after callers are confirmed migrated.

#### Eligibility and UI consistency
- The Digital ID is a student identity function, not a generic profile card.
- Only expose an active Digital ID entry point when the authenticated account has the required student identity record/identifier.
- Profile / More entry points and the full Digital ID screen must use a consistent eligibility rule so a user cannot see an incomplete `—` card that opens an unavailable screen.
- Non-student or incomplete profiles should receive a neutral unavailable/not-issued state rather than a fabricated card.

#### Verification / QR
- Do **not** add a decorative QR code that simply encodes raw student PII or the student number.
- A future scannable ID must use a backend-issued, verifiable credential or signed short-lived token with expiry/revocation behavior and minimal disclosed data.
- Verification must occur against a trusted university backend/RPC/endpoint; the visual card alone is not proof of identity.
- QR/share/download controls remain hidden until that verification contract is implemented end-to-end.

#### Security and privacy
- The client must never hold signing secrets or service-role credentials for Digital ID verification.
- Verification responses should disclose only the minimum identity/status data required for the use case.
- If screenshot/export/share support is later added, define explicitly which fields may leave the app and add user-visible privacy behavior.
- Lost/stolen account handling must be able to invalidate verification credentials independently of the decorative card UI.

#### Route authorization
- Replace the misleading `courses.enroll` route permission for `/digital-id` with an identity/profile/student-specific capability that matches the backend authorization model.
- Client route guards remain navigation convenience only; Supabase RLS/RPC or the future verification endpoint remains the security authority.

### Keep / improve / remove decisions
- **Keep:** Digital ID as a student utility under Profile / More.
- **Keep:** the current canonical `auth.profile` data source and no-fabrication behavior.
- **Improve:** Profile / More entry/full-screen eligibility parity and route permission metadata.
- **Remove later:** unused `studentData` / `state.extra` identity plumbing.
- **Do not expose yet:** QR verification, Share ID, Download ID, or verification status controls until backed by a real secure verification system.

### Implementation rule for AI agents
This section records the intended identity/security contract; it does not authorize an AI agent to invent a QR scheme, token format, cryptographic protocol, public verification endpoint, or new backend secrets.
- Preserve the current no-fabrication behavior.
- Do not encode raw student PII into a QR as a substitute for verification.
- Do not weaken route/RLS checks to make the card easier to display.
- Implement a verification feature only after its backend credential lifecycle and privacy contract are explicitly designed.

### Current status
🟡 The Digital ID is an authenticated profile-backed display, not a cryptographically/verifiably scannable university credential. Current gaps include the `courses.enroll` route gate, eligibility consistency, and unused route-extra plumbing; there is no active dashboard card after ARCH-7.

---

## 18. Final Project-Wide Audit / Execution Backlog

### Goal
Close the product audit with one canonical execution backlog. This section consolidates the remaining route, placeholder, duplication, and access-contract issues so implementation can start without reopening product decisions already completed in earlier sections.

### Final findings

#### P0 — Public institutional browsing lacks a public-safe route/data contract
**ARCH-7 reconciliation:** This execution backlog predates the completed five-domain migration. Dashboard and legacy-route recommendations below are historical where they conflict with current ARCH-1/ARCH-7 contracts. Preserve the underlying product capabilities and decisions, but do not restore active Dashboard destinations. The current canonical social path is `/feed`; `/home` is a guarded compatibility redirect.

- The product decision requires a real visitor flow for public university information.
- Current `publicRoutes` includes splash, login/recovery/guest registration, Welcome, and public appearance/transition routes.
- `/colleges-selection` and college/department/staff discovery routes are not public in the current guard.
- Anonymous users have no direct access to private institutional/member records. The intended guest exploration journey therefore cannot function end-to-end without a curated public-safe data contract.

**Decision**
- Define public-safe routes and data contracts for university/college/department/staff exploration.
- Public browsing must expose only approved institutional/public profile data.
- Grades, attendance, finance, registration, private course content, messaging, sessions, security settings, and private profile data remain authenticated.
- Do not solve this by broadly disabling the route guard.
- Backend RLS/public views remain authoritative; route visibility alone is not authorization.

#### P0 — Digital ID route permission mismatch
- `/digital-id` currently depends on `courses.enroll`.
- Digital identity eligibility is not a course-enrollment permission boundary.

**Decision**
- Replace the route capability with a student/profile identity capability aligned with backend rules.
- Apply the same eligibility condition to Profile / More entry points and the full Digital ID screen.

#### P0 — Placeholder/security-claim cleanup
The following UI currently overstates implemented functionality:
- `SecurityScreen`: biometric and 2FA controls are decorative/nonfunctional.
- `/biometrics`: route naming claims a biometric feature that is not implemented.
- Digital ID translation/content includes QR/share/download/verification concepts without a secure verification flow.
- Staff rating flow is contradictory/incomplete.

**Decision**
- Hide or neutralize unimplemented security claims until there is real behavior.
- Prefer a generic Account Security destination over `/biometrics`.
- Keep Digital ID verification controls hidden until backend-issued verification exists.
- Hide/remove staff rating entry points until rating submission/detail is implemented coherently.

#### P1 — Retire duplicate/legacy product routes
The following are compatibility/legacy routes, not separate products:
- `/home` redirects to the canonical Feed destination at `/feed`.
- `/professor-chat` duplicates the unified Messaging direction.
- `/forums` conflicts with the future unified Communities direction.
- `/tutorials` is static placeholder content.
- `/welcome` duplicates the root Welcome destination.

**Decision**
- Canonical social route: `/feed`.
- Preserve `/home` as a guarded compatibility redirect to `/feed`.
- Retire `ProfessorChatScreen`; use unified Messaging.
- Remove Forums from primary navigation; future Communities is a separate explicit implementation phase.
- Remove Tutorials from primary navigation; future help content belongs under Help/Support.
- Keep one canonical Welcome destination; use temporary redirect/alias compatibility only if needed.

#### P1 — Academic navigation consolidation
Existing implementations remain split across:
- `/grades`
- `/subject-result`
- `/transcript`
- `/progress`
- `/schedule`
- `/exam-schedule`

**Decision**
- Product navigation exposes one **Academic Records** destination for grades/transcript/progress.
- Product navigation exposes one **Schedule** destination with class/exam subviews.
- Keep old routes only during controlled migration.
- Do not remove backend-backed functionality before replacement navigation preserves it.

#### P1 — Professor workspace route-extra fragility
Several professor routes require a `ProfessorProfile` passed through `state.extra`:
- `/professor-profile`
- `/manage-tas`
- `/manage-groups`
- `/professor-chat`

Direct/deep navigation therefore falls back to "Professor profile not available" instead of resolving canonical authenticated/domain state.

**Decision**
- Long-term feature screens should resolve their required identity/course context from canonical providers/repositories or stable route identifiers.
- Do not use transient navigation extras as the authoritative source for authenticated professor identity.
- `/professor-chat` is retired instead of repaired as a standalone flow.
- TA/group management should move into the Professor Course Workspace where the selected course supplies the correct context.

#### P1 — Onboarding/institutional route-extra fragility
The current onboarding routes pass map-shaped models/colors through `state.extra` for:
- department detail
- academic staff
- college details
- college departments
- staff rating

This makes deep links/restart restoration fragile and duplicates institutional state in navigation.

**Decision**
- Canonical public/institutional routes should use stable IDs/slugs and load current data from providers/repositories.
- Visual colors or display-only objects must not be required navigation authority.
- Merge overlapping college detail flows into the canonical College Portal/institutional hierarchy.

#### P1 — Support permission mismatch
- Support currently contains static contact/help information and no ticket submission backend.
- The route is nevertheless guarded by `support.submit`.

**Decision**
- Until a real ticket system exists, Support/Help should use a read-safe access model appropriate to its actual content.
- Do not create a fake ticket action to justify the existing permission.
- If future ticket submission is added, introduce the permission/backend/RLS contract together.

#### P2 — Transition route review
- `TransitionScreen` has no confirmed independent product purpose beyond transitional navigation/locale effects.
- Search shows no clear first-class product destination requiring it.

**Decision**
- Keep only if there is a concrete transition use case after route cleanup.
- Otherwise remove the route/screen after callers are confirmed absent.
- Never use it to hide routing/loading problems that should be handled by the destination screen.

### Final Keep / Merge / Retire matrix

#### Keep
- Feed as one canonical social experience at `/feed` (`/home` remains compatibility-only).
- Student academic hub capabilities distributed across the five primary domains; no Dashboard primary destination or active dashboard screen.
- Student and professor course-context capabilities within the shared Course Workspace and approved domain routes.
- Registration/Advisor/Dean workflow.
- Authentication/Profile/Settings/Sessions.
- Digital ID with real profile-backed data only.
- Unified Messaging.
- Notifications.
- Attendance.
- Institutional/college/staff public browsing using public-safe data.
- Support/Help as a real read/help surface.
- Specialization Projects under the department-scoped model.
- Official backend-backed academic records.

#### Merge
- Grades + Subject Results + Transcript + Academic Progress -> Academic Records.
- Daily Schedule + Exam Schedule -> Schedule.
- Course groups -> Course Workspace.
- Professor/course/community chat -> unified Messaging.
- Duplicate college/onboarding detail flows -> canonical institutional hierarchy.
- Tutorials/help content -> future Help Center if real content is built.

#### Retire / hide
- Standalone Professor Chat.
- Old Forums as a separate product.
- Tutorials placeholder from primary navigation.
- Decorative biometric/2FA controls.
- Staff rating submission/detail until fully implemented.
- The retired `/home` screen/widget; keep the `/home` compatibility redirect to `/feed`.
- Duplicate Welcome route after compatibility migration.
- Unused Digital ID navigation extras.
- Any route that exists only for a placeholder screen with no product contract.

### Implementation order

#### Phase 1 — P0 correctness/security
1. Fix public-route contract for visitor browsing.
2. Fix Digital ID eligibility/route permission.
3. Remove or hide false security/verification claims.
4. Hide broken staff-rating actions.

#### Phase 2 — Route consolidation
1. Keep `/feed` as the canonical Feed root and preserve `/home` as a guarded compatibility redirect.
2. Retire standalone Professor Chat.
3. Remove Forums/Tutorials from primary navigation.
4. Normalize Security route naming.
5. Consolidate Welcome aliases safely.

#### Phase 3 — Domain navigation
1. Build Academic Records navigation shell.
2. Build unified Schedule shell.
3. Complete Student Course Workspace.
4. Complete Professor Course Workspace.
5. Move TA/group/course chat actions into course context.

#### Phase 4 — Stable navigation contracts
1. Replace map/model route extras with stable IDs where appropriate.
2. Load canonical data from repositories/providers.
3. Add deep-link/restoration tests for important destinations.
4. Keep route-guard tests synchronized with every route change.

#### Phase 5 — Feature completion
1. Messaging realtime/start-conversation/media/replies.
2. Communities as a deliberate future product.
3. Help Center only when real content exists.
4. Secure Digital ID verification only after backend credential design.

### AI-agent execution rule
The audit is complete enough to begin implementation, but product decisions in this file remain authoritative.
- Implement in the priority order above unless the user explicitly changes priority.
- Do not resurrect retired features because old routes/files still exist.
- Do not invent backend features to make placeholder UI appear functional.
- Do not broadly delete working routes in one change; migrate one family at a time with tests.
- Do not weaken RLS/RBAC.
- Do not create or split the future Admin App unless explicitly requested.
- When a route contract changes, update route-guard tests and affected navigation tests in the same change.

### Audit status
✅ Product-level review is complete for the currently inventoried user-facing flows.
🟡 Implementation cleanup and feature completion remain.
🔴 The guest/public route contract is the highest-priority functional blocker discovered in the final audit.

---

## 19. Repository-Wide Coverage Audit — Missing Domains and Non-UI Contracts

### Scope
This section closes gaps found by comparing the complete repository tree, feature modules, repositories/providers, Supabase migrations, RLS matrix, CI/release configuration, localization catalogs, and current documentation against the product decisions above.

The repository currently contains:
- 15 top-level feature domains under `lib/features`.
- 54 named `*_screen.dart` modules.
- 11 feature repositories and 11 feature/provider modules.
- 23 Supabase migration files.
- 28 Dart/Flutter test files.
- 21 Markdown documentation files.
- Android, iOS, macOS, Linux, Windows, and Web platform projects.

A screen-only audit is therefore insufficient; backend-only capabilities and platform/release contracts must also be classified.

### 19.1 Library domain

#### Current implementation observed
The database already contains:
- `library_items`
- `library_borrows`
- `library_reservations`
- `library_reading_history`

RLS is already defined:
- active users can read the college-scoped catalog;
- library management writes require `library.manage`;
- users can read their own borrow/history records and reserve eligible items;
- librarians operate within institutional scope.

There is currently no dedicated Library feature/module or student-facing Library UI in `lib/features`.

#### Decision
- Treat Library as a real backend-supported future product domain, not a placeholder.
- Do not claim Library is implemented in the current app.
- When implementation begins, create a dedicated feature domain rather than placing it under generic Shared screens.
- Student scope should include catalog, current borrows, due dates/fines, reservations, and reading history where appropriate.
- Librarian management belongs to the future Admin/Control application direction, not the current user app, unless explicitly requested otherwise.

### 19.2 Online Exams domain

#### Current implementation observed
The schema contains:
- `online_exams`
- `exam_questions`
- `question_options`
- `exam_attempts`
- `attempt_answers`
- `exam_cheat_events`
- `exam_similarity_reports`

However, the current RLS/security contract intentionally grants no client access to the exam workflow tables. The RLS matrix explicitly defers exam-specific authorization and answer submission.

There is no corresponding Flutter Online Exams feature.

#### Decision
- Online Exams are backend foundation only and are not an implemented product feature.
- Do not expose an Online Exams UI until exam authorization, secure question delivery, attempt lifecycle, answer submission, timing, anti-cheat handling, and trusted grading flows are explicitly designed.
- AI agents must not infer that schema existence authorizes client implementation.
- This domain requires its own future security design before frontend work.

### 19.3 Finance — scholarships and trusted payment internals

#### Current implementation observed
Student-visible finance currently focuses on invoices and outstanding balances.

The database additionally contains:
- `scholarships`
- `scholarship_applications`
- `payment_transactions`
- `invoice_schedules`

Authorization differs by table:
- scholarship catalog/application has client-facing read/application behavior;
- payment transaction state and invoice schedules are trusted-backend-only and have no client table access.

#### Decision
- Add Scholarships / Financial Aid as a future student-service product flow because the backend contract already supports listing and applications.
- Do not treat `payment_transactions` as a client-editable feature.
- Payment settlement/status changes remain trusted-backend operations.
- Installment schedules may be surfaced only through a safe read contract/RPC/view designed for the user; do not grant direct table access just to render them.
- Keep the existing Payment/Invoices UI separate from the future scholarship workflow.

### 19.4 Office Hours contract mismatch

#### Current implementation observed
- Professor profile/dashboard reads `office_hours`.
- `ProfessorRepository` exposes `addOfficeHour` and `removeOfficeHour` client methods.
- Current RLS grants `office_hours` SELECT only; direct client writes are intentionally denied until an explicit scheduling workflow exists.

#### Decision
- Current add/remove Office Hours repository methods must not be wired to production UI as if supported.
- Either remove/deprecate the unused mutation methods, or explicitly design and authorize an Office Hours management workflow with matching permissions/RLS.
- Until then, Office Hours remain read-only in the user app.

### 19.5 Virtual Classes

#### Current implementation observed
The database already supports:
- `virtual_classes`
- `virtual_class_attendance`
- provider/join/host metadata;
- scheduling;
- attendance tracking;
- recordings;
- scoped teacher/student RLS.

The Student Course Workspace goals already mention Virtual Class, but there is no complete current UI flow.

#### Decision
- Keep Virtual Classes as a real Course Workspace sub-feature.
- Student: upcoming class, join link, status, recording when authorized.
- Teaching staff: class management belongs inside Professor Course Workspace.
- Do not create a separate top-level product unless the course experience later requires it.

### 19.6 System, audit, encryption, analytics, and delivery internals

The database includes:
- `system_settings`
- `encryption_keys`
- `encrypted_data`
- `audit_logs`
- `analytics_events`
- `notification_deliveries`

Current authorization intentionally denies normal client access to these tables.

#### Decision
- These are platform/backend infrastructure, not user-app features.
- Do not add direct Flutter CRUD for them.
- Audit/system/analytics administration belongs to trusted backend services and, where appropriate, the future Admin/Control application using secure server-side APIs.
- Encryption key material must never be exposed to any client.
- Notification delivery internals remain worker/backend-owned.

### 19.7 Grade scale / GPA configuration

#### Current implementation observed
- `grade_scales` is a managed academic configuration table.
- `semester_gpa` stores official academic GPA records.
- Current UI also computes some academic summary values from grades.

#### Decision
- Student UI must display official GPA data where the backend marks records official.
- Client-calculated GPA may be used only as a clearly non-authoritative summary/fallback where product behavior explicitly permits it.
- Grade-scale configuration is an academic-management capability and should not be casually edited from the current user app.
- Future management UI belongs to controlled academic administration.

### 19.8 Guest/public data requires backend support, not route changes only

#### Critical finding
Earlier audit identified that guest exploration is blocked by the route guard. Repository-wide review found a second boundary:
- anonymous users have no direct table access;
- guest-role users are intentionally denied `profile_directory` and other private institutional/member datasets.

#### Decision
A real public visitor experience requires public-safe backend contracts, such as:
- restricted public views;
- dedicated read-only RPCs;
- or a separate curated public content source.

Do not make `profile_directory` public just to support visitor browsing.
Public endpoints must expose only intentionally public university data.

### 19.9 Localization parity

#### Current implementation observed
The app advertises Arabic, English, German, and Chinese.

Key counts currently differ:
- English: 1283 translation leaves
- Arabic: 1284
- German: 1211
- Chinese: 1211

German and Chinese are missing multiple recently added keys that exist in English; Arabic also contains one extra academic-progress key.

#### Decision
- Add locale parity as a required quality gate.
- English/Arabic may remain the primary product languages if desired, but any language presented as supported must not silently fall behind.
- Add an automated translation-key parity test/check in CI.
- Generated Slang files must continue to be regenerated and verified, not manually edited.

### 19.10 Platform and release readiness

#### Current implementation observed
The repository contains six platform targets:
- Android
- iOS
- macOS
- Linux
- Windows
- Web

However:
- production application identifiers still use `com.example.horus` on Android/iOS/macOS/Linux;
- Android production release signing is intentionally not configured;
- CI currently validates Flutter quality, Supabase database reset/tests/lint, Android debug APK, and Web release build;
- the release workflow publishes a Web artifact only;
- iOS/macOS/Windows/Linux builds are not currently validated in CI.

#### Decision
Production readiness is not complete until:
- final bundle/application identifiers are selected;
- production signing is configured for shipping platforms;
- required target-platform builds are validated;
- release ownership/environment rules are defined per platform;
- public deployment is separated from local/backend migration operations.

Do not describe all six platforms as production-ready merely because platform folders exist.

### 19.11 Documentation drift

#### Current implementation observed
`README.md` is stale compared with the current repository:
- it references feature directories such as `admin` and `staff` that are not present in the current feature tree;
- it omits current `institutional`, `messaging`, and `profiles` domains;
- it lists “add CI/CD workflows” as a future task even though CI, release, and security workflows already exist;
- some feature descriptions still refer to Forums/Tutorials as current product features despite later product decisions to retire/hide them.

#### Decision
- README and high-level docs must be reconciled after the product cleanup.
- `PROJECT_GOALS.md` remains the canonical product decision source.
- Documentation should distinguish: implemented, partial, backend-only, future, retired.
- Do not let README claims override the actual code/database contract.

### 19.12 Architecture / data-layer cleanup discovered during audit

Repository review still shows substantial use of raw `Map<String, dynamic>` across repositories and route extras, despite the typed-data direction.

#### Decision
Continue the typed-data migration:
- map PostgREST results at repository boundaries;
- use typed domain records in UI/state;
- reduce raw map propagation;
- replace route-extra domain objects/maps with stable identifiers and provider/repository loading for deep-linkable flows.

This is a quality/architecture backlog and should be implemented feature-by-feature, not as one giant rewrite.

### Final repository-wide classification

#### Implemented / real product areas
- Authentication / profile / sessions
- Home/feed
- Registration workflow
- Core academic records
- Attendance/schedules
- Invoices read experience
- Messaging baseline
- Institutional data browsing for authenticated users
- Notifications baseline
- Digital ID display baseline

#### Real backend support but incomplete/no frontend
- Library
- Scholarships
- Virtual Classes
- portions of Course Workspace
- official GPA/configuration integration

#### Backend foundation only / intentionally client-blocked
- Online Exams
- payment transactions
- invoice schedule internals
- system settings
- encryption internals
- audit log tables
- analytics ingestion
- notification delivery internals

#### Retire/hide until rebuilt
- Professor Chat
- Forums as current product
- Tutorials placeholder
- fake/decorative security controls
- incomplete staff ratings
- duplicate legacy navigation aliases

#### Cross-cutting work still required
- public-safe visitor backend contract
- route/RBAC alignment
- localization parity
- typed domain migration
- deep-link-safe navigation
- platform identifiers/signing/build validation
- README/documentation synchronization
- broader test coverage and visual/accessibility verification

### Audit status
✅ User-facing screen/product audit completed.
✅ Database/RLS domain cross-check completed.
✅ Repository structure/repository/provider cross-check completed.
✅ Localization/platform/CI/documentation cross-check completed.
🟡 Implementation, cleanup, and future-feature execution remain.
