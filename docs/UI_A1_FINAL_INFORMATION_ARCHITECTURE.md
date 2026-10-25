# UI-A1 Final Information Architecture

> Current navigation presentation: the user-approved `hest.md` integration now exposes Home, My workspace, Courses, Colleges and Messages, with account access in the top bar. See [main application integration](design/main-application-integration.md). Historical phase counts below are preserved as phase evidence; route permissions and business contracts are unchanged.

Planning target derived from the complete UI-A0C inventory. This is an architecture proposal, not implemented navigation. Horus is one university super app; role and permission capabilities affect available data/actions, never application identity.

```text
HORUS
├── Feed
│   ├── Global university feed
│   ├── Post detail
│   ├── Create post / announcement (shared composer)
│   └── Comments, reactions, media and post actions
├── Messages
│   ├── Conversation list (direct, group, course-linked)
│   ├── Conversation detail
│   ├── Search / unread state
│   └── Attachments and media
├── Courses
│   ├── My courses / catalog
│   └── Course Workspace (:courseId)
│       ├── Overview
│       ├── Posts / announcements
│       ├── Materials
│       ├── Assignments (future capability; no current screen asserted)
│       ├── Attendance
│       ├── Grades (course components)
│       ├── Schedule
│       ├── Exams (course-specific summary)
│       ├── People (professors, TAs; students where permitted)
│       ├── Groups / sections
│       └── Files / collaboration
├── University
│   ├── Academic
│   │   ├── Registration
│   │   ├── Academic records: transcript, results, progress, degree plan
│   │   ├── Timetable and exam schedule
│   │   └── Specialization projects
│   ├── Services
│   │   ├── Finance: invoices and payment presentation
│   │   ├── Advising
│   │   ├── Directory: colleges, departments, staff
│   │   ├── Support and institutional services
│   │   └── Library / dorm / security services as current role scopes permit
│   └── Operations (permission-dependent)
│       ├── Registration review and advisor assignment
│       ├── Schedule builder
│       ├── Grade/academic workflows where supported
│       └── Registrar and institutional workflows
└── Profile / More
    ├── Identity: profile and Digital ID
    ├── Settings: appearance, language, notifications
    ├── Security: password, biometrics/app lock when implemented, sessions
    └── Help: support, tutorials, privacy, about

AUTH (pre-auth and session-resolution journey)
├── Welcome → Login / Guest registration
├── Forgot password / recovery
├── Access pending / inactive, banned, missing-profile handling
└── Splash/startup resolver

SYSTEM
├── Transition/loading states
└── Route recovery, not-found, unauthorized and connectivity states

SHARED CAPABILITIES (not primary destinations)
├── Search, identity/avatar, files, media
├── Notifications/unread indicators
├── Permission-aware actions and scoped data
└── Loading, empty, error, offline and status patterns
```

## Boundary decisions

- Global university posts live in Feed. Course announcements/posts are owned in a Course Workspace and may be surfaced in Feed without duplicating storage, moderation, or workflows.
- Messages is the single conversation product. Professor/TA and course-linked chat use common threads and message infrastructure.
- Course-contextual grade components, attendance sessions, group roster, materials, and course schedule belong in Course Workspace. Whole-student transcript/progress and master institutional scheduling belong in University.
- Registration, finance, advising, directory, and institutional operations are services/workflows, not dashboard tiles or a role-specific home.
- Digital ID and identity/preferences/security/help stay under Profile / More.
- Product capabilities not present in A0C are labeled as future capability, not claimed as an existing screen.
- Legacy account/user administration is not included. The forensic inventory reports its historical removal and absence from current routes/screens.

## Proposed screen-count convention

Count routeable destinations separately from tabs and modal workflows. The proposal has 5 primary destination roots and 45 additional nested/detail destinations (50 consolidated destination surfaces total), with 10 Course Workspace tabs counted as a subset of those nested views. This is a structural estimate after consolidating 4 source destinations into existing destinations and retiring the 4 role-based home/dashboard surfaces plus the unrouted generic placeholder. Course tabs are views within a course workspace, not ten additional top-level routes. Six major modal workflows are retained as sheets/dialogs: registration review, TA selection/removal, course-file upload, feed comments, Digital ID share options, and avatar-source selection. Tiny confirmations remain dialogs and do not count as screens. This count is a proposed target decomposition, not a claim that all six modals are currently fully functional.


## Role workflows without role-specific applications

- **Rector / dean / department_head / assistant_hod / academic_coordinator:** University operations and scoped academic workflows; Courses only where current permission and course relationship authorize it.
- **Professor / lecturer / teaching_assistant:** Courses and course workspaces for teaching/group/session work; shared Messages for communication; University for applicable institutional workflows.
- **Registrar_officer / academic_advisor:** University registration, review, advising and academic records according to their current action permissions and backend scope.
- **Librarian / dorm_supervisor / security_officer:** University service/workflow surfaces where current role grants and route/action contracts allow; no invented modules from role names alone.
- **freshman / regular_student / student / class_representative / alumni:** same five domains; student/academic information and enrollment remain permission/scope gated; Alumni receives no capabilities beyond evidenced grants.
- **guest / parent / recruiter:** access remains only to routes/actions/data allowed by the current local role/permission contract. No separate app shell is proposed.

These assignments are product placement suggestions. They do not imply every named role has every example permission; verify the A0C local role matrix and action permissions at implementation time.

## Representative journeys

**Student:** launch → Feed; Courses → select course → Course Workspace; University → Registration → choose group/section → review timetable → submit; University → Timetable; University → Academic records → Transcript; Messages → conversation; Profile / More → Digital ID.

**Professor:** launch → Feed; Courses → assigned course workspace; People → groups/teaching team; Attendance and permitted grade workflow in course context; Posts/Announcements for course communication; Messages for TA/course conversations. Existing dashboard shortcuts must become direct domain entry points.

**Dean:** launch → same shell; University → Operations; use registration windows/schedule builder/registration review/academic workflows only when existing route/action permissions and data scope allow. No new Dean home is introduced.

**TA:** Courses → assigned course/group; open only permitted attendance/session/group actions; Messages for course communication. Course membership and backend scope must be revalidated on every action.

## Shared vs domain boundary

Shared-system candidates: navigation shell, identity/avatar, search, file/media transport, notifications/unread, permission-aware action wrapper, status indicators, loading/empty/error/offline patterns. Domain components: FeedPost, Conversation/Message, CourseSummary/CourseGrade/AttendanceSession, RegistrationCourse/Section, ExamSlot, Invoice and institutional directory entries. These are architecture candidates for later DS1/implementation, not created components.

## Duplication ownership plan

Use the UI-A0 duplication report as evidence. App bars, navigation, status/empty/loading/error, form field patterns and responsive shells become shared-system candidates. Feed cards/posts, conversation rows/messages, course cards/grades/attendance, registration choices, exam slots and invoices stay domain components that may compose shared primitives. Existing dashboard action grids have no future component owner; their actions become direct links in the owning domain. Similar role variants remain one component with capability-driven controls where data/task is the same. No merge is authorized now.
