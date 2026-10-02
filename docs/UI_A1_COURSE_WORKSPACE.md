# UI-A1 Course Workspace

## Workspace model

`Courses` is the academic collaboration area shared by students, professors, lecturers, and TAs. The selected course is a stable workspace context (`courseId`). Available tabs/actions are derived from current route/action permission and data scope; there is no Professor Mode or Student Dashboard.

```text
Courses
└── Course Workspace (:courseId)
    ├── Overview
    ├── Posts / Announcements
    ├── Materials
    ├── Assignments (future capability; not a current A0C screen)
    ├── Attendance
    ├── Grades
    ├── Schedule
    ├── Exams
    ├── People
    │   ├── Professors
    │   ├── TAs / teaching team
    │   └── Students (only when permitted)
    ├── Groups / Sections
    └── Files / collaboration
```

## Current capability placement

| Current screens/capabilities | Workspace placement | Scope decision |
|---|---|---|
| ACAD-004 course catalog/enrolled courses | Courses list/catalog; opens workspace | Course discovery/list |
| ACAD-003 attendance records and totals | Attendance tab when course-scoped | If source aggregates multiple courses, provide a University-wide view linking into course context |
| ACAD-008 ManageGroups | People > Groups | Existing professor selection/management scope remains permission-gated |
| ACAD-009 ManageTAs | People > Teaching team | Membership action remains backend and permission authoritative |
| ACAD-010 ProfessorChat | Messages thread, opened contextually from People/course | One shared message thread system, no duplicate chat UI product |
| ACAD-011 professor management shortcuts/statistics | Overview summaries and direct course/University links | Aggregate shortcuts are replaced after every destination is present |
| ACAD-012 professor profile groups/resources | People profile or Materials/Files | Identity detail can be opened from workspace, profile remains shared |
| ACAD-013 schedule management selectors | University > Operations > Schedule builder | Master scheduling is not an individual course tab; course preview can link back |
| ACAD-015 subject results | University academic records; contextual course link where selected | Student-wide result analysis stays global |
| FEED-027/028 posts | Workspace Posts for course audience; global post in Feed | One post model/workflow, audience determines surface |
| MESS-031/032 conversations | Shared Messages; course context is a filter/entry point | Messages owns conversation lifecycle |
| STUD-058 dashboard course shortcuts | Courses list/workspace | Remove indirection, preserve destination actions |

## Course-contextual vs University-global

- **COURSE_CONTEXTUAL:** course announcements, course files/materials, attendance for a class meeting, course grade components, selected-course timetable, roster, TA/group administration, course-linked exam info, course conversation.
- **UNIVERSITY_GLOBAL:** full transcript, cumulative academic progress, degree plan, term registration, all-course timetable, master exam calendar, schedule builder, college/department operations.
- **Dual entry:** a course exam event appears in the course Exam tab and the University exam calendar; one exam record is authoritative. A course grade component is visible in workspace while published course result contributes to University transcript. A course announcement is authored once and surfaced to Feed by audience/policy. A selected course schedule links to the full timetable.

## Permission behavior

Students primarily view/consume/submit; teaching staff see permitted course management controls. TA access is limited to explicitly granted teaching/group/session operations. Dean/department roles use University operations for their scoped responsibilities. UI hides/disables unavailable actions, but backend authorization and row scope remain authoritative. No role gets broader access solely because a tab exists.

## Migration dependencies

Stable course IDs and course detail fetch, unified permission capability resolver, message thread identity, course/audience post relationship, shared file ownership, and permission-aware route tests must precede moving the existing professor workflows. Current unsupported assignment capability must not be presented as implemented.
