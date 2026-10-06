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
