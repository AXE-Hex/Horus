# ARCH-5 Courses Route Map

| Route | Surface | Admission / payload | Behavior |
|---|---|---|---|
| `/courses` | CoursesScreen | Existing `courses.enroll` OR `courses.manage`; no payload | Courses list/catalog in the Courses StatefulShellBranch. |
| `/courses/:courseId` | CourseWorkspaceScreen / Overview | Same route capability; stable course ID path parameter; server `can_access_course` gate | Loads course and shell retains Courses selection. |
| `/courses/:courseId/:section` | CourseWorkspaceScreen / named section | Same; course ID and section path values | Supports the ten distinct workspace sections. Invalid section goes to overview. |
| `/courses/:courseId/files` | Compatibility alias | Same | Redirects to Materials; Files is merged by UI-A1. |
| `/attendance` | AttendanceScreen | Existing attendance route guard; no payload | Preserved global compatibility behavior. Workspace passes a course filter only to its student read path. |
| `/manage-groups` | ManageGroupsScreen | Existing `groups.manage`, required `ProfessorProfile` `state.extra` | Preserved; workspace entry passes current professor profile and warns its scope is not course-filtered. |
| `/manage-tas` | ManageTasScreen | Existing `teaching_assistants.manage`, required `ProfessorProfile` `state.extra` | Preserved; add/remove backend paths unchanged and existing scope limitation remains. |
| `/professor-dashboard` | ProfessorDashboardScreen | Existing route permission; no payload | Legacy compatibility route retained and not primary navigation. |

Full route evidence contains the prior ARCH-1 route inventory plus the ARCH-5 path patterns at `docs/evidence/arch1/route_domain_map.json`. All course workspace locations resolve to COURSES.
