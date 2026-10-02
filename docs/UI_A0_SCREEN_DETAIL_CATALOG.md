# UI-A0B Forensic Screen Detail Catalog

Audit baseline: UI-A0 commit `772ac73b5d09ff6187fdc06b99278ff04099c9ba`; starting HEAD `67d249885a2976d9a127ca4b3d0a78a25b213701`, branch `feat/s1-student-registration`.

Source evidence includes each screen and declared part files, localization references, provider identifiers, layout constructors and route callsite extraction. This is not runtime certification. Unresolved data/backend edges are labeled by screen with BACKEND_AUTH_PARTIAL or UNKNOWN_AFTER_TRACE and identify the inspected provider, repository, SQL policy, or RPC boundary. Route capability is never treated as backend permission proof.

## SCREEN: ACAD-001

Current name: Academic Progress
Arabic title: التقدم الأكاديمي
English title: Academic Progress
Title key: `t.academic.academic_progress`.
Class: `AcademicProgressScreen`
File: `lib/features/academic/presentation/screens/academic_progress_screen.dart`
Route: `/progress`

DOMAIN: academic
PURPOSE: Presents the student’s completed, remaining, major, elective, and university requirement progress, with completion statistics.
PRIMARY USER: Authenticated user with route admission: academic_advisor, freshman, regular_student, student and other granted roles. Task: RESOLVED
SUPPORTED ROLES: academic_advisor, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: grades.read, students.progress.read
ENTRY POINTS: Student Dashboard academic action `/progress`; direct route `/progress`. Required route permissions: `grades.read`, `students.progress.read`.
EXIT / NEXT DESTINATIONS:  backToHorus to previous route.

### USER GOAL

Summarize published student grade records as total recorded credits, GPA, and an overall completion graphic, then show university/faculty/major/elective requirement categories. The requirement category values are currently passed as null, so their numeric ratios are placeholders.

### VISIBLE STRUCTURE

GlassScaffold or Scaffold → Async body (spinner/error/loaded) → loaded CustomScrollView → GlassSliverAppBar (back, localized title) → completion card with circular percentage, completed and remaining credits → four category cards: University Requirements, Faculty Requirements, Major Requirements, Electives, each showing current/total and linear progress → bottom spacing.

### COMPONENT TREE

AcademicProgressScreen → summaryAsync.when → `GlassScaffold`/`Scaffold` → `CustomScrollView` → `GlassSliverAppBar` → `_buildCompletionSection` → `GlassContainer` or themed Container/Stack/CircularProgressIndicator/_buildStatItem x2 → `_buildCategoryCard` x4 → `GlassContainer` or themed Container/LinearProgressIndicator.

### DATA DISPLAYED

`AcademicSummary.recordedCredits` derived from published grade course creditHours; `gpa` is calculated in provider but NOT rendered; publishedCourseCount also not rendered. Completion percentage has current 0%, total null, so UI prints em dash and progress 0. University/faculty/major/elective each print em dash / em dash and 0 progress. Labels are localized. These categories are unavailable placeholder metrics, not real requirement counts.

### DATA SOURCES

READ: AcademicProgressScreen → academicSummaryProvider → authControllerProvider current user id → AcademicRepository.getStudentGrades(uid) → SELECT grades joined courses(code,name_en,name_ar,credit_hours), filtered student_id; AcademicSummary.fromGrades ignores unpublished grades and computes weighted GPA/recorded credits. UI consumes recordedCredits only; provider computes GPA and published course count but screen does not display either. No writes/realtime. Category widgets receive literal null current/total from build method. DATA_CLASSIFICATION: REAL_BACKEND_DATA + PLACEHOLDER_RUNTIME_DATA.

### REALTIME

Feature-data Realtime: NONE. These pages use request/response provider reads only. Global authorization refresh via AuthController is app infrastructure and is separate from feature data.

### USER ACTIONS

All callbacks for this screen are traced in `docs/evidence/ui_a0/actions.json`, including exact visible control, handler effect and final source classification. No runtime E2E claim.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Provider loading spinner; provider error shows localized academic.error; loaded summary. If no signed-in user provider returns zeros/null and loaded view renders em dashes/0. Requirement cards always remain with null counts. No offline/retry/unauthorized in screen.

### BUSINESS RULES

Only business rules explicitly found in this screen/provider/repository/RPC source are asserted above; no additional rule is inferred.

### SECURITY

Route permissions: `grades.read` and `students.progress.read` (route capability map). Query uses signed-in uid. Grade SELECT RLS `grades_read_owner_staff_or_reviewer` permits owner only with grades.read, or authorized staff/advisor scope. Backend auth BACKEND_AUTH_VERIFIED for grade query predicate inspected in 20260928170000_rls_database_authorization.sql lines 406–412. Route admission does not itself imply data access.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.purpleAccent, Colors.transparent, Colors.white; Theme.of reads 10; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: CustomScrollView/slivers with fixed 140px circular gauge and 20px card insets; no width breakpoint, max-width or adaptive parent.

### RTL / LTR

Title `t.academic.academic_progress`; category, completed, remaining labels generated localization. Confirmed Arabic “التقدم الأكاديمي”; English “Academic Progress”. Most category captions are localized. No explicit Directionality; physical symmetric padding, left-aligned column, no directional icon transform.

### LIGHT / DARK

ThemeController selects GlassScaffold/GlassContainer vs Material Scaffold/card; Theme.of colors used for classic mode, glass branch uses literal white/white10 and category blue/green/orange/purple accents; GoogleFonts Outfit/Inter/ShareTechMono; circular gauge rotates. No images/logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES

Providers/controllers: academicSummaryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

No screen-specific AcademicProgress widget/provider test located; AcademicSummary logic has no exact matching unit test found.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES + PROFILE_MORE.

## SCREEN: ACAD-002

Current name: Degree Action Plan
Arabic title: خطة عمل الدرجة
English title: Degree Action Plan
Title key: `t.academic.action_plan`.
Class: `ActionPlanScreen`
File: `lib/features/academic/presentation/screens/action_plan_screen.dart`
Route: `/action-plan`

DOMAIN: academic
PURPOSE: Shows a student a degree action plan organized as foundational skills and planned/completed requirements, including overall completion progress.
PRIMARY USER: Authenticated user with route admission: academic_advisor, freshman, regular_student, student and other granted roles. Task: RESOLVED
SUPPORTED ROLES: academic_advisor, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: grades.read
ENTRY POINTS: Student Dashboard academic action `/action-plan`; direct route `/action-plan`. Required permission: `grades.read`.
EXIT / NEXT DESTINATIONS:  backToHorus.

### USER GOAL

Display the signed-in student’s action_plan_items ordered by academic year as a timeline, with a summary percentage derived from passed items and a per-item course/notes/status visualization.

### VISIBLE STRUCTURE

If user missing: Scaffold centered hardcoded “User not signed in”. Otherwise async provider spinner/error/loaded → loaded GlassScaffold or Scaffold → CustomScrollView → GlassSliverAppBar(back,title) → summary region (no-data text if no items, otherwise progress header with overall percent and progress bar) → SliverList of `_TimelineItem`s (timeline node/connecting line and glass card with icon, Year title, course name/notes fallback, completion shield).

### COMPONENT TREE

ActionPlanScreen → authControllerProvider → `actionPlanProvider(studentId)` → when → Scaffold or GlassScaffold/CustomScrollView/GlassSliverAppBar → `_buildProgressHeader` → GlassContainer/Column/Row/progress text/gradient bar; SliverPadding/SliverList → `_TimelineItem` → `_buildLine` + `_buildCard` → GlassContainer / icon/title/subtitle/completed shield.

### DATA DISPLAYED

For each ActionPlanItemRecord: `year` formatted “Year N”; `courseName` or `notes` or localized Foundational Skills; status.name is used for internal state matching (expects `completed` / `in_progress`, while source maps repository enum values `passed` / `enrolled`, resulting in status flags false for those values); progress map 1.0/0.5/0.0 is not rendered numerically. Header counts records and records with status `passed`, displays integer percentage. Per-row color/icon derived from status. No GPA or student identity displayed.

### DATA SOURCES

READ: ActionPlanScreen → authControllerProvider user.id → screen-local actionPlanProvider(uid) → academicRepositoryProvider → AcademicRepository.getActionPlan(uid) → SELECT action_plan_items(id,student_id,semester,semester_id,year,course_id,status,grade_letter,notes,created_at,courses(name_en)), filter student_id, order year → ActionPlanItemRecord list → derive timeline/progress → widget. No write actions or Realtime. RLS read policy action_plans_read_owner_or_advisor scopes student owner/advising access (local route permission grades.read is separate).

### REALTIME

Feature-data Realtime: NONE. These pages use request/response provider reads only. Global authorization refresh via AuthController is app infrastructure and is separate from feature data.

### USER ACTIONS

All callbacks for this screen are traced in `docs/evidence/ui_a0/actions.json`, including exact visible control, handler effect and final source classification. No runtime E2E claim.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

No user -> sign-in literal; provider loading spinner; provider error localized academic.error; loaded empty -> no_data; loaded timeline and computed percent. No retry/offline states. The displayed timeline completion tests `status == completed` and `status == in_progress`, while model values used earlier in data transformation are `passed` and `enrolled`; source status visual logic therefore does not recognize those two enum names (documented functional mismatch).

### BUSINESS RULES

Only business rules explicitly found in this screen/provider/repository/RPC source are asserted above; no additional rule is inferred.

### SECURITY

Route capability `grades.read`; action-plan SELECT RLS `action_plans_read_owner_or_advisor` uses owner or advisor permission/scope. Exact policy in 20260928170000_rls_database_authorization.sql lines 398–404. Backend auth BACKEND_AUTH_VERIFIED for read predicate. No writes.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF10B981), Color(0xFF6366F1), Colors.black, Colors.transparent, Colors.white; Theme.of reads 0; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: vertical CustomScrollView/SliverList, 20px side gap, fixed progress fill based on 300px width; no responsive breakpoint/adaptive parent.

### RTL / LTR

Title `t.academic.action_plan`; no_data/error/foundational_skills/overall_progress generated. Arabic title “خطة عمل الدرجة”; English “Degree Action Plan” from locale keys. “Year N” and “User not signed in” hardcoded English; status.name is raw enum token; no explicit Directionality and uses physical left offsets.

### LIGHT / DARK

GlassScaffold/GlassContainer is conditional on StyleController; UI predominantly hardcoded white/white10/emerald/indigo with GoogleFonts; animated shimmer/timeline rows. No logo/image; not a standard dark/light theme surface outside glass branch.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES

Providers/controllers: FutureProvider, academicRepositoryProvider, actionPlanProvider, authControllerProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

No ActionPlanScreen/widget/provider/repository action-specific test located.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.

## SCREEN: ACAD-003

Current name: Attendance Statistics
Arabic title: إحصائيات الحضور
English title: Attendance Statistics
Title key: `t.academic.title`.
Class: `AttendanceScreen`
File: `lib/features/academic/presentation/screens/attendance_screen.dart`
Route: `/attendance`

DOMAIN: academic
PURPOSE: Summarizes attendance by course and attendance record, including present, late, absent totals, attendance ratios, and a paged record view.
PRIMARY USER: Authenticated user with route admission: professor, lecturer, teaching_assistant, academic_advisor and other granted roles. Task: RESOLVED
SUPPORTED ROLES: professor, lecturer, teaching_assistant, academic_advisor, freshman, regular_student, student, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: attendance.manage, attendance.read
ENTRY POINTS: Route producers: Student Dashboard `/attendance` and Control Dashboard attendance action; direct route `/attendance`. Route capability set: `attendance.manage` OR `attendance.read`.
EXIT / NEXT DESTINATIONS:  backToHorus; page arrows change local page and trigger provider query.

### USER GOAL

Show the signed-in user’s attendance records in 50-record pages, aggregate each page overall and by course into present/absent/late counts, percentages, and a chronological binary sparkline.

### VISIBLE STRUCTURE

Async attendance state spinner/error/loaded → GlassScaffold or Scaffold → CustomScrollView → GlassSliverAppBar(back,title, previous/next page arrows) → GlassContainer overall attendance header (percentage, `_AttendanceGauge`, present/absent/late totals) → SliverList one `_AttendanceCourseCard` per course with icon, course name, present/absent counts, ratio and sparkline.

### COMPONENT TREE

AttendanceScreen state `_page` → `studentAttendanceProvider(_page)` → async branch → GlassScaffold/CustomScrollView/GlassSliverAppBar/IconButtons → `_buildAttendanceHeader` → GlassContainer/Row/`_AttendanceGauge`/`_buildStatDetail` x3; SliverPadding/SliverList → animated `_AttendanceCourseCard` → CustomPaint `_SparklinePainter`.

### DATA DISPLAYED

Each page AttendanceRecord: courseId and nested course nameAr/nameEn, code fallback; status values present, absent, late; date/order is fetched but not displayed as individual dates. Header displays present/absent/late counts summed over current page, overall success ratio = (present+late)/record count formatted one decimal percent; each course card shows same counts and integer ratio. Sparkline uses record status ordered chronological after reversing source order. Empty overall percentage is em dash; gauge value 0.

### DATA SOURCES

READ: AttendanceScreen → studentAttendanceProvider(page) → authControllerProvider uid → AcademicRepository.getStudentAttendanceRecords(uid, offset=page*50, limit=50) → SELECT attendance joined courses(code,name_en,name_ar,credit_hours), filter student_id, order date descending, range page → AttendanceRecord list → screen groups current-page records by course_id and calculates counts/ratios/trend. Page previous/next updates local page and provider key triggers SELECT. No writes/realtime.

### REALTIME

Feature-data Realtime: NONE. These pages use request/response provider reads only. Global authorization refresh via AuthController is app infrastructure and is separate from feature data.

### USER ACTIONS

All callbacks for this screen are traced in `docs/evidence/ui_a0/actions.json`, including exact visible control, handler effect and final source classification. No runtime E2E claim.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading spinner; error localized academic.error; loaded records; zero records gives em dash overall and empty sliver list; prev disabled at page 0; next enabled only when exactly 50 records; a subsequent empty page has no explicit empty-page copy. Provider errors have no retry action.

### BUSINESS RULES

Only business rules explicitly found in this screen/provider/repository/RPC source are asserted above; no additional rule is inferred.

### SECURITY

Route admission any-of attendance.manage / attendance.read. Screen provider always queries current uid records. RLS `attendance_read_owner_staff_or_advisor` verifies owner+attendance.read or staff/advisor scope; inspected `20260928170000_rls_database_authorization.sql` lines 446–451. Backend auth BACKEND_AUTH_VERIFIED for SELECT. No screen mutation.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF6366F1), Colors.greenAccent, Colors.orangeAccent, Colors.redAccent, Colors.transparent, Colors.white; Theme.of reads 0; animations CustomPainter; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: vertical slivers/cards, fixed 80px gauge and chart height 40; no breakpoint or adaptive layout.

### RTL / LTR

Title `t.attendance.title`; labels `t.academic.overall_attendance`, `t.attendance.present/absent/late`, `t.academic.ratio`; Arabic/English course name selected from localized course record, code fallback. Page arrow tooltip uses MaterialLocalizations. Arabic confirmed through generated strings. `LucideIcons.chevronLeft/Right` not direction-aware; most spacings symmetric; no explicit Directionality.

### LIGHT / DARK

StyleController selects glass/non-glass scaffold; header/course cards use GlassContainer even in classic mode; source hardcodes indigo/gold-free green/red/orange status colors, white, literal alpha values; Theme used indirectly through shared glass widgets; GoogleFonts; gauge shimmer, card entrance animations. No logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES

Providers/controllers: studentAttendanceProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

No AttendanceScreen widget/repository provider test located; `test/core/router/route_guard_test.dart` covers route admission only.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.

## SCREEN: ACAD-004

Current name: Courses
Arabic title: المقررات
English title: Courses
Title key: `t.academic.courses`.
Class: `CoursesScreen`
File: `lib/features/academic/presentation/screens/courses_screen.dart`
Route: `/courses`

DOMAIN: academic
PURPOSE: Shows the course catalog and the signed-in student’s enrolled courses, with course and credit information.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: RESOLVED
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, freshman, regular_student, student, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: courses.enroll, courses.manage
ENTRY POINTS: Control Dashboard `/courses`; other UI producers are enumerated in routes.json. Direct route `/courses`. Route capability set: `courses.enroll` OR `courses.manage`.
EXIT / NEXT DESTINATIONS:  backToHorus; enrolled/available TabBar changes local tab.

### USER GOAL

Present a signed-in student’s active course catalog split into courses with approved/pending enrollments and courses without those enrollment states; cards expose code, localized name, credits and a placeholder instructor.

### VISIBLE STRUCTURE

Null user returns SizedBox.shrink. Catalog loading/error produce standalone Scaffold spinner/error. Loaded: DefaultTabController(2) → glass mode GlassScaffold/NestedScrollView/GlassSliverAppBar or classic Scaffold/AppBar → back/title/TabBar Enrolled and Available → TabBarView with two `_buildCourseList`s → empty localized no_data or ListView of `_buildCourseCard`s. Each card: course code chip and credit-hour row, course title, instructor row showing em dash.

### COMPONENT TREE

CoursesScreen → authControllerProvider + courseCatalogProvider(studentId) → DefaultTabController → glass NestedScrollView/GlassSliverAppBar or Scaffold/AppBar → TabBar/TabBarView → `_buildCourseList` → ListView.builder → `_buildCourseCard` → GlassContainer or themed Container/Column/code chip/credits/title/instructor.

### DATA DISPLAYED

Student uid selects enrollment records. Course card shows course.code, course.nameAr if Arabic else course.name, course.credits and literal instructor “—”. Enrolled includes enrollment status approved OR pending. Available includes all other active course IDs returned by catalog. Course description, instructor, schedules, sections and prerequisites are queried/not shown here.

### DATA SOURCES

READ: CoursesScreen → authControllerProvider user.id → courseCatalogProvider(studentId) concurrently starts AcademicRepository.getCourses(limit 100) → SELECT active courses(id,department_id,code,name_en,name_ar,description,credit_hours,is_active), order code, and EnrollmentRepository.getStudentEnrollments(studentId,limit100) → SELECT enrollments for student (trace in enrollment repository); provider marks approved/pending course IDs as enrolled and returns other records as available → screen renders. No writes or Realtime. Card instructor is hardcoded placeholder “—”, not backend value. RLS course read policy courses_read_active plus enrollment owner/reviewer policy constrain reads.

### REALTIME

Feature-data Realtime: NONE. These pages use request/response provider reads only. Global authorization refresh via AuthController is app infrastructure and is separate from feature data.

### USER ACTIONS

All callbacks for this screen are traced in `docs/evidence/ui_a0/actions.json`, including exact visible control, handler effect and final source classification. No runtime E2E claim.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

No signed-in user returns empty SizedBox (not labelled); provider loading spinner; provider error localized academic.error; loaded enrolled/available lists; each empty tab shows localized no_data. Tab state local. No retry/offline states.

### BUSINESS RULES

Only business rules explicitly found in this screen/provider/repository/RPC source are asserted above; no additional rule is inferred.

### SECURITY

Route gate is any-of `courses.enroll`, `courses.manage`; data query user id comes from auth state. `courses_read_active` restricts catalog to active rows (additional course scope in predicate); enrollments RLS is owner/reviewer. Inspect 20260928170000_rls_database_authorization.sql lines 269–274 and 389–397. Backend auth BACKEND_AUTH_VERIFIED for active course and enrollment ownership reads; route reachability does not guarantee enrollment rows.

### CURRENT UI DESIGN

App bar AppBar(, GlassSliverAppBar(; literal colors Colors.black, Colors.transparent, Colors.white; Theme.of reads 16; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: NestedScrollView/TabBarView and ListView vertical with 20px padding, fixed cards; no breakpoint/grid/adaptive parent.

### RTL / LTR

Generated `t.academic.courses`, `enrolled`, `available`, `credits`, `no_data`, `error`; Arabic course names use nameAr fallback to name, English name field. Arabic title “المقررات”; English “Courses”. Instructor is literal dash; no explicit Directionality; back arrow uses `LucideIcons.arrowLeft` not directional.

### LIGHT / DARK

StyleController chooses GlassScaffold/GlassContainer path; classic surface uses Theme card/primary/hint colors plus hardcoded black shadow/border; typography GoogleFonts; no animations/images/logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES

Providers/controllers: authControllerProvider, courseCatalogProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

No CoursesScreen widget/catalog provider test located. Catalog provider relies on repositories; no action mutation is present. Route guard tests cover path capability, not rendered tabs.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.

## SCREEN: ACAD-005

Current name: Daily Schedule
Arabic title: الجدول اليومي
English title: Daily Schedule
Title key: `t.schedule.daily_title`.
Class: `DailyScheduleScreen`
File: `lib/features/academic/presentation/screens/daily_schedule_screen.dart`
Route: `/schedule`

DOMAIN: academic
PURPOSE: Shows the signed-in student’s scheduled classes by day and offers navigation to the schedule builder.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: RESOLVED
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, academic_advisor, freshman, regular_student, student, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: schedules.manage, schedule.read
ENTRY POINTS: Route producers: student dashboard schedule entry and direct `/schedule`; the header build action is visible only with `schedules.manage` and pushes `/schedule-builder`.
EXIT / NEXT DESTINATIONS: Exit: backToHorus or `/schedule-builder`; selected day filters locally.

### USER GOAL

Display schedule slots for the signed-in student’s current semester, filter them by all/day, and highlight current and completed time slots using the current wall clock.

### VISIBLE STRUCTURE

Async studentScheduleProvider spinner/error/data → GlassScaffold or Scaffold → CustomScrollView → GlassSliverAppBar(back, localized title, permission-gated Build timetable action) → horizontal day picker (All, Monday, Tuesday, Wednesday, Thursday, Saturday, Sunday) → no-lecture empty state or SliverList of `_ScheduleItem` timeline cards → bottom spacer. Each schedule item shows start/end time rail, schedule-type badge, active live marker or past check, course name, professor, optional TA, room and active-period progress.

### COMPONENT TREE

DailyScheduleScreen HookConsumerWidget → `studentScheduleProvider` → async.when → `GlassScaffold`/`Scaffold` → `CustomScrollView`/`GlassSliverAppBar`/`_buildDayPicker` → `_buildEmptyState` OR SliverList → `_ScheduleItem` → `GlassContainer`, `_buildTypeBadge`, `_buildLiveIndicator`, `_buildDetailChip`.

### DATA DISPLAYED

Current semester record supplies semester code. ScheduleRecord fields rendered: start_time/end_time truncated to HH:mm; schedule_type label/color; course nameAr/nameEn; professorName fallback course.instructorName then em dash; optional teachingAssistantName; room fallback em dash. Building, day (used only to filter), section/subsection, course ids, assigned ids not rendered. Current time updates every minute; active flag when now between start/end, past if after end; progress fraction for current slot.

### DATA SOURCES

READ: DailyScheduleScreen → studentScheduleProvider (ProfessorRepository module provider) → authController uid → currentSemesterProvider → AcademicRepository.getCurrentSemester SELECT semesters where is_current & is_active → AcademicRepository.getStudentSchedule(uid, semester.code): SELECT `student_course_registrations` for student+semester (course/section/subsection IDs); then SELECT `schedules` joined courses/professor profiles/assigned professor/TA profiles filtered semester and registered course IDs, order start_time; in memory filter rows to registered subsection/section ids → StudentScheduleRecord list → selectedDay filter. Local Hook state day/currentTime; Timer.periodic one minute updates wall-clock visuals, timer cancelled on dispose. No write/Realtime.

### REALTIME

Feature-data Realtime: NONE. Provider queries are request/response. Global AuthController authorization refresh is separate.

### USER ACTIONS

Every source callback in this screen section has a dedicated action record in `docs/evidence/ui_a0/actions.json` with its complete local/navigation/backend result. Runtime E2E is not claimed.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Provider loading spinner; error localized academic.error; loaded with matching list; empty filtered results show calendarX/no-lectures state; selected day local; live slot progress recalculates per minute and past/active marker updates. No retry/offline state.

### BUSINESS RULES

Only business rules explicitly found in this screen/provider/repository/RPC source are asserted above; no additional rule is inferred.

### SECURITY

Route route-capability set schedule.read/schedules.manage; builder action additionally checks manageSchedules. `student_course_registrations` RLS scopes owner/reviewer; schedules SELECT policy `can_access_course(course_id)` restricts course visibility, and manage policy uses can_manage_course or schedules.manage+can_teach_course. Backend auth BACKEND_AUTH_VERIFIED for reads inspected in migration lines 328–334; no write.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF10B981), Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFF59E0B), Colors.blueGrey, Colors.transparent, Colors.white; Theme.of reads 0; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: sliver vertical list plus horizontally scrollable day picker; no width breakpoint, desktop/tablet alternative or max-width.

### RTL / LTR

Title `t.schedule.daily_title`, empty `t.schedule.no_lectures`; day names are hardcoded English enum labels uppercase and hardcoded Arabic switch values; type labels via source helper. Arabic/English course names selected from model; TA prefix literal English. Tooltip `Build timetable` hardcoded English. Back arrow `LucideIcons.arrowLeft`, not directional; physical paddings, no Directionality.

### LIGHT / DARK

Glass vs classic shell from StyleController; contents always GlassContainer and literal white/indigo/semantic type colors. GoogleFonts; active timeline and periodic updates; no images/logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES

Providers/controllers: authControllerProvider, studentScheduleProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

No DailyScheduleScreen widget/provider test found; schedule-builder layout/navigation tests are separate and do not certify this schedule view.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.

## SCREEN: ACAD-006

Current name: Exam Schedule
Arabic title: جدول الامتحانات
English title: Exam Schedule
Title key: `t.academic.exam_schedule`.
Class: `ExamScheduleScreen`
File: `lib/features/academic/presentation/screens/exam_schedule_screen.dart`
Route: `/exam-schedule`

DOMAIN: academic
PURPOSE: Shows scheduled examinations for the current semester, lets the user select a date, and presents the next-exam countdown and exam details.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: RESOLVED
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, academic_advisor, freshman, regular_student, student, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: schedules.manage, schedule.read
ENTRY POINTS: Route producer: student dashboard exam-schedule entry and direct `/exam-schedule`.
EXIT / NEXT DESTINATIONS: Exit: backToHorus; date chips filter within the page.

### USER GOAL

Load the active semester’s exam schedule, show a live countdown to the first returned exam, allow filtering by available exam date, and show each exam’s course/date/time/room with currently hardcoded seat placeholder and nonfunctional calendar/map actions.

### VISIBLE STRUCTURE

currentSemesterProvider loading/error/data → no-data Scaffold if no active semester → examScheduleProvider(semester.code) loading/error/data → loaded GlassScaffold or Scaffold/CustomScrollView → GlassSliverAppBar(back/title) → optional `_ExamCountdown` to exams.first → `_DateScroller` with All and dates → no-exams-on-day empty state or SliverList `_ExamCard`s → trailing spacer.

### COMPONENT TREE

ExamScheduleScreen parts: `exam_schedule_screen.dart` with `exam_date_scroller.dart`, `exam_countdown.dart`, `exam_card.dart`; HookConsumerWidget → currentSemesterProvider → examScheduleProvider → CustomScrollView/GlassSliverAppBar → `_ExamCountdown` → `_DateScroller` → empty state or SliverList → `_ExamCard` → `_buildSeatBadge`, `_buildInfoItem`, `_buildSecondaryButton`, `_buildIconButton`.

### DATA DISPLAYED

Current semester localized code; ExamScheduleRecord courseCode fallback courseId, courseName fallback artificial_intelligence localization, examDate; start_time and end_time; room fallback `TBD`; seat is always literal `TBD` (no seat field used). UI selects icon/color from code prefix CS/HU/MA, countdown days/hours/minutes, date `d_MMMM` locale format and time `hh:mm a`. Dates use all distinct exam days. Notes/building not rendered.

### DATA SOURCES

READ: ExamScheduleScreen → currentSemesterProvider → AcademicRepository.getCurrentSemester SELECT active/current semesters; if nonnull examScheduleProvider(semester.code) → AcademicRepository.getExamSchedule(semester) → SELECT `exam_schedules` joined `courses!inner(code,name_en)`, filter semester, order exam_date → ExamScheduleRecord. Screen derives date set/filter/countdown; uses first returned row as next exam without a future-date filter. No writes/Realtime. Room fallback and seat `TBD` are placeholder runtime values.

### REALTIME

Feature-data Realtime: NONE. Provider queries are request/response. Global AuthController authorization refresh is separate.

### USER ACTIONS

Every source callback in this screen section has a dedicated action record in `docs/evidence/ui_a0/actions.json` with its complete local/navigation/backend result. Runtime E2E is not claimed.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Semester loading/error (raw interpolated error), no active semester shows no_data, exams loading/error (raw error), loaded exams, no exams for selected day, date selection local. Countdown updates each second and timer disposes/restarts on exam change. Empty exam list hides countdown and date list only contains All. No retry/offline.

### BUSINESS RULES

Only business rules explicitly found in this screen/provider/repository/RPC source are asserted above; no additional rule is inferred.

### SECURITY

Route schedule.read; current semester read and exam SELECT RLS `exam_schedules_read_course` calls can_access_course(course_id), enforcing related course scope. Read policy in 20260928170000_rls_database_authorization.sql lines 335–341. Backend auth BACKEND_AUTH_VERIFIED for SELECT. No mutation.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF10B981), Color(0xFF6366F1), Color(0xFFEC4899), Color(0xFFF59E0B), Colors.red, Colors.transparent, Colors.white; Theme.of reads 0; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: horizontally scrolling date chips and vertical sliver card list; no page breakpoints/adaptive parent.

### RTL / LTR

Title `t.academic.exam_schedule`; localized no_data/no_exams_on_this_day/all/artificial_intelligence/d_mmmm. Arabic/English screen title resolved. Countdown labels localized. `DateFormat("hh:mm a")` locale default; date scroller localized weekday abbreviation. Hardcoded `TBD`, code-prefix rules, `Error loading exams/semester` English. Physical chevrons in date chips none; back arrow not direction-aware; no explicit Directionality.

### LIGHT / DARK

StyleController chooses glass or classic scaffold but exam cards/countdown/date chips use GlassContainer and hardcoded indigo/green/amber/pink/white/red values. GoogleFonts; countdown one-second periodic timer, card entrance animation. No images/logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES

Providers/controllers: FutureProvider, academicRepositoryProvider, currentSemesterProvider, examScheduleProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

No ExamScheduleScreen provider/widget test found.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.

## SCREEN: ACAD-007

Current name: Academic Results
Arabic title: النتائج الأكاديمية
English title: Academic Results
Title key: `t.academic.academic_results`.
Class: `GradesScreen`
File: `lib/features/academic/presentation/screens/grades_screen.dart`
Route: `/grades`

DOMAIN: academic
PURPOSE: Presents student academic results by semester, cumulative GPA, earned credits, rank/completion statistics, and individual course grades.
PRIMARY USER: Authenticated user with route admission: academic_advisor, freshman, regular_student, student and other granted roles. Task: RESOLVED
SUPPORTED ROLES: academic_advisor, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: grades.read
ENTRY POINTS: No user-interface producer; `/grades` declared and route capability `grades.read`, confirmed ORPHAN after repository-wide route/navigation search.
EXIT / NEXT DESTINATIONS: Exit: backToHorus to the prior route; semester selector stays in page.

### USER GOAL

Display the signed-in student’s published grades by semester, a GPA/recorded-credit summary, and per-course letter grade, total score, grade points, credits and component marks.

### VISIBLE STRUCTURE

studentGradesProvider loading/error/empty branches → empty appbar + no_data when no grades → loaded GlassScaffold/Scaffold CustomScrollView → GlassSliverAppBar(back,title) → animated `_GPAHeader` (cumulative GPA, recorded credits, rank placeholder) → horizontal `_SemesterSelector` → SliverList `_GradeCard`s. Each GradeCard: course localized name/code/letter badge, total percentage progress, grade points, credits and score/100. Component columns are transformed by legacyGradeView but not rendered in current card.

### COMPONENT TREE

GradesScreen → studentGradesProvider → async guards → GlassScaffold/Scaffold/CustomScrollView/GlassSliverAppBar → `_GPAHeader` → `_buildMiniStat` x2 → `_SemesterSelector` → SliverList → `_GradeCard` → `_buildGradeBadge` and `_buildDetailItem` x3; data adapter `legacyGradeView` in `legacy_academic_view_data.dart`.

### DATA DISPLAYED

Published GradeRecord values: semester; course.nameAr/nameEn fallback code/courseId; course code; gradeLetter fallback em dash; gpaPoints to one decimal; course.creditHours; total percentage as score and score/100; GPA weighted by credits for rows with gpaPoints/creditHours; recorded credits. `rank` always passed null, so em dash. Component fields coursework/midterm/practical/final_exam are collected by adapter but unused in this card. Semester labels are raw semester codes.

### DATA SOURCES

READ: GradesScreen → studentGradesProvider → authControllerProvider uid → AcademicRepository.getStudentGrades(uid) SELECT grades fields joined courses(code,name_en,name_ar,credit_hours), filter student_id; provider filters `isPublished`; `legacyGradeView` maps grade fields; AcademicSummary.fromGrades derives GPA/recorded credits; UI selectedSemester Hook state indexes distinct semesters. No writes/Realtime. RLS grades_read_owner_staff_or_reviewer requires owner+is_published+grades.read OR teaching/manage/reviewer scope.

### REALTIME

Feature-data Realtime: NONE. Provider queries are request/response. Global AuthController authorization refresh is separate.

### USER ACTIONS

Every source callback in this screen section has a dedicated action record in `docs/evidence/ui_a0/actions.json` with its complete local/navigation/backend result. Runtime E2E is not claimed.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Provider loading spinner; error academic.error; empty grade list no_data; loaded semester collection and selected index; if selected index falls outside semesters it resets to 0. GPA/rank/score/points/credits use em dash where nullable. No retry/offline.

### BUSINESS RULES

Only business rules explicitly found in this screen/provider/repository/RPC source are asserted above; no additional rule is inferred.

### SECURITY

Route capability grades.read; provider sends auth uid. `grades_read_owner_staff_or_reviewer` allows owner only published row + grades.read, teacher/manage or reviewer capability/scope. Exact policy migration lines 406–412. Backend auth BACKEND_AUTH_VERIFIED for read filtering; no mutation.

### CURRENT UI DESIGN

App bar AppBar(, GlassSliverAppBar(; literal colors Color(0xFF6366F1), Colors.transparent, Colors.white; Theme.of reads 0; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: horizontal semester scroller and vertical sliver list; fixed 64px GPA text; no breakpoint/adaptive parent.

### RTL / LTR

Title t.academic.academic_results; cumulative_gpa, credits, rank, completion_rate, points, score and grade labels generated. Course name Arabic/English selected by locale. Semester code and letter grade raw values. Arabic/English title verified in locale files. Back icon arrowLeft non-directional; physical left/right spacing and no explicit Directionality.

### LIGHT / DARK

StyleController selects GlassScaffold/classic but GPA header and GradeCards retain literal indigo/white palette, AppSpacing absent, GoogleFonts, animated header and cards. No images/logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES

Providers/controllers: studentGradesProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

No GradesScreen widget/selector test; no route test confirming orphan page behavior. Academic summary weighted GPA unit test is `test/features/academic/academic_summary_test.dart` (`academic summary calculates weighted GPA from published grades only`); this tests calculation only, not screen or RLS.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES + PROFILE_MORE.

## SCREEN: ACAD-008

Current name: Manage Groups
Arabic title: المجموعات
English title: Manage Groups
Title key: `t.professor.stats.groups`.
Class: `ManageGroupsScreen`
File: `lib/features/academic/presentation/screens/manage_groups_screen.dart`
Route: `/manage-groups`

DOMAIN: academic
PURPOSE: Lets a professor select and deselect their student groups, including a select-all control, for group-scoped professor actions.
PRIMARY USER: Authenticated user with route admission: professor. Task: RESOLVED
SUPPORTED ROLES: professor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: groups.manage
ENTRY POINTS: ProfessorDashboardScreen pushes `/manage-groups` with ProfessorProfile as state.extra. Direct path has no usable payload without that object.
EXIT / NEXT DESTINATIONS: Exit: backToHorus; selection/announcement affordance remains local.

### USER GOAL

Receive a ProfessorProfile through route extra, let the user select/deselect profile groups individually or all at once, show the selection count, and expose an Announcement call-to-action that currently only shows a “preparing” snackbar.

### VISIBLE STRUCTURE

Scaffold/GlassScaffold → CustomScrollView → GlassSliverAppBar(back direction chosen from locale, title) → selection summary `N selected` and Select All/Deselect All TextButton → empty profile.groups no-groups state OR SliverList of ListTile group cards with group name/description, selected icon/border and Checkbox → conditional center-float FAB-like Announcement action while any group selected.

### COMPONENT TREE

ManageGroupsScreen ConsumerStatefulWidget(profile extra) → state `_selectedGroupIds` → CustomScrollView/GlassSliverAppBar → selection summary row / `_selectAllGroups` → empty SliverToBoxAdapter OR SliverList → ListTile/Checkbox inside AnimatedContainer and GlassContainer or Card → `_buildContextualAction` → InkWell/snackbar.

### DATA DISPLAYED

Input ProfessorProfile.groups list is route payload, not queried by this screen. Per group id (local selection key), group.name, group.description; total selected count; allSelected based on group count; selected checkbox/icon/border; no studentCount or professor name displayed. Announcement CTA text hardcoded English.

### DATA SOURCES

LOCAL_ONLY screen path. ProfessorDashboardScreen → `/manage-groups` with `extra: profile`; academic route builder extracts ProfessorProfile and renders screen. Screen receives `widget.profile.groups` and has no provider/repository/Supabase operation. Selection Set<String> local state; announcement callback currently only HapticFeedback + local snackbar `preparing_announcement`.

### REALTIME

Feature-data Realtime: NONE. Provider queries are request/response. Global AuthController authorization refresh is separate.

### USER ACTIONS

Every source callback in this screen section has a dedicated action record in `docs/evidence/ui_a0/actions.json` with its complete local/navigation/backend result. Runtime E2E is not claimed.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Empty groups icon/message; populated list; none selected (CTA hidden); one/more selected; select all/deselect all; Announcement CTA shows snackbar but performs no announcement create/send. No loading/error because all data arrives through required route extra; missing extra route builder state is recorded in route matrix.

### BUSINESS RULES

Only business rules explicitly found in this screen/provider/repository/RPC source are asserted above; no additional rule is inferred.

### SECURITY

Route gate courses.manage; no backend requests or writes. Screen has no UI data authorization beyond route admission. Required payload may be constructed upstream; user could manually create route with payload but repository is never called. Announcement action is UI-only; no backend authority invoked. BACKEND_AUTH_NOT_APPLICABLE for existing local actions.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.grey, Colors.indigo, Colors.transparent, Colors.white; Theme.of reads 1; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: vertical sliver list, centerFloat contextual CTA; no breakpoint/max width/adaptive scaffold.

### RTL / LTR

Title t.professor.stats.groups; select_all/deselect_all/no_groups/preparing_announcement localized. “N selected” and “Announcement” literal English. Back icon explicitly switches chevronRight Arabic/chevronLeft LTR. Other spacing and timeline uses physical directions; no Directionality.

### LIGHT / DARK

StyleController chooses GlassScaffold or classic Scaffold, GlassContainer or Card; hardcoded Colors.indigo, white/grey and literal radius/spacing; Theme.of supplies scaffold background and text. Animations on list/FAB. No images/logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

No ManageGroupsScreen widget/selection/route-extra test found. Professor dashboard navigation source is the only producer evidence.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.

## SCREEN: ACAD-009

Current name: Manage TAs
Arabic title: إدارة المساعدات الفنية
English title: Manage TAs
Title key: `academic.manage_tas`
Class: `ManageTasScreen`
File: `lib/features/academic/presentation/screens/manage_tas_screen.dart`
Route: `/manage-tas`

DOMAIN: academic
PURPOSE: Lets permitted academic staff inspect assigned TAs, add an active TA from the local directory, and deactivate a current assignment after confirmation.
PRIMARY USER: Authenticated user with route admission: department_head, assistant_hod, professor. Task: Lets permitted academic staff inspect assigned TAs, add an active TA from the local directory, and deactivate a current assignment after confirmation.
SUPPORTED ROLES: department_head, assistant_hod, professor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: teaching_assistants.manage
ENTRY POINTS: Route declaration `/manage-tas` at `lib/core/router/routes/academic_routes.dart:78`; UI producers: `lib/features/academic/presentation/screens/professor_dashboard_management.dart`. Route gate: teaching_assistants.manage. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Route /manage-tas declared at academic_routes.dart:78; requires ProfessorProfile state.extra, otherwise RouteArgumentRecoveryScreen. Producer is ProfessorDashboardScreen ManagementGrid `/manage-tas` with `extra: profile`. Back uses context.backToHorus. Add/remove stay on screen/sheet/dialog. External deep-link configuration is absent.

### USER GOAL

Lets permitted academic staff inspect assigned TAs, add an active TA from the local directory, and deactivate a current assignment after confirmation.

### VISIBLE STRUCTURE

Provider async state (standalone spinner/error) → GlassScaffold or Scaffold → CustomScrollView → pinned GlassSliverAppBar(title, back, add TA icon) → horizontal 20px/24px padded content: `_TACard` SliverList or SliverFillRemaining HorusEmptyState. Each card has user icon/status dot, TA name, role chip, email, and trash IconButton. Add action opens a 70%-screen-height GlassContainer bottom sheet with drag handle, localized title/instructions, available-TA ListTiles (avatar/name/email/Add button), and loading/error/empty states. Removal opens AlertDialog with title/body/Cancel/Remove.

### COMPONENT TREE

ManageTasScreen → professorProfileProvider.when → GlassScaffold/Scaffold → CustomScrollView → `_buildAppBar`/GlassSliverAppBar → `_TACard` SliverList OR `_buildEmptyState`/HorusEmptyState; add: `_showAddTaBottomSheet` → Consumer/availableTAsProvider.when → GlassContainer/Column/ListView/ListTile; remove: `_handleDelete` → AlertDialog.

### DATA DISPLAYED

Current profile assigned TA entries: ta.name, ta.role, ta.email (repository sets email to empty string); available directory TA entries: profile_directory.full_name rendered as name, role_codes translated to literal teaching_assistant, email set empty; assigned/available lists omit ids. UI status dot is a constant green decoration, not a live backend status. Localized empty/loading/error, add/remove confirmation/success labels.

### DATA SOURCES

ManageTasScreen → professorProfileProvider → authControllerProvider.user.id → ProfessorRepository.getFullProfessorProfile(uid) → SELECT profiles; professor_details; departments; teaching_assistants joined profiles; student_groups/group_members count; authored non-deleted announcements; uploader shared_files; office_hours → ProfessorProfile → provider state → list. Add sheet → availableTAsProvider → ProfessorRepository.getAvailableTAs → SELECT profile_directory(id,full_name,role_codes) contains role_codes teaching_assistant → TeachingAssistant list.

WRITE PATHS: Add button → INSERT teaching_assistants {professor_id=route extra profile.id, profile_id=selected TA id, ta_role, is_active=true} via ProfessorRepository.addTA → BaseRepository.insert → PostgREST insert; on success invalidate professorProfileProvider, close sheet, snackbar. Removal trash → `_handleDelete` confirmation → ProfessorRepository.removeTA(ta.id) → BaseRepository.update `teaching_assistants` is_active=false; on success invalidate profile provider and show Removed Successfully. No catch/error UI around either mutation; thrown repository errors propagate.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

No editable form. Add sheet has one TA choice via Add button; selection itself submits immediately. No text fields or client-side validation.

### SCREEN STATES

Provider loading spinner; provider error localized academic.error; loaded assigned list; empty assigned list HorusEmptyState; add sheet availableTAs loading/error/empty/list; delete confirmation dialog; mutation success snackbar. No explicit mutation busy state, duplicate-submit lock, retry, or mutation failure UI.

### SECURITY

Route gate teaching_assistants.manage. Migration 20260928170000 policy teaching_assistants_manage_scope requires has_permission(teaching_assistants.manage) AND can_teach_course(course_id) OR can_manage_course(course_id), in USING and WITH CHECK. For course_id NULL the policy expression’s can_teach/can_manage semantics determine whether this insert/update passes; route alone does not guarantee it. Read policy permits TA self, professor owner, course access, or department manage scopes. BACKEND_AUTH_PARTIAL for exact inserts/deactivations because the screen inserts no course_id and the policy scope helper result depends on row/actor data.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT only for add sheet height 70% MediaQuery screen height; main view is vertical sliver list with fixed horizontal/vertical padding and no width breakpoint/adaptive alternative.

### RTL / LTR

Keys in t.academic manage_tas/add_new_ta/select_a_ta_from_the_list_to_a/no_available_tas_currently/no_tas_assigned_yet/start_by_adding_the_first_ta_f/confirm_removal/are_you_sure_you_want_to_remov/cancel/remove/added_successfully/removed_successfully/error. Arabic and English generated translations exist. Arabic-specific chevronRight vs English chevronLeft. Physical left/right padding in card; no Directionality.

### LIGHT / DARK

StyleController selects GlassScaffold versus Scaffold. GlassSliverAppBar/GlassContainer always used inside either branch. Hardcoded indigo 0xFF6366F1, green 0xFF10B981, white/red accent colors; GoogleFonts Outfit/Inter/ShareTechMono. flutter_animate fade/slide and scale; no images/logo.

### TEST COVERAGE

No exact ManageTasScreen widget/route/repository action test located by test search. No runtime E2E.

### CLASSIFICATION / MIGRATION MAPPING

COURSES. Source-level evidence: Professor or academic staff with `teaching_assistants.manage`.; no redesigned destination is implemented.


## SCREEN: ACAD-010

Current name: TA Team Chat
Arabic title: دردشة فريق TA
English title: TA Team Chat
Title key: `academic.ta_team_chat`
Class: `ProfessorChatScreen`
File: `lib/features/academic/presentation/screens/professor_chat_screen.dart`
Route: `/professor-chat`

DOMAIN: academic
PURPOSE: Opens the first group conversation in the signed-in user’s conversation list whose members include the ProfessorProfile passed through route state, then displays paged messages and sends text.
PRIMARY USER: Authenticated user with route admission: professor, lecturer, teaching_assistant, regular_student and other granted roles. Task: Opens the first group conversation in the signed-in user’s conversation list whose members include the ProfessorProfile passed through route state, then displays paged messages and sends text.
SUPPORTED ROLES: professor, lecturer, teaching_assistant, regular_student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: forums.access
ENTRY POINTS: Route declaration `/professor-chat` at `lib/core/router/routes/academic_routes.dart:98`; UI producers: `lib/features/academic/presentation/screens/professor_dashboard_actions.dart`. Route gate: forums.access. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Route /professor-chat academic_routes.dart:98; required ProfessorProfile `state.extra`; missing profile builds RouteArgumentRecoveryScreen. Sole visible producer professor_dashboard_actions.dart:48 passes profile. Back uses context.backToHorus. No deep-link config.

### USER GOAL

Opens the first group conversation in the signed-in user’s conversation list whose members include the ProfessorProfile passed through route state, then displays paged messages and sends text.

### VISIBLE STRUCTURE

Loading: standalone Scaffold centered CircularProgressIndicator. Error: standalone Scaffold with localized error text. Loaded: GlassScaffold(resizeToAvoidBottomInset) or themed Scaffold → AppBar(group avatar, localized TA Team Chat title, member count, back chevron, info icon) → Column → Expanded ListView of message bubbles (system messages centered; other messages sender name when not current user, content bubble, local hh:mm a timestamp) → input row with paperclip haptic button, expanding message TextField, send icon.

### COMPONENT TREE

ProfessorChatScreen → initState `_loadMessages` → ConversationRepository.getConversations → select first group member matching profile.id → getMessages → local `_ChatMessage` list → GlassScaffold/Scaffold → `_buildAppBar` → `_buildChatBody` → ListView.builder/`_buildMessageBubble` → `_buildInputArea`; `_sendMessage` calls repository then reloads.

### DATA DISPLAYED

Conversation member count; for each message sender full_name or em dash, content, createdAt formatted with intl DateFormat("hh:mm a"), isMe determines alignment/style; profile.id selects conversation; avatar is static group icon. No conversation title, media URL, status, reply, edit/delete, or date displayed.

### DATA SOURCES

ProfessorChatScreen.initState → `_loadMessages` → conversationRepositoryProvider → ConversationRepository.getConversations SELECT conversations with conversation_members joined profile data, sorted last_message_at/created_at, default 30; filter locally isGroup && member.userId==profile.id; first match → getMessages SELECT messages joined sender profile where conversation_id and deleted_at IS NULL, sorted created_at/id descending limit 50 → MessageRecord conversion → reverse to chronological order → `_ChatMessage` local state → ListView.

WRITE PATHS: Text field submit or send icon → `_sendMessage`, trim and reject empty/no conversation/already sending → ConversationRepository.sendMessage → authenticated uid + trimmed content guard → INSERT messages(conversation_id,sender_id,content) RETURNING joined message projection → clear input → `_loadMessages`; on failure show localized error snackbar; finally clears sending flag.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

Single optional-as-rendered but send-required message TextField. Trimmed text must be non-empty and conversationId must exist; no max length/format validator or visible inline error. Backend repository rejects unauthenticated/empty content; error snackbar on send.

### SCREEN STATES

Initial loading; conversation list resolves no matching group → blank message list/input remains, send disabled because conversationId null; loaded with messages or empty list; repository read failure gives localized error page; send busy disables send and input action path; send failure error snackbar; successful send clears input and reloads. No retry control or feature Realtime.

### SECURITY

Route gate forums.access. Conversation/message RLS from 20260928170000_rls_database_authorization.sql; SELECT conversations and conversation_members use membership-scoped joins; messages SELECT requires conversation membership and non-deleted row; INSERT message policy requires sender_id=auth.uid() and conversation membership. BACKEND_AUTH_VERIFIED for inspected membership/sender checks. Policies inspected: conversations_member_select, conversation_members_select_member, messages_member_select, and messages_member_insert (20260928170000_rls_database_authorization.sql:730–761); scope requires conversation membership and sender identity where applicable.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT via Scaffold resizeToAvoidBottomInset and MediaQuery-related input handling only; vertical message list + fixed input row; no breakpoint/rail/tablet layout.

### RTL / LTR

Keys academic.error, members, ta_team_chat, type_a_message. Arabic/English generated values. Back icon is constant chevronLeft rather than directional; sender-name padding physically left; timestamp uses locale-independent `hh:mm a`.

### LIGHT / DARK

StyleController chooses GlassScaffold/classic Scaffold. Classic uses Theme scaffold background; hardcoded teal, black/white/grey and alpha colors. GoogleFonts; no image beyond icon avatar; no screen animation.

### TEST COVERAGE

No ProfessorChatScreen widget, route, or send-action test matched repository-wide `rg` searches under `test/`, `integration_test/`, and `supabase/tests/`. Screen E2E: NO.

### CLASSIFICATION / MIGRATION MAPPING

MESSAGES. Source-level evidence: Authorized authenticated user with forums access and a group conversation containing the selected profile.; no redesigned destination is implemented.


## SCREEN: ACAD-011

Current name: Course Management
Arabic title: إدارة الدورة
English title: Course Management
Title key: `academic.course_management`
Class: `ProfessorDashboardScreen`
File: `lib/features/academic/presentation/screens/professor_dashboard_screen.dart`
Route: `/professor-dashboard`

DOMAIN: academic
PURPOSE: Aggregates professor profile metrics, two latest authored announcements, active groups, and role-gated links to advisor approval, dean assignment, TA management, file upload, and TA chat.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Aggregates professor profile metrics, two latest authored announcements, active groups, and role-gated links to advisor approval, dean assignment, TA management, file upload, and TA chat.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: courses.manage, grades.manage
ENTRY POINTS: Route declaration `/professor-dashboard` at `lib/core/router/routes/academic_routes.dart:71`; UI producers: `lib/features/home/presentation/screens/control_dashboard_screen.dart`. Route gate: grades.manage OR courses.manage. state.extra: state.extra optional/fallback.
EXIT / NEXT DESTINATIONS: Route /professor-dashboard declared academic_routes.dart:71; state.extra optional; control dashboard producer `/professor-dashboard` (source route evidence). manage-groups, advisor-approval, dean-assignment, manage-tas (passes profile extra), professor-chat (passes profile extra). Upload opens dialog. Urgent News and Shared Files management callbacks are empty no-op.

### USER GOAL

Aggregates professor profile metrics, two latest authored announcements, active groups, and role-gated links to advisor approval, dean assignment, TA management, file upload, and TA chat.

### VISIBLE STRUCTURE

professorProfileProvider async spinner/error; null data gives Scaffold/AppBar course-management title/no-data. Loaded: GlassScaffold or Scaffold → CustomScrollView → `_ImmersiveHeader` SliverAppBar (gradient, live-now pill, welcome first-name text, professor name/department/office symbol per header source) → padded SliverList: `_BentoStatsGrid` two rows (students/rating, TAs/office-hours) → if announcements nonempty section heading + first two `_AnnouncementsList` cards → course-management section header with manage-groups action → `_GroupsBentoList` → `_QuickActionsPanel` (Urgent News, Upload Files, Messages tiles) → `_ManagementGrid` (permission-gated advisor request/assignment rows, manage TAs, Shared Files).

### COMPONENT TREE

ProfessorDashboardScreen → professorProfileProvider.when → GlassScaffold/Scaffold → CustomScrollView → `_ImmersiveHeader`; SliverPadding/SliverList → `_BentoStatsGrid`/`_BentoCard` → optional `_SectionHeader`/`_AnnouncementsList` → `_SectionHeader` → `_GroupsBentoList` → `_QuickActionsPanel`/`_ActionTile` → `_ManagementGrid`/`_ManagementRow`; Upload Files → `CourseFileUploadDialog` → `_uploadCoursesProvider`/AcademicRepository.getCoursesByProfessor + ProfessorRepository.uploadSharedFile. Companion parts: professor_dashboard_header.dart, _groups.dart, _announcements.dart, _actions.dart, _management.dart.

### DATA DISPLAYED

Profile: first token of name in hardcoded English Welcome back string, profile.name, department, officeSymbol. Metrics: total student count sum from group_members count; generalRating to 1 decimal when totalRatings>0 else em dash; TA count; office-hours record count. Up to two announcements: title, content truncated to 2 lines, urgent badge if priority urgent, created date formatted localized `MMM dd, yyyy`. Groups: name, description, studentCount. Management rows show pending advisor requests, unassigned student counts (async provider), TA count, sharedFiles count. Static `Live Now` indicator does not reflect live source.

### DATA SOURCES

professorProfileProvider → authControllerProvider.user.id → ProfessorRepository.getFullProfessorProfile: SELECT profiles; professor_details (42501 caught as optional); departments name; active teaching_assistants + TA full_name; active student_groups + group_members(count); authored non-deleted announcements order created_at desc limit 5; uploader-owned non-deleted shared_files order date desc limit 5; office_hours → ProfessorProfile then UI metrics. `_ManagementGrid` watches authController permissions; if students.advise then pendingRequestCountProvider → AdvisorRepository.getPendingRequestCount → registration_requests; if students.assign_advisor then unassignedStudentsCountProvider(collegeId) → AdvisorRepository.getCollegeStudents/profile directory scope. Upload dialog course provider → AcademicRepository.getCoursesByProfessor → courses assignments.

WRITE PATHS: Upload Files button opens CourseFileUploadDialog. Course select + non-empty title/file max 50 MiB, extension whitelist; uploadSharedFile checks auth uid equals professorId/title/file/size, maps MIME/type, uploads bytes to Storage bucket course_files at `{course_uuid}/{uploader_uuid}/{shared_files_uuid}/{filename}`, then INSERT shared_files metadata; on metadata insert failure removes uploaded object and rethrows. Dialog invalidates professorProfileProvider and closes on success; catches failure and shows localized error.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

Nested upload form: course DropdownButtonFormField required for submit; title TextField required by `_upload` guard (button disabled does not include title emptiness, so clicking with missing title returns silently); local XFile picker; file nonzero and ≤50 MiB; extension whitelist pdf/doc/docx/pptx/xlsx/txt/jpg/jpeg/png/webp/mp4/webm; no title max length. Backend enforces uid ownership, file bytes/size, title and MIME support; Storage + shared_files targets above.

### SCREEN STATES

Provider loading/error; null profile no_data; loaded profile. Announcement section absent when none; dashboard groups/data lists reflect empty collections. Advisor request and unassigned student count providers can be loading/error; code renders nullable `.value` count (no explicit error/loading state). Upload dialog has courses loading/error/empty, form idle, invalid file/error, uploading busy state, success close, failure error.

### SECURITY

Route gate any `courses.manage` or `grades.manage`. Profile read queries use table RLS; professor details optional 42501. TA and files reads use row scope. Upload shared_files insert RLS requires uploader=auth.uid, materials.upload, and can_teach_course(course) or can_manage_course(course). Storage course_files insert policy validates path/course/uploader and course teaching/management scope (migration 20260928180000). BACKEND_AUTH_VERIFIED for policy predicates inspected; UI route gate does not imply materials.upload. Advisor count paths are read-only and separately scoped by AdvisorRepository/RLS.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: sliver page with two fixed Row-based metric grids and padded vertical list; no width breakpoint/adaptive scaffold/desktop layout. Upload dialog fixed 320px width, sheet-independent dialog scroll.

### RTL / LTR

Most section labels use t.academic; `_ImmersiveHeader` hardcodes English “Welcome back, ” and “Live Now” uses localized label (source header). Announcements title literal “Announcements”. Dates via localized extracted.mmm_dd_yyyy; department/profile values model. Arabic mirrored positioning of decorative brain using isArabic, but left/right alignment elsewhere physical.

### LIGHT / DARK

StyleController selects GlassScaffold vs Scaffold; inner cards always GlassContainer. Header custom indigo gradient; numerous hardcoded status colors; GoogleFonts and flutter_animate fade/slide + repeating live-dot scale; no image/logo.

### TEST COVERAGE

No ProfessorDashboardScreen widget/action E2E or upload repository/dialog test matched the test-source search. Exact route guard tests cover admission only.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: COURSES + UNIVERSITY + PROFILE_MORE. Dashboard function-level actions and required data/permissions are preserved in `UI_A0_DASHBOARD_LEGACY_INVENTORY.md`; no dashboard function is removed or migrated in UI-A0C.


## SCREEN: ACAD-012

Current name: Professor profile: profile.name
Arabic title: الملف الشخصي للأستاذ: profile.name
English title: Professor profile: profile.name
Title key: `dynamic/hardcoded, see source evidence`
Class: `ProfessorProfileScreen`
File: `lib/features/academic/presentation/screens/professor_profile_screen.dart`
Route: `/professor-profile`

DOMAIN: academic
PURPOSE: Displays a ProfessorProfile object supplied through route state: professor identity and quick actions, urgent announcements, teaching assistants, student groups, shared files, and office hours.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Displays a ProfessorProfile object supplied through route state: professor identity and quick actions, urgent announcements, teaching assistants, student groups, shared files, and office hours.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: courses.manage, grades.manage
ENTRY POINTS: Route declaration `/professor-profile` at `lib/core/router/routes/academic_routes.dart:61`; UI producers: `lib/features/onboarding/presentation/screens/academic_staff_screen.dart`. Route gate: grades.manage OR courses.manage. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Route /professor-profile requires ProfessorProfile state.extra; absent extra returns RouteArgumentRecoveryScreen. AcademicStaffScreen directory producer calls `/professor-profile` with the selected profile. Back uses context.backToHorus. Quick actions currently do not navigate. No external deep-link config.

### USER GOAL

Displays a ProfessorProfile object supplied through route state: professor identity and quick actions, urgent announcements, teaching assistants, student groups, shared files, and office hours.

### VISIBLE STRUCTURE

Semantics wrapper with Axe signature → GlassScaffold or themed Scaffold → CustomScrollView → `_buildGlassSliverAppBar` pinned GlassSliverAppBar with back, avatar/profile name/department/office details → padded SliverList: `_buildQuickActions` two Message/Office Hours buttons → `_buildUrgentAnnouncements` → `_buildTAsSection` → `_buildGroupsSection` (group cards with Join) → `_buildSharedFilesSection` (file rows and download icon) → `_buildOfficeHoursSection` (day/time/location/walk-in) → bottom spacer.

### COMPONENT TREE

ProfessorProfileScreen → styleControllerProvider/Theme.of → Semantics(Axe.axeSignature) → GlassScaffold/Scaffold → CustomScrollView → `_buildGlassSliverAppBar`/`_buildMiniTag` → `_buildQuickActions`/`_buildActionBtn` → `_buildUrgentAnnouncements`/`_buildSectionTitle` → `_buildTAsSection` → `_buildGroupsSection` → `_buildSharedFilesSection` → `_buildOfficeHoursSection`. Companion part files professor_profile_header.dart, professor_profile_announcements.dart, professor_profile_groups_files.dart.

### DATA DISPLAYED

ProfessorProfile.name, department, officeSymbol, role, generalRating, totalRatings, bio model value (profile repo query does not select bio, constructor fallback yields empty string for provider-sourced profile); announcement title/content/date/isUrgent; TA name/role/email; group name/description/studentCount/isJoined; shared file title/fileType/sizeLabel; office hour dayOfWeek/timeRange/location/isWalkIn. Announcement date uses date format in part source.

### DATA SOURCES

No screen-owned provider/repository read: `ProfessorProfile` is required route extra. Visible values come from producer AcademicStaffScreen profile object; route extra type checked in academic_routes.dart; profile provider’s getFullProfessorProfile path supplies the normal producer profile (same query chain as ACAD-011). Screen renders passed object. Static action feedback does not write.

WRITE PATHS: NONE — NOT APPLICABLE. Join group only displays localized Joined snackbar and does not call professorRepository.addMemberToGroup or insert group_members. Download only shows Downloading snackbar; no Storage download. Message/Office Hours quick action only shows “Clicked <title>” snackbar.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Only passed data is rendered; collections conditionally show their sections/empty representations according to companion part code. No loading/error/offline state owned by this screen. Snackbar-only feedback for join/download/quick action.

### SECURITY

Route gate courses.manage OR grades.manage. No screen-triggered backend operation, so backend mutation auth BACKEND_AUTH_NOT_APPLICABLE. Profile reads are performed by the producer’s professor repository and obey table RLS; screen’s state.extra is caller-supplied and route admission does not itself verify profile ownership.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT source classification: CustomScrollView with fixed padding/section cards; no MediaQuery, LayoutBuilder, breakpoint or alternate navigation structure in screen/parts.

### RTL / LTR

Sections use `professor.profile.*`; Join/download/clicked strings use professor/academic namespaces. Arabic and English generated translations exist. Some inline Snackbar strings interpolate values; no explicit Directionality. Header back arrow is source icon; check whether conditional on locale from header part. Several `.only(left/right)` paddings are physical, not directional.

### LIGHT / DARK

Theme.of primaryColor/scaffoldBackgroundColor plus StyleController glass/classic branch. GlassSliverAppBar and GlassContainer use hardcoded semantic colors in children; GoogleFonts and flutter_animate transitions on content. Axe Semantics identifier; no image/logo evidenced in main structure.

### TEST COVERAGE

No ProfessorProfileScreen widget/action test located; profile model/provider repository coverage does not certify snackbar controls.

### CLASSIFICATION / MIGRATION MAPPING

COURSES. Source-level evidence: Authenticated academic staff directory visitor with route capability and a supplied ProfessorProfile.; no redesigned destination is implemented.


## SCREEN: ACAD-013

Current name: Schedule builder (source hardcoded English)
Arabic title: Schedule builder (no Arabic localized title)
English title: Schedule builder (source hardcoded English)
Title key: `hardcoded literal`
Class: `ScheduleBuilderScreen`
File: `lib/features/academic/presentation/screens/schedule_builder_screen.dart`
Route: `/schedule-builder`

DOMAIN: academic
PURPOSE: Allows academic managers to build a semester timetable by selecting course, main group, optional section, weekday, activity type, duration, available time, professor TA and room; previews conflicts, saves/deletes slots, and manages registration windows and dean priority policy/snapshot.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Allows academic managers to build a semester timetable by selecting course, main group, optional section, weekday, activity type, duration, available time, professor TA and room; previews conflicts, saves/deletes slots, and manages registration windows and dean priority policy/snapshot.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: schedules.manage
ENTRY POINTS: Route declaration `/schedule-builder` at `lib/core/router/routes/academic_routes.dart:48`; UI producers: `lib/features/home/presentation/screens/control_dashboard_screen.dart`, `lib/features/academic/presentation/screens/daily_schedule_screen.dart`. Route gate: schedules.manage. state.extra: none.
EXIT / NEXT DESTINATIONS: Route /schedule-builder at academic_routes.dart:49; permission gate schedules.manage; no state.extra. Schedule screen `/schedule` is producer through Build timetable action only when auth has schedules.manage. Back uses context.backToHorus; tabs and selectors remain local on same route.

### USER GOAL

Allows academic managers to build a semester timetable by selecting course, main group, optional section, weekday, activity type, duration, available time, professor TA and room; previews conflicts, saves/deletes slots, and manages registration windows and dean priority policy/snapshot.

### VISIBLE STRUCTURE

Loading center/error → GlassScaffold or Scaffold → NestedScrollView → pinned GlassSliverAppBar(back, hardcoded Schedule builder title) → TabBar Timetable / Registration access → TabBarView. Timetable ListView: error card; dean-only Create Main Group card; course, main group, section, day, activity, duration, available time, TA dropdowns; building and room TextFields; conflict spinner/conflict cards or available status; Add timetable activity button; Published timetable heading and schedule ListTiles with delete. Registration access ListView: error card; registration-window title/scope explanation; course scope dropdown (professor only enabled); opening/closing date-time buttons; Save registration window; dean-only GPA tier editor (five tier rows with minimum GPA/open-after fields), Save GPA policy, Publish semester GPA snapshot and static instruction.

### COMPONENT TREE

ScheduleBuilderScreen/State → currentSemesterProvider + RegistrationRepository → NestedScrollView/GlassSliverAppBar/TabBar/TabBarView → `_builderTab` ListView → `_errorCard`, `_groupCreationCard`, `_field` wrappers/DropdownButtonFormFields, conflict list/`_conflictCard`, FilledButton, published `_scheduleCard`; `_accessTab` ListView → date/time pickers, band TextFields/buttons; helpers `_load`, `_loadGroupContext`, `_loadCourseContext`, `_loadPriorityBands`, `_refreshConflicts`, `_saveSlot`, `_deleteSlot`, `_saveWindow`, `_saveBands`, `_publishSnapshot`, `_createGroup`.

### DATA DISPLAYED

Active semester id/code is used but not visibly printed. Course code/name_en; group name/capacity; section name/capacity; days Sunday–Saturday; activity lecture/lab/tutorial/online; durations 30/60/90/120/180/240 min; candidate start/end times; conflict reason strings; selected slot start/end; TA full name; entered building/room; published slot course code/name, section or All group, day, start/end HH:mm, activity, building, room; registration scope label, opening/closing DateTime.toLocal() string; Tier 1–5, minimum GPA and opens-after minutes. Static subtitle/instructions are not data-derived.

### DATA SOURCES

ScheduleBuilderScreen._load → currentSemesterProvider (semester provider query) then registrationRepositoryProvider.fetchManagerCourses → RPC get_schedule_builder_courses; fetchManagerGroups → RPC get_schedule_builder_groups. Selected group → fetchManagerSections RPC get_schedule_builder_sections and SELECT schedules joined courses filtered registration_group_id. Selected course → RPC get_schedule_builder_teaching_assistants. Dean → RPC get_registration_priority_bands. Each course/group/section/day/duration/time/TA/room/building change invokes previewScheduleTimeSlots RPC, which returns candidate starts/ends/conflicts. SQL functions are SECURITY DEFINER and scope through s1_can_manage_academic_scope.

WRITE PATHS: Add timetable activity → preview verified `_canSave` → saveScheduleSlot RPC save_schedule_slot (server validates course/group/section/professor/TA, serializes writes, rejects conflicts, materializes course_sections/subsections and inserts schedules). Delete → deleteScheduleSlot RPC delete_schedule_slot. Save registration window → save_registration_window RPC inserts/updates registration_windows. Save GPA policy → set_registration_priority_bands RPC deletes+inserts five bands. Publish snapshot → publish_registration_priority_snapshot RPC inserts publication and student priority snapshots. Dean Create Main Group → create_registration_group RPC inserts registration_groups/registration_sections.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

Course/group/section/day/activity/duration/time/TA dropdowns; building/room optional TextFields. Save slot requires no saving, empty conflict list, semester/course/group/professor ids; room/building trimmed and nullable for preview, trimmed for write. Window open/close required, strictly opening<closing in UI and RPC; professor course scope, other scope inferred role. Five GPA minimum/offset TextFields initialized from RPC; code parses doubles/ints, no inline validators, exceptions shown as error card; server enforces exactly five tiers, GPA 0–4 tier order/offset monotonicity. Create group name, integer capacity default "90", comma-separated section names default "B1, B2, B3"; code trims nonempty section names; backend validates nonblank unique sections, capacity and 1–20 section names. Date picker firstDate now, lastDate now+2 years; selected time by showTimePicker.

### SCREEN STATES

Initial loading; initial load error (system exception/mapped AppException); manager courses/groups empty can leave selected ids null and no explicit no-data view; dependent TA read failure silently empties TA list; priority-band fetch error displays error card; conflict refresh pending spinner, available, selected-time-not-available, RPC error; save busy/disabled and success refresh, RPC error; save-window/policy/snapshot/group errors and success snackbars; timetable list empty has no explicit empty state. No offline/retry control.

### SECURITY

Schedule-builder SECURITY DEFINER RPCs enforce auth and `s1_can_manage_academic_scope`; save/delete schedule validate scope and existing schedule ownership by same scope helper. Group create explicitly requires get_my_role=dean and scope; set bands additionally dean + courses.manage; publish requires dean + scope; window requires scope and active semester + prior priority publication. RPC EXECUTE grants in migration are authenticated; RLS is not relied on as the sole boundary for these definer writes. BACKEND_AUTH_VERIFIED for these source predicates, including schedule conflict validator; role-specific UI controls are not security boundaries.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT: NestedScrollView, two TabBar lists, 16px padding and paired Expanded rows; no breakpoint or adaptive navigation. _groupCreationCard fields stack; no tablet/desktop source alternative.

### RTL / LTR

Nearly all screen labels, errors, tab names, date/time labels and helper messages are hardcoded English; generated localization not used in screen. Weekday values lowercase English; DateTime.toLocal() uses platform default formatting. Back icon arrowLeft is not directional. Physical left/right spacing; no Directionality.

### LIGHT / DARK

StyleController selects GlassScaffold vs Scaffold; GlassSliverAppBar always used; foreground uses Theme color outside glass. GlassContainer for fields/group card; many hardcoded white/red/green Colors and labels; GoogleFonts Outfit. No imagery/animations.

### TEST COVERAGE

`test/features/academic/schedule_builder_layout_test.dart` widget tests mock RPC names and inspect layout; they do not establish backend RPC/RLS integration or successful action E2E. Relevant SQL/RPC test coverage should be separately sourced; no screen runtime E2E claim.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.


## SCREEN: ACAD-014

Current name: Specialization Projects
Arabic title: مشاريع التخصص
English title: Specialization Projects
Title key: `academic.specialization_projects`
Class: `SpecializationProjectsScreen`
File: `lib/features/academic/presentation/screens/specialization_projects_screen.dart`
Route: `/specialization-projects`

DOMAIN: academic
PURPOSE: Lists department-project records for the signed-in profile’s department, showing localized title/description, status badge and creation date; missing department and empty result render no-projects state.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Lists department-project records for the signed-in profile’s department, showing localized title/description, status badge and creation date; missing department and empty result render no-projects state.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, freshman, regular_student, student, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: courses.enroll, courses.manage
ENTRY POINTS: Route declaration `/specialization-projects` at `lib/core/router/routes/academic_routes.dart:36`; UI producers: `Repository-wide route producer search found no UI/programmable producer. Route declaration is the only app callsite; the class remains available by direct address subject to course capability.`. Route gate: courses.enroll OR courses.manage. state.extra: NOT FOUND — no extra/state required..
EXIT / NEXT DESTINATIONS: Route /specialization-projects is declared and guarded, but repository-wide search found no visible or programmatic producer; classify ORPHAN_CONFIRMED. Back returns via context.backToHorus. The route remains deep-linkable only if router is directly invoked; no external link configuration found.

### USER GOAL

Lists department-project records for the signed-in profile’s department, showing localized title/description, status badge and creation date; missing department and empty result render no-projects state.

### VISIBLE STRUCTURE

Without department id: GlassScaffold/Scaffold → CustomScrollView → GlassSliverAppBar(back/title) → SliverFillRemaining centered folderX + no-projects text. With department id: same appbar → SliverPadding 20 → provider state loading/error or empty state or SliverList of `_buildProjectCard`s. Card: localized title/status badge; localized/fallback description; local date YYYY-MM-DD; Project Details button whose callback is empty.

### COMPONENT TREE

SpecializationProjectsScreen → authControllerProvider.profile.departmentId → departmentProjectsProvider(departmentId) → AcademicRepository.getDepartmentProjects → GlassScaffold/Scaffold → CustomScrollView/GlassSliverAppBar → SliverPadding → loading/error/empty SliverFillRemaining OR SliverList → `_buildProjectCard` → `_buildStatusBadge`/Project Details button.

### DATA DISPLAYED

Department id scopes query but is not shown. DepartmentProjectModel titleEn/titleAr, descriptionEn/descriptionAr, status.name and createdAt converted to local date string YYYY-MM-DD. Project id not shown.

### DATA SOURCES

Screen watches authControllerProvider profile departmentId; departmentProjectsProvider(departmentId) → AcademicRepository.getDepartmentProjects → SELECT department_projects(id,department_id,title_en,title_ar,description_en,description_ar,status,created_at) WHERE department_id ORDER BY created_at DESC → DepartmentProjectModel → cards. No writes/realtime.

WRITE PATHS: NONE — NOT APPLICABLE. Project Details button is empty callback; no details route/dialog/backend action was located elsewhere for this control.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Missing department shows empty no-projects screen; provider loading spinner; provider error displays hardcoded Error: $err; loaded empty shows no-projects state; loaded list. No retry/offline states.

### SECURITY

Route requires courses.enroll OR courses.manage. Query is filtered by profile.departmentId. `department_projects_read_scope` policy in 20260928170000 permits same-department actor or can_manage_department(department_id); backend row scope is source-verified.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: vertical sliver list, fixed 20px padding, no adaptive breakpoint/grid; no tablet/desktop alternative.

### RTL / LTR

Title t.academic.specialization_projects, empty state t.extracted.no_projects_available_yet; generated Arabic/English translations. Project title localized by locale; Arabic description falls back to English, English uses descriptionEn. Error and details button hardcoded English. Back arrow is physical arrowLeft; card paddings physical.

### LIGHT / DARK

StyleController GlassScaffold/classic Scaffold; GlassSliverAppBar and GlassContainer card, hardcoded white/red colors, GoogleFonts; flutter_animate card transitions. No images/logo.

### TEST COVERAGE

No exact SpecializationProjectsScreen widget/provider/route test located; no E2E.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.


## SCREEN: ACAD-015

Current name: Results Analysis
Arabic title: تحليل النتائج
English title: Results Analysis
Title key: `academic.results_analysis`
Class: `SubjectResultsScreen`
File: `lib/features/academic/presentation/screens/subject_results_screen.dart`
Route: `/subject-result`

DOMAIN: academic
PURPOSE: Shows one published grade at a time in a selectable subject carousel and lets the user switch among three presentation layouts (immersive, analytical, minimal).
PRIMARY USER: Authenticated user with route admission: academic_advisor, freshman, regular_student, student and other granted roles. Task: Shows one published grade at a time in a selectable subject carousel and lets the user switch among three presentation layouts (immersive, analytical, minimal).
SUPPORTED ROLES: academic_advisor, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: grades.read
ENTRY POINTS: Route declaration `/subject-result` at `lib/core/router/routes/academic_routes.dart:32`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`. Route gate: grades.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Route `/subject-results` is declared and permission-gated; search found no UI producer, ORPHAN_CONFIRMED. Back uses context.backToHorus. Subject carousel/layout switch do not navigate.

### USER GOAL

Shows one published grade at a time in a selectable subject carousel and lets the user switch among three presentation layouts (immersive, analytical, minimal).

### VISIBLE STRUCTURE

Loading centered spinner; error localized academic.error; empty records standalone AppBar and academic.no_data. Loaded: GlassScaffold or Scaffold → CustomScrollView → GlassSliverAppBar(back/title results analysis/_LayoutSwitcher with 3 icon options) → `_SubjectScroller` horizontally arranged subject choices → padded SliverToBoxAdapter → AnimatedSwitcher containing selected `_ImmersiveLayout`, `_AnalyticalLayout`, or `_MinimalLayout`. Immersive shows course code/name/grade, circular score out of 100, two em dash insight placeholders and component cards. Analytical shows component progress rows and total/grade stats. Minimal shows name/grade and fixed two-column component grid.

### COMPONENT TREE

SubjectResultsScreen → studentGradesProvider → legacyGradeView per record → GlassScaffold/Scaffold → CustomScrollView/GlassSliverAppBar → `_LayoutSwitcher` + `_SubjectScroller` → AnimatedSwitcher → `_ImmersiveLayout` or `_AnalyticalLayout`/`_StatCard` or `_MinimalLayout`/GridView; immersive component list uses `_ComponentCard`. Companion parts subject_scroller.dart, subject_layout_switcher.dart, subject_immersive_layout.dart, subject_analytical_layout.dart, subject_minimal_layout.dart, subject_result_components.dart.

### DATA DISPLAYED

For selected published GradeRecord: course name localized with English/code/id fallback; course code or courseId; gradeLetter or em dash; total percentage score rounded to integer for gauge, raw total rendered as percentage analytical stat; GPA points and credit hours are in data transform but not rendered. Component labels coursework/midterm/practical project/final exam; each component score. Component max is null in legacyGradeView but displayed as `/null`; analytical layout divides score by null max, a source-level runtime failure risk. Total max hardcoded 100. Insight values are fixed em dashes.

### DATA SOURCES

studentGradesProvider → authControllerProvider.user.id → AcademicRepository.getStudentGrades → SELECT grades joined course fields including published status and components → GradeRecord list filtered isPublished → legacyGradeView(grade,index) computes localized name, code, grade, points, credits, score/rounded score, hardcoded max=100, color by index mod palette, four component objects with score and max=null → local selectedSubject/selectedLayout state → layout widget.

WRITE PATHS: NONE — NOT APPLICABLE. Carousel/layout changes update local Hook state only.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Provider loading/error/empty/loaded. Loaded state has selectedSubject and selectedLayout Hook state; if refreshed records shorter than index, selection resets to zero. No retry/offline. Component scores nullable; no explicit absent component state.

### SECURITY

Route gate grades.read. Grade RLS `grades_read_owner_staff_or_reviewer` allows self rows only with grades.read or scoped staff/reviewer; query uid is auth user. BACKEND_AUTH_VERIFIED for read policy path as recorded for ACAD-001/007.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT via GridView crossAxisCount=2 in minimal layout; otherwise fixed sliver/card layout, no width breakpoint or tablet/desktop alternative.

### RTL / LTR

Title `t.academic.results_analysis`; academic component labels are localized; course names selected Arabic/English; layout stat labels have direct Arabic/English ternary. Insight placeholders hardcoded em dash and denominator phrase OUT OF 100 hardcoded English/Arabic. Back icon arrowLeft is not directional; physical paddings.

### LIGHT / DARK

StyleController chooses GlassScaffold/classic Scaffold; layouts use GlassContainer; grade colors are hardcoded rotating legacyAcademicColors; static insights placeholders; GoogleFonts/flutter_animate AnimatedSwitcher fade+scale. No images/logo.

### TEST COVERAGE

No SubjectResultsScreen widget test located. AcademicSummary unit test exercises summary calculations, not this screen or layout controls. No E2E.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.


## SCREEN: ACAD-016

Current name: Academic Journey
Arabic title: رحلة أكاديمية
English title: Academic Journey
Title key: `academic.academic_journey`
Class: `TranscriptScreen`
File: `lib/features/academic/presentation/screens/transcript_screen.dart`
Route: `/transcript`

DOMAIN: academic
PURPOSE: Presents published grades grouped by semester as a transcript timeline, with a cumulative summary card and per-course code/name/letter-grade/credit cards.
PRIMARY USER: Authenticated user with route admission: academic_advisor, freshman, regular_student, student and other granted roles. Task: Presents published grades grouped by semester as a transcript timeline, with a cumulative summary card and per-course code/name/letter-grade/credit cards.
SUPPORTED ROLES: academic_advisor, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: grades.read
ENTRY POINTS: Route declaration `/transcript` at `lib/core/router/routes/academic_routes.dart:24`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`. Route gate: grades.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Route /transcript declared academic_routes.dart:25, requires grades.read; Control Dashboard is visible producer in route evidence; backToHorus returns previous destination. No route payload.

### USER GOAL

Presents published grades grouped by semester as a transcript timeline, with a cumulative summary card and per-course code/name/letter-grade/credit cards.

### VISIBLE STRUCTURE

Loading centered spinner; error standalone scaffold with localized error; empty standalone AppBar + no_data. Loaded: GlassScaffold or Scaffold → CustomScrollView → GlassSliverAppBar(back, academic journey title) → summary SliverToBoxAdapter `_AcademicSummary` (level, standing, Active chip, cumulative GPA, earned credits, progress and graduation progress bar) → SliverList of `_SemesterTimelineNode`s; each node has timeline marker/connector, semester name, semester GPA and credits badges, `_TranscriptCourseCard` list; bottom spacer.

### COMPONENT TREE

TranscriptScreen → studentGradesProvider → AcademicSummary.fromGrades and per-semester groups → legacyGradeView → GlassScaffold/Scaffold → CustomScrollView/GlassSliverAppBar → `_AcademicSummary` → SliverList/`_SemesterTimelineNode` → `_buildSmallBadge` + `_TranscriptCourseCard`.

### DATA DISPLAYED

Published grade course name/code/letter grade/course credit hours; each semester code/name, GPA computed from published grades with credits and GPA points, recorded credit sum. Summary cumulative GPA to two decimals or em dash, earned credits. `totalRequired` is always null: level is literal em dash; standing label is always “Excellent”; status always “Active”; progress percentage is em dash and bar value zero; required credits not available.

### DATA SOURCES

studentGradesProvider → auth user id → AcademicRepository.getStudentGrades → SELECT grades joined course fields, filter isPublished → AcademicSummary.fromGrades; group by semester; calculate semester GPA/credits; each row transformed by legacyGradeView → transcript timeline. No screen-owned second repository query.

WRITE PATHS: NONE — NOT APPLICABLE.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Provider loading/error/empty/loaded; summary has null GPA fallback em dash; records grouped by semester; no retry/offline. Missing graduation threshold produces fixed zero progress and placeholders rather than an unavailable state.

### SECURITY

Route gate grades.read; grade owner/staff/reviewer RLS as in ACAD-001/007; query is by authenticated uid. BACKEND_AUTH_VERIFIED for grade read.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT: vertical CustomScrollView, three-column summary Row, semester timeline Row and fixed content padding; no breakpoint/adaptive alternative.

### RTL / LTR

Academic journey/GPA/credits/progress/graduation labels localized; “Excellent”, “Active”, “Cr” and em dash/level placeholder are hardcoded; semester identifier from backend. Back icon arrowLeft and left/right alignment are non-directional/physical. Arabic/English course name selected in legacyGradeView.

### LIGHT / DARK

StyleController glass/classic scaffold; GlassContainer summary and course cards; hardcoded indigo/green/white colors and grade palette; GoogleFonts, fade/slide animation; no images/logo.

### TEST COVERAGE

`test/features/academic/academic_summary_test.dart` covers AcademicSummary calculation only, not TranscriptScreen rendering/timeline or interaction. No widget/route/E2E test located.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.


## SCREEN: AUTH-017

Current name: Access is pending
Arabic title: الصلاحية قيد الانتظار
English title: Access is pending
Title key: `auth.access_pending.title`
Class: `AccessPendingScreen`
File: `lib/features/auth/presentation/screens/access_pending_screen.dart`
Route: `/access-pending`

DOMAIN: auth
PURPOSE: Explains why an authenticated session cannot enter the application because the profile is missing, profile loading failed, or another access-pending condition applies; offers sign out to return to login.
PRIMARY USER: No current route-granted user; reusable/unrouted class.. Task: Explains why an authenticated session cannot enter the application because the profile is missing, profile loading failed, or another access-pending condition applies; offers sign out to return to login.
SUPPORTED ROLES: NONE — no route role grant / route is unrouted. Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/access-pending` at `lib/core/router/routes/auth_routes.dart:17`; UI producers: `lib/core/router/route_guard.dart:redirectForAuthState → /access-pending for identity with no active role/profile or failed/inactive/banned state`. Route gate: none. state.extra: AuthState/identity state determines redirect; route itself has no extra..
EXIT / NEXT DESTINATIONS: Route `/access-pending` declared in auth_routes.dart and route guard redirects authenticated users without role here; also AuthController profile load failure routes here. Sign out goes `/login`.

### ENTRY / EXIT NAVIGATION

Direct/guard entry: `/access-pending` when authenticated identity has no active role, profile missing, inactive/banned, or profile-load failure (see `redirectForAuthState`). Exit: sign out then `/login`.

### USER GOAL

Explains why an authenticated session cannot enter the application because the profile is missing, profile loading failed, or another access-pending condition applies; offers sign out to return to login.

### VISIBLE STRUCTURE

Scaffold → SafeArea → centered Padding(AppSpacing.xl) → ConstrainedBox(maxWidth 480) → AppCard(AppSpacing.xxl) → Column: shieldAlert icon colored by theme primary, localized title, auth-error-specific body copy (`profile_missing`, `profile_load_failed`, otherwise generic), AppButton sign out.

### COMPONENT TREE

AccessPendingScreen → authControllerProvider.error → Scaffold/SafeArea/Center/Padding/ConstrainedBox/AppCard/Column/Icon/Text/Text/AppButton.

### DATA DISPLAYED

No user/profile values. Error code selects one of three localized explanations; title/body/sign_out copy from t.auth.access_pending.

### DATA SOURCES

authControllerProvider state only; auth error value maps to localized copy. No screen backend data query.

WRITE PATHS: Sign out button → AuthController.signOut → local auth state reset, profile subscription/role timer disposed, Supabase Auth signOut request; then context.go(/login) if mounted. Supabase SDK auth endpoint, no app table mutation.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Copy varies with auth error code profile_missing/profile_load_failed/default; sign out starts and on completion goes login. If signout remote request errors, controller records sign_out_failed but local state is signed out; screen does not display that error before route change.

### SECURITY

Route is authenticated-only in route guard but route capability set is empty; guard explicitly allows `/access-pending` to signed-in identity lacking app role. No business-data access. Auth backend validates/revokes session. BACKEND_AUTH_VERIFIED for auth SDK signOut behavior at source level.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT: centered maxWidth 480 ConstrainedBox and SafeArea; no breakpoint-specific layout.

### RTL / LTR

All title/body/button variants use t.auth.access_pending, with locale evidence in generated files; no explicit Directionality or icon direction. Text centered.

### LIGHT / DARK

Theme.of primary color/title style; AppCard/AppButton app tokens; no hardcoded custom colors, assets, animation or imagery beyond shield icon.

### TEST COVERAGE

Route guard tests exercise access-pending redirect; no exact AccessPendingScreen widget/action test located.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.


## SCREEN: AUTH-018

Current name: Forgot Password
Arabic title: هل نسيت كلمة السر
English title: Forgot Password
Title key: `settings.forgot_password`
Class: `ForgotPasswordScreen`
File: `lib/features/auth/presentation/screens/forgot_password_screen.dart`
Route: `/forgot-password`

DOMAIN: auth
PURPOSE: Presents an in-person Student Affairs recovery instruction or an online recovery form; online submit validates local email prefix, phone presence, and an ID upload flag before requesting Supabase password reset email. The ID upload flag is immutable false and its tap only shows no_data, so that method cannot pass validation.
PRIMARY USER: Public/signed-out user. Task: Presents an in-person Student Affairs recovery instruction or an online recovery form; online submit validates local email prefix, phone presence, and an ID upload flag before requesting Supabase password reset email. The ID upload flag is immutable false and its tap only shows no_data, so that method cannot pass validation.
SUPPORTED ROLES: public Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/forgot-password` at `lib/core/router/routes/auth_routes.dart:9`; UI producers: `lib/features/settings/presentation/screens/settings_screen_sections.dart`, `lib/features/auth/presentation/screens/login_screen.dart`. Route gate: none. state.extra: none.
EXIT / NEXT DESTINATIONS: Route `/forgot-password` public; producers LoginScreen and SettingsScreen; back button uses backToHorus; successful reset also backToHorus.

### ENTRY / EXIT NAVIGATION

Entry `/forgot-password` from LoginScreen `/login` (“Forgot Password?”) and SettingsScreen’s password recovery row. Exit backToHorus (typically login); no success exit is currently reachable through visible form.

### USER GOAL

Presents an in-person Student Affairs recovery instruction or an online recovery form; online submit validates local email prefix, phone presence, and an ID upload flag before requesting Supabase password reset email. The ID upload flag is immutable false and its tap only shows no_data, so that method cannot pass validation.

### VISIBLE STRUCTURE

GlassScaffold(resizeToAvoidBottomInset) → centered SingleChildScrollView → theme-selected logo image (dark/light) → animated GlassContainer → Column: localized forgot-password title/instructions; two `_MethodTab`s (Student Affairs/Online); AnimatedCrossFade: Student Affairs icon and hardcoded translated instruction, or online TextFormField email prefix with fixed @horus.edu.eg suffix, phone TextFormField, 120px ID upload GestureDetector, submit button; back TextButton. Submit opens non-dismissible spinner dialog, then snackbar; on success context.backToHorus.

### COMPONENT TREE

ForgotPasswordScreen/State → `_MethodTab` pair/local selected method → AnimatedCrossFade → `_buildStudentAffairsContent` OR `_buildOnlineContent` → TextFormFields/upload tile/ElevatedButton; `_submit` → AuthController.resetPassword; `_showUnavailableIdUpload`; GlassScaffold/GlassContainer; animated theme logo.

### DATA DISPLAYED

No account profile values. User enters email prefix and phone; fixed university email suffix; ID upload tile state always false; Student Affairs recovery instructions. Submit validation/error/success strings.

### DATA SOURCES

No provider read beyond authControllerProvider state after reset call.

WRITE PATHS: Online submit validates prefix (no @), nonempty phone, and `_isIdUploaded`; because final bool is false and tile does not set it, validation code `error_no_id` blocks call when online is selected. If reached, AuthController.resetPassword(email) calls Supabase Auth resetPasswordForEmail(normalizeUniversityEmail(email)); it checks university email and updates auth error/loading state. No app database table/storage write.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

Online email prefix required and must not contain @; appends @horus.edu.eg. Phone required but has no format validation and is not used in reset call. ID photo tile is displayed as required by `_submit` but `_isIdUploaded` is final false; tap shows academic.no_data, cannot attach file. No other fields.

### SCREEN STATES

Method tab local selection; Student Affairs instructions; Online form; progress AlertDialog; success/error snackbar; exceptions sent to ErrorHandler. ID upload always unavailable and displays no_data. Auth state may preserve previous user/profile during reset.

### SECURITY

Public auth recovery route; no route permission. Supabase Auth reset-password endpoint validates registered account/redirect config outside this screen. UI phone and ID requirements are not sent to backend by this call. BACKEND_AUTH_PARTIAL (service-specific verification flow not represented in called AuthController operation).

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT via resizeToAvoidBottomInset and SingleChildScrollView, fixed 24px page padding; no max-width/breakpoint; image 100×100.

### RTL / LTR

Title/account/email/phone/upload/errors mostly generated t.auth; Student Affairs tab/instructions selected from explicit Arabic/English literals; email domain literal @horus.edu.eg; generated Arabic/English exist. No explicit Directionality; backToHorus button text uses localization.

### LIGHT / DARK

GlassScaffold hardcoded isGlass=true, GlassContainer; Theme.of text/color/brightness chooses logo path assets/images/Logo_dark.png vs Logo_light.png, but these exact asset paths differ from unrelated untracked Logo_*_1.png evidence; GoogleFonts, fixed colors, AnimatedCrossFade and flutter_animate fade/scale.

### TEST COVERAGE

No ForgotPasswordScreen widget/action test located. No screen-level reset action test matched the test-source search; Auth provider unit tests do not prove that this UI validation can reach the reset call. No route E2E.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.


## SCREEN: AUTH-019

Current name: Create a guest account
Arabic title: إنشاء حساب زائر
English title: Create a guest account
Title key: `auth.guest_registration.title`
Class: `GuestRegistrationScreen`
File: `lib/features/auth/presentation/screens/guest_registration_screen.dart`
Route: `/guest-registration`

DOMAIN: auth
PURPOSE: Creates a Horus guest/university account from full name, university email, and password confirmation, then routes an authenticated session to its initial destination or a confirmation-required session to login.
PRIMARY USER: Public/signed-out user. Task: Creates a Horus guest/university account from full name, university email, and password confirmation, then routes an authenticated session to its initial destination or a confirmation-required session to login.
SUPPORTED ROLES: public Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/guest-registration` at `lib/core/router/routes/auth_routes.dart:13`; UI producers: `Repository-wide app source search found no button/link/redirect producer. It is a public registered route with full account-creation form, but normal UI has no entry control.`. Route gate: none. state.extra: NOT FOUND — no extra/state required..
EXIT / NEXT DESTINATIONS: Route `/guest-registration` public. Entry from WelcomeScreen/route guard; Already have account goes `/login`; signed-up authenticated session uses resolveInitialDestination; no session goes `/login`.

### ENTRY / EXIT NAVIGATION

Route `/guest-registration` is public, but no in-app producer was found. Exit to initial authenticated destination or `/login`; secondary link `/login`.

### USER GOAL

Creates a Horus guest/university account from full name, university email, and password confirmation, then routes an authenticated session to its initial destination or a confirmation-required session to login.

### VISIBLE STRUCTURE

Scaffold → empty-title AppBar → SafeArea → centered SingleChildScrollView(AppSpacing.xl) → ConstrainedBox(maxWidth 480) → AppCard → Column: localized title/subtitle; AppTextField full name, university email, password, confirmation; AppButton create account with submitting state; sign-in TextButton.

### COMPONENT TREE

GuestRegistrationScreen/State → controllers + `_register` validation → authControllerProvider.notifier.signUp → Scaffold/AppBar/SafeArea/ScrollView/ConstrainedBox/AppCard/Column/AppTextField×4/AppButton/TextButton.

### DATA DISPLAYED

User-entered full name, email, password, password confirmation; localized validation/mismatch/confirmation-required/request-failed messages. Password is obscured.

### DATA SOURCES

Reads authControllerProvider after signUp for error/isAuthenticated and passes AuthState to resolveInitialDestination; no screen-specific data query.

WRITE PATHS: Submit → trim name; validate isUniversityEmail(email), password length ≥12, exact confirmation; AuthController.signUp normalizes email and calls Supabase Auth signUp(email,password,data full_name). Migration trigger public.handle_new_user() inserts profiles, guest user_roles, user_preferences, notification_preferences; guest grants explicitly exclude private/academic permissions. If session exists, loads profile; if confirmation required show snackbar and remain; error snackbar; success routes resolveInitialDestination or /login.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

Full name required after trim; email required via isUniversityEmail (university domain); password required and minimum 12 chars; confirmation required and must exactly equal password. Defaults empty. Password fields obscure. No max lengths or name format. Backend repeats university-email validation; password policy also server-owned.

### SCREEN STATES

Idle form; validation/mismatch snackbar; submitting spinner via AppButton; confirmation_required snackbar; request failure snackbar; authenticated success routes onward; unconfirmed success returns to login. No field-specific inline errors/offline retry.

### SECURITY

Supabase Auth signUp; migration 20260929192617_secure_guest_signup_and_permissions.sql trigger public.handle_new_user() is SECURITY DEFINER and ignores role claims in raw_user_meta_data; it inserts profile, canonical guest user_roles, user_preferences, notification_preferences. Backend-auth behavior BACKEND_AUTH_VERIFIED for least-privilege guest account provisioning.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT via centered maxWidth 480 and scroll/safe area; no breakpoint-specific alternative.

### RTL / LTR

All form labels/messages use `t.auth.guest_registration`, email hint `t.auth.login.email_hint`; generated Arabic/English. No explicit Directionality in screen; common AppTextField/AppCard components.

### LIGHT / DARK

Scaffold/AppBar/AppCard/AppTextField/AppButton use app theme/tokens; Theme.of text styles. No hardcoded custom colors/animation/images in this page.

### TEST COVERAGE

No GuestRegistrationScreen widget/action test located; route guard tests cover route policy only. No signup E2E.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.


## SCREEN: AUTH-020

Current name: Welcome Back
Arabic title: مرحباً بعودتك
English title: Welcome Back
Title key: `auth.login.welcome`
Class: `LoginScreen`
File: `lib/features/auth/presentation/screens/login_screen.dart`
Route: `/login`

DOMAIN: auth
PURPOSE: Authenticates a user using a Horus university email and password, shows validation/auth failures, and routes a loaded role/profile to its initial application destination.
PRIMARY USER: Public/signed-out user. Task: Authenticates a user using a Horus university email and password, shows validation/auth failures, and routes a loaded role/profile to its initial application destination.
SUPPORTED ROLES: public Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/login` at `lib/core/router/routes/auth_routes.dart:8`; UI producers: `lib/features/welcome/presentation/screens/welcome_screen.dart`, `lib/features/settings/presentation/screens/settings_screen_items.dart`, `lib/features/onboarding/presentation/screens/theme_screen.dart`, `lib/features/auth/presentation/screens/access_pending_screen.dart`, `lib/features/auth/presentation/screens/guest_registration_screen.dart`. Route gate: none. state.extra: none.
EXIT / NEXT DESTINATIONS: Route `/login` public; entry WelcomeScreen/startup and auth guard. Forgot password pushes `/forgot-password`. Successful authentication routes through resolveInitialDestination. No app-level route extra.

### ENTRY / EXIT NAVIGATION

Entry `/login` (welcome “already have an account”, auth redirect, guest-registration fallback). Exit successful sign-in via `resolveInitialDestination(AuthState)`; forgot-password link `/forgot-password`.

### USER GOAL

Authenticates a user using a Horus university email and password, shows validation/auth failures, and routes a loaded role/profile to its initial application destination.

### VISIBLE STRUCTURE

AnnotatedRegion<SystemUiOverlayStyle> → Scaffold(resizeToAvoidBottomInset) → Stack: dark/light three-stop gradient Container; RepaintBoundary/AnimatedBuilder/CustomPaint `_OrbsPainter`; blurred BackdropFilter overlay; SafeArea/centered scroll; animated `_buildLogo` with Hero asset; localized university name; `_buildLoginCard`: localized welcome/subtitle; email AppTextField with dynamic domain suffix; password AppTextField with PressFeedback eye toggle; forgot-password TextButton; animated GoldButton submit.

### COMPONENT TREE

LoginScreen/State → `_handleSignIn`/`_authErrorMessage`/`_showError` → AuthController.signIn + resolveInitialDestination → AnnotatedRegion/Scaffold/Stack/gradient/RepaintBoundary/AnimatedBuilder/_OrbsPainter/BackdropFilter/SafeArea/ScrollView → `_buildLogo` → `_buildLoginCard` → AppTextField×2/PressFeedback/TextButton/GoldButton.

### DATA DISPLAYED

Entered university email, optional visible fixed @horus.edu.eg suffix, entered password (masked by default), static localized university name/welcome/subtitle, auth errors (invalid email, sign-in failed, unconfirmed, network, too many attempts, unavailable account). No account identity displayed before success.

### DATA SOURCES

Screen reads authControllerProvider after signIn and calls resolveInitialDestination. AuthController.signIn → Supabase Auth signInWithPassword(normalizeUniversityEmail) → `_loadProfile`: SELECT profiles row; RPC get_my_profile_private; SELECT user_roles and role_permissions/role definitions/grants as recorded in auth_provider; AuthState then route guard maps role/permissions to destination.

WRITE PATHS: Sign-in calls Supabase Auth signInWithPassword; no application table write. Backend Auth returns session; auth provider then loads profile/roles/permissions. Route goes to resolveInitialDestination only when state authenticated.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is shared authorization refresh only.

### FORMS

Email input trimmed and required; must be university email according to isUniversityEmail; password nonempty; email suffix hint only shows while value contains no @ and auth normalizes email; password masked default, visibility button toggles. No client max length or password-strength validation.

### SCREEN STATES

Idle; empty field snackbar; invalid university email snackbar; submitting loading GoldButton; success route transition; mapped auth errors snackbars; unknown fallback maps to sign_in_failed; if auth returns no error and not authenticated, submitting flag resets. Password visibility toggles local state.

### SECURITY

Public login route; no route permission. Password verification/session issuance uses Supabase Auth. `get_my_profile_private()` is SECURITY DEFINER and filters `profiles.id=auth.uid()` plus `get_my_role() IS NOT NULL`; `user_roles` lookup is self-scoped by local RLS. Route guards recheck authenticated role/capabilities. BACKEND_AUTH_VERIFIED for the inspected profile/role load path; Auth identity/session is service-authoritative.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT: MediaQuery width; horizontal padding is 20% width when >600, otherwise 28, SafeArea/scroll and resizeToAvoidBottomInset. No alternate tablet shell.

### RTL / LTR

All visible labels/errors localized under t.auth.login and t.students.horus_university; Arabic/English keys present. `isArabic` controls directional animation offsets; forgot-password button uses AlignmentDirectional; app strings support mixed domain; no Directionality override.

### LIGHT / DARK

Theme brightness selects dark/light gradients, overlay/icon style/logo asset; theme.primaryColor for orbs/buttons; many hardcoded light/dark colors. GoogleFonts Cairo/Cinzel/Inter/Outfit, blur, animated Canvas orbs and logo Hero/fade/scale.

### TEST COVERAGE

`test/features/auth/login_screen_test.dart` covers selected LoginScreen widget behavior; `test/core/router/route_guard_test.dart` covers destination/guard functions. Check exact names/assertions in test file; no Supabase sign-in runtime E2E.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.


## SCREEN: COLL-021

Current name: College portal: localized college name
Arabic title: بوابة الكلية: اسم الكلية حسب اللغة
English title: College portal: localized college name
Title key: `dynamic/hardcoded, see source evidence`
Class: `CollegePortalScreen`
File: `lib/features/colleges/presentation/screens/college_portal_screen.dart`
Route: `/college-portal`

DOMAIN: colleges
PURPOSE: CollegePortalScreen shows overview statistics, description, dean, academic staff and departments for the selected StaticCollegeData college.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: CollegePortalScreen shows overview statistics, description, dean, academic staff and departments for the selected StaticCollegeData college.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: Route declaration `/college-portal` at `lib/core/router/routes/home_routes.dart:28`; UI producers: `lib/features/onboarding/presentation/screens/colleges_screen.dart`. Route gate: profiles.read. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Entry /college-portal with StaticCollegeData extra from CollegesScreen card. Back via context.backToHorus. Department/staff sections may open matching college department/staff screens with selected model payload; route callsites in routes.json.

### USER GOAL

CollegePortalScreen shows overview statistics, description, dean, academic staff and departments for the selected StaticCollegeData college.

### VISIBLE STRUCTURE

CustomScrollView → _buildSliverAppBar → SliverToBoxAdapter/Padding → Column: _buildStatsGrid, _buildAboutSection, _buildDeanSection, _buildStaffSection, _buildDepartmentsSection, bottom spacing. GlassScaffold or Scaffold by AppStyle. Part files: college_portal_overview.dart, college_portal_staff_sections.dart, college_portal_departments.dart.

### COMPONENT TREE

CollegePortalScreen
├── _CollegePortalScreenState
├── _buildSliverAppBar
└── SliverToBoxAdapter → Column
    ├── _buildStatsGrid → legacyCollegeStatsProvider
    ├── _buildAboutSection
    ├── _buildDeanSection → legacyCollegeStaffProvider
    ├── _buildStaffSection → legacyCollegeStaffProvider
    └── _buildDepartmentsSection → legacyCollegeDepartmentsProvider

### DATA DISPLAYED

College localized name, static college theme color, total students/courses/departments or stats returned by legacyCollegeStatsProvider, localized about/description, dean identity/avatar, staff names/roles/avatars, department names and counts. Async provider states appear in parts.

### DATA SOURCES

CollegePortalScreen receives StaticCollegeData via required route extra; watches styleControllerProvider. Stats/dean/staff/departments companion parts watch legacyCollegeStatsProvider, legacyCollegeStaffProvider, legacyCollegeDepartmentsProvider → InstitutionalRepository methods. These providers resolve current college records and associated staff/departments; no screen writes.

WRITE PATHS: NONE — NOT APPLICABLE. Read-only college directory portal.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME only where app auth infrastructure is active.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static source content; no explicit async state unless stated in visible structure.

### SECURITY

BACKEND_AUTH_PARTIAL — route payload is product-directory content; reads pass through InstitutionalRepository/RLS; exact read policy scope belongs to institutional migration trace.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT through CustomScrollView/sliver composition only; no internal breakpoints, grid width adaptation evidence.

### RTL / LTR

Uses locale-sensitive college.nameAr/nameEn and t.onboarding keys; Arabic/English profile names from records. Directional/back icon behavior source-based; no local Directionality override.

### LIGHT / DARK

AppStyle chooses GlassScaffold vs Scaffold; Theme.of and StaticCollegeData.themeColor, GlassContainer, hardcoded accents/spacing, profile images. No logo in this surface.

### TEST COVERAGE

No exact CollegePortalScreen full widget/action test found; related provider tests do not prove page E2E.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: UNIVERSITY. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ENRO-022

Current name: Registration Requests
Arabic title: طلبات التسجيل
English title: Registration Requests
Title key: `enrollment.registration_requests`
Class: `AdvisorApprovalScreen`
File: `lib/features/enrollment/presentation/screens/advisor_approval_screen.dart`
Route: `/advisor-approval`

DOMAIN: enrollment
PURPOSE: Lets an academic advisor filter registration requests, expand student/course details, enter optional notes, and approve or reject pending requests.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Lets an academic advisor filter registration requests, expand student/course details, enter optional notes, and approve or reject pending requests.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, registrar_officer, academic_advisor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: students.advise, registration.review
ENTRY POINTS: Route declaration `/advisor-approval` at `lib/core/router/routes/enrollment_routes.dart:19`; UI producers: `lib/features/home/presentation/screens/control_dashboard_screen.dart`, `lib/features/academic/presentation/screens/professor_dashboard_management.dart`. Route gate: registration.review OR students.advise. state.extra: none.
EXIT / NEXT DESTINATIONS: Route declaration with `students.advise`; dashboard producer visible only when auth hasPermission(students.advise). No extra; mutations stay on page.

### USER GOAL

Lets an academic advisor filter registration requests, expand student/course details, enter optional notes, and approve or reject pending requests.

### VISIBLE STRUCTURE

GlassScaffold/Scaffold → CustomScrollView → GlassSliverAppBar Registration Requests → horizontal All/Pending/Approved/Rejected chips → advisorRequestsProvider loading/error/data; empty HorusEmptyState or SliverList of GlassContainer/ExpansionTile cards. Card shows status icon, student name/optional ID, status badge, semester; expanded courses with localized names/ids and optional section, optional notes, and pending-only multiline notes TextField + Reject/Approve buttons.

### COMPONENT TREE

GlassScaffold/Scaffold → CustomScrollView → GlassSliverAppBar Registration Requests → horizontal All/Pending/Approved/Rejected chips → advisorRequestsProvider loading/error/data; empty HorusEmptyState or SliverList of GlassContainer/ExpansionTile cards. Card shows status icon, student name/optional ID, status badge, semester; expanded courses with localized names/ids and optional section, optional notes, and pending-only multiline notes TextField + Reject/Approve buttons.

### DATA DISPLAYED

Student full name/student number; request status; semester; course localized name or id; section name; optional advisor notes; selected filter.

### DATA SOURCES

AdvisorApprovalScreen → advisorRequestsProvider/AdvisorRequestsNotifier → AdvisorRepository.getAdvisorRequests SELECT registration_requests joined registration_request_courses/courses and student profiles where advisor_id=current uid → RegistrationRequest → local filterStatus. Approve/reject → notifier → repository UPDATE registration_requests(status,advisor_notes,reviewed_at) by id → RLS assigned advisor + students.advise or registration.review + can_review_student → refresh.

WRITE PATHS: No form except optional notes trimmed before approve/reject; no length validation. Approval/rejection only changes request status and notes, no registration RPC. Errors uncaught by action; list query catches repository errors and returns [] so may appear empty.

### REALTIME

FEATURE_DATA_REALTIME: NONE; global authorization channel is separate.

### FORMS

NONE beyond optional multiline review notes.

### SCREEN STATES

No explicit retry action; repository read catches and returns empty list. Mutation exceptions skip success snackbar/refresh.

### SECURITY

Mobile vertical slivers, horizontal filters, no breakpoint. Generated Arabic/English enrollment strings; status label locale-aware; physical card padding/no explicit Directionality. StyleController glass/classic, glass appbar/cards, hardcoded status colors, GoogleFonts + card fade animation. Route students.advise; read policy owner/advisor/reviewer; update policy advisor/permission or scoped reviewer, BACKEND_AUTH_VERIFIED. Tests: no screen widget/action test located; no E2E.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: vertical CustomScrollView and horizontal status-chip scroller, no breakpoint.

### RTL / LTR

All user-facing enrollment/status labels from generated strings; physical left/right card padding; no explicit Directionality.

### LIGHT / DARK

StyleController glass/classic branch; glass components, hardcoded status colors, GoogleFonts and card fade; no image.

### TEST COVERAGE

No exact widget/action test; runtime E2E NO.

### CLASSIFICATION / MIGRATION MAPPING

COURSES + UNIVERSITY


## SCREEN: ENRO-023

Current name: Advisor Assignment
Arabic title: تعيين مستشار
English title: Advisor Assignment
Title key: `enrollment.advisor_assignment`
Class: `DeanAdvisorAssignmentScreen`
File: `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart`
Route: `/dean-assignment`

DOMAIN: enrollment
PURPOSE: Lets a college-scoped manager search students, filter to unassigned, inspect current advisor and assign/remove an advisor.
PRIMARY USER: Authenticated user with route admission: rector, dean. Task: Lets a college-scoped manager search students, filter to unassigned, inspect current advisor and assign/remove an advisor.
SUPPORTED ROLES: rector, dean Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: students.assign_advisor
ENTRY POINTS: Route declaration `/dean-assignment` at `lib/core/router/routes/enrollment_routes.dart:23`; UI producers: `lib/features/home/presentation/screens/control_dashboard_screen.dart`, `lib/features/academic/presentation/screens/professor_dashboard_management.dart`. Route gate: students.assign_advisor. state.extra: none.
EXIT / NEXT DESTINATIONS: Route declaration `/dean-assignment`; ProfessorDashboard management row only when `students.assign_advisor`; no extra; screen has no in-content back button.

### USER GOAL

Lets a college-scoped manager search students, filter to unassigned, inspect current advisor and assign/remove an advisor.

### VISIBLE STRUCTURE

GlassScaffold/Scaffold → CustomScrollView → GlassSliverAppBar Advisor Assignment → search TextField + Unassigned Only toggle → nested advisors/students async loading/errors → filtered empty/list cards. Cards display student identity/assignment status and advisor DropdownButtonFormField with No advisor + advisor names.

### COMPONENT TREE

GlassScaffold/Scaffold → CustomScrollView → GlassSliverAppBar Advisor Assignment → search TextField + Unassigned Only toggle → nested advisors/students async loading/errors → filtered empty/list cards. Cards display student identity/assignment status and advisor DropdownButtonFormField with No advisor + advisor names.

### DATA DISPLAYED

Student full name, student number, advisor name/status, advisor names; search matches student name/id number.

### DATA SOURCES

College id from auth profile → collegeStudentsProvider → AdvisorRepository.getCollegeStudents → SECURITY DEFINER get_advisor_directory(college,false,false); collegeAdvisorsProvider → getCollegeAdvisors → SELECT profile_directory filtered academic_advisor/college; local search/filter. Dropdown → assign/removeAdvisorFromStudent → RPC assign_student_advisor → profiles.advisor_id update → invalidate students provider.

WRITE PATHS: Optional search, lowercase contains; nullable advisor selector, null removes assignment; no confirmation/catch/busy lock. RPC validates manager permission, active student/advisor roles and college scope.

### REALTIME

FEATURE_DATA_REALTIME: NONE.

### FORMS

Search is optional string; advisor selector nullable (null removes); no confirmation/validation UI.

### SCREEN STATES

Assignment RPC errors are uncaught; no busy state or retry.

### SECURITY

Mobile sliver list; no breakpoint. Generated enrollment translations; physical alignment; StyleController glass/classic, glass cards, hardcoded colors, GoogleFonts/flutter_animate. Route students.assign_advisor; RPC verifies auth, students.assign_advisor and same-college role checks (20260929205234); BACKEND_AUTH_VERIFIED. No screen action test/E2E.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: vertical sliver list, no width breakpoint.

### RTL / LTR

Generated enrollment translations; physical paddings and fixed chevron/icon directions.

### LIGHT / DARK

StyleController glass/classic; hardcoded status colors; GoogleFonts/animate.

### TEST COVERAGE

No exact widget/action test; runtime E2E NO.

### CLASSIFICATION / MIGRATION MAPPING

UNIVERSITY


## SCREEN: ENRO-024

Current name: Financial Portal
Arabic title: البوابة المالية
English title: Financial Portal
Title key: `enrollment.financial_portal`
Class: `InvoicesScreen`
File: `lib/features/enrollment/presentation/screens/invoices_screen.dart`
Route: `/invoices`

DOMAIN: enrollment
PURPOSE: Shows signed-in student invoices, derived balance/counts, local status filters, payment/help navigation and payment confirmation dialog; PDF and payment controls currently have no operation.
PRIMARY USER: Authenticated user with route admission: freshman, regular_student, student, class_representative. Task: Shows signed-in student invoices, derived balance/counts, local status filters, payment/help navigation and payment confirmation dialog; PDF and payment controls currently have no operation.
SUPPORTED ROLES: freshman, regular_student, student, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: finance.read
ENTRY POINTS: Route declaration `/invoices` at `lib/core/router/routes/enrollment_routes.dart:15`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`, `lib/features/home/presentation/screens/control_dashboard_screen.dart`, `lib/features/enrollment/presentation/screens/payment_screen.dart`. Route gate: finance.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Route `/invoices`; producers from payment/dashboard routes in route inventory; payment/help push routes; backToHorus; pay dialog stays local.

### USER GOAL

Shows signed-in student invoices, derived balance/counts, local status filters, payment/help navigation and payment confirmation dialog; PDF and payment controls currently have no operation.

### VISIBLE STRUCTURE

GlassScaffold/Scaffold → CustomScrollView → `_InvoicesAppBar` 200px gradient SliverAppBar → `_FinancialSummaryCard` shimmer/error/data with balance/overdue/paid/counts → `_QuickActionsRow` Pay/Download/History/Help → `_FilterTabBar` All/Unpaid/Paid/Overdue → heading → `_InvoicesList` loading/error/empty/cards → `_InvoiceCard` with status, description/id, amount, semester, dates, unpaid Pay chip; pay dialog has amount/description/cancel/confirm. Parts: invoice_summary_widgets, invoice_actions_widgets, invoice_list_widgets, invoice_card_widget, invoice_state_widgets.

### COMPONENT TREE

GlassScaffold/Scaffold → CustomScrollView → `_InvoicesAppBar` 200px gradient SliverAppBar → `_FinancialSummaryCard` shimmer/error/data with balance/overdue/paid/counts → `_QuickActionsRow` Pay/Download/History/Help → `_FilterTabBar` All/Unpaid/Paid/Overdue → heading → `_InvoicesList` loading/error/empty/cards → `_InvoiceCard` with status, description/id, amount, semester, dates, unpaid Pay chip; pay dialog has amount/description/cancel/confirm. Parts: invoice_summary_widgets, invoice_actions_widgets, invoice_list_widgets, invoice_card_widget, invoice_state_widgets.

### DATA DISPLAYED

Invoice id/description/descriptionAr/status/amount/currency/semester/createdAt/dueDate; remaining amount is computed from status (model has no partial paid amount); summary balance/paid/counts/overdue counts; dates formatted localized MMM dd yyyy.

### DATA SOURCES

studentInvoicesProvider → auth user id → EnrollmentRepository.getStudentInvoices SELECT invoices fields by student_id ordered created_at desc → Invoice; invoiceSummaryProvider derives summary and filteredInvoicesProvider filters local status. Payment dialog has no backend write.

WRITE PATHS: No form. PDF action shows preparing snackbar only. Payment confirm closes dialog and shows coming_soon; no gateway/provider/RPC/update.

### REALTIME

FEATURE_DATA_REALTIME: NONE.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Provider loading/error/empty/list; failed queries map to screen error; download/pay show snackbar only.

### SECURITY

Vertical sliver/cards, no breakpoint. Generated Arabic/English labels; inline Arabic/English confirmation copy; locale-aware back icon, physical paddings. StyleController glass/classic, green gradient, hardcoded status colors, GoogleFonts/intl/animate. Route finance.read; invoices RLS requires owner+finance.read or finance.read+can_review_student; BACKEND_AUTH_VERIFIED. No screen/action E2E.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: vertical sliver cards, no adaptive breakpoint.

### RTL / LTR

Generated enrollment labels; inline Arabic/English payment dialog, localized date formatting; locale-aware back icon.

### LIGHT / DARK

StyleController glass/classic; gradient/colors/cards/GoogleFonts/animations, no imagery.

### TEST COVERAGE

No exact widget/action or payment E2E.

### CLASSIFICATION / MIGRATION MAPPING

UNIVERSITY


## SCREEN: ENRO-025

Current name: Tuition Payment
Arabic title: الدفع الإلكتروني
English title: Tuition Payment
Title key: `payment.title`
Class: `PaymentScreen`
File: `lib/features/enrollment/presentation/screens/payment_screen.dart`
Route: `/payment`

DOMAIN: enrollment
PURPOSE: Displays invoice-derived total outstanding balance, names three payment methods and routes to invoices; no payment is initiated.
PRIMARY USER: Authenticated user with route admission: freshman, regular_student, student, class_representative. Task: Displays invoice-derived total outstanding balance, names three payment methods and routes to invoices; no payment is initiated.
SUPPORTED ROLES: freshman, regular_student, student, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: finance.read
ENTRY POINTS: Route declaration `/payment` at `lib/core/router/routes/enrollment_routes.dart:14`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`, `lib/features/enrollment/presentation/screens/invoice_actions_widgets.dart`, `lib/features/enrollment/presentation/screens/invoice_summary_widgets.dart`. Route gate: finance.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Route `/payment`; invoices destination via CTA, backToHorus. Three payment-method cards are not interactive.

### USER GOAL

Displays invoice-derived total outstanding balance, names three payment methods and routes to invoices; no payment is initiated.

### VISIBLE STRUCTURE

Loading spinner or error Scaffold; loaded GlassScaffold/Scaffold → CustomScrollView → GlassSliverAppBar(back/title) → balance card with 2-decimal EGP amount/outstanding label/View Invoices → Payment Methods heading and static Credit/Debit Card, Fawry, Bank Transfer rows with icons/chevrons.

### COMPONENT TREE

Loading spinner or error Scaffold; loaded GlassScaffold/Scaffold → CustomScrollView → GlassSliverAppBar(back/title) → balance card with 2-decimal EGP amount/outstanding label/View Invoices → Payment Methods heading and static Credit/Debit Card, Fawry, Bank Transfer rows with icons/chevrons.

### DATA DISPLAYED

totalBalance formatted two decimals + literal EGP; outstanding label; payment-method names.

### DATA SOURCES

invoiceSummaryProvider → studentInvoicesProvider → EnrollmentRepository.getStudentInvoices SELECT invoices by auth student id → InvoiceSummary.totalBalance. View Invoices pushes /invoices; method rows have no callbacks.

WRITE PATHS: NONE — NOT APPLICABLE. Method rows are display-only; no payment mutation.

### REALTIME

FEATURE_DATA_REALTIME: NONE.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Summary loading/error/data; zero balance remains a loaded state.

### SECURITY

Mobile vertical cards, no breakpoint. Payment/enrollment translations; EGP literal; fixed chevronRight. StyleController glass/classic, themed card/GlassContainer, hardcoded colors; no animation/images. Route finance.read and same invoice owner/reviewer RLS as ENRO-024. No screen action tests/E2E.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: vertical card layout, no breakpoints.

### RTL / LTR

Localized payment labels; EGP literal; chevronRight is non-directional.

### LIGHT / DARK

StyleController glass/classic, Theme and hardcoded card colors.

### TEST COVERAGE

No PaymentScreen widget/action/payment integration test.

### CLASSIFICATION / MIGRATION MAPPING

UNIVERSITY


## SCREEN: ENRO-026

Current name: Course Registration
Arabic title: التسجيل الأكاديمي
English title: Course Registration
Title key: `registration.title`
Class: `RegistrationScreen`
File: `lib/features/enrollment/presentation/screens/registration_screen.dart`
Route: `/registration`

DOMAIN: enrollment
PURPOSE: Lets an eligible student select a semester course set, one registration group and section for all selected courses, inspect prerequisite locks, priority window/GPA tier, live seat capacity and generated weekly timetable, review the bundle, and submit it atomically to confirm a locked registration.
PRIMARY USER: Authenticated user with route admission: registrar_officer, freshman, regular_student, student and other granted roles. Task: Lets an eligible student select a semester course set, one registration group and section for all selected courses, inspect prerequisite locks, priority window/GPA tier, live seat capacity and generated weekly timetable, review the bundle, and submit it atomically to confirm a locked registration.
SUPPORTED ROLES: registrar_officer, freshman, regular_student, student, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: courses.enroll, registration.manage
ENTRY POINTS: Route declaration `/registration` at `lib/core/router/routes/enrollment_routes.dart:10`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`, `lib/features/home/presentation/screens/control_dashboard_screen.dart`, `lib/features/enrollment/presentation/screens/advisor_approval_screen.dart`, `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart`, `lib/features/enrollment/presentation/screens/registration_screen.dart`, `lib/features/academic/presentation/screens/schedule_builder_screen.dart`. Route gate: courses.enroll OR registration.manage. state.extra: none.
EXIT / NEXT DESTINATIONS: Route `/registration` enrollment_routes.dart:10; authenticated route admitted with courses.enroll OR registration.manage. Visible sources in student academic dashboard and control dashboard; no extra. Advisor/dean assignment screens push requests to this route where source callsites show. Back via context.backToHorus.

### USER GOAL

Lets an eligible student select a semester course set, one registration group and section for all selected courses, inspect prerequisite locks, priority window/GPA tier, live seat capacity and generated weekly timetable, review the bundle, and submit it atomically to confirm a locked registration.

### VISIBLE STRUCTURE

GlassScaffold or Scaffold → CustomScrollView → GlassSliverAppBar(back/title) → SliverPadding containing: loading spinner; initial error message card with Retry; registered locked confirmation card; review state; or selection state. Selection: `_statusCard` with registration window/countdown, GPA, priority tier, opens/closes; inline error; course section with `_courseCard` CheckboxListTiles (code/name/credits/prerequisite locks); group and section dropdowns with registered/capacity counts and remaining seats; selected credit total/max/min; live timetable preview with empty/no timetable/timetable cards; conflict error; Review registration button and locked-priority note. Review: title/status card, semester/group/section/allowed and selected credits/capacity, selected course lines, weekly timetable cards, inline error, Back to edit and Confirm and lock buttons, disabled reason/window label.

### COMPONENT TREE

RegistrationScreen/State → `_load` → currentSemesterProvider + RegistrationRepository → `_buildSelection` OR `_buildReview` OR `_messageCard` → `_statusCard`/`_compactLine` → `_courseCard`/CheckboxListTile, group/section Dropdowns, `_line` → `_timetableCard`; capacity `_listenToCapacity` stream updates `_liveCapacity`; `_confirm` RPC.

### DATA DISPLAYED

Active semester code; registration status label/countdown HH:MM:SS; cumulative GPA to 2 decimals or Pending publication; priority tier; opens/closes local TimeOfDay format; course code/localized name/credit hours/locked prerequisite course code/name; selected/maximum credits and 9 minimum; main group/section names; registered count/capacity/remaining seats; timetable course localized name/activity/day/start/end HH:mm/professor/TA/building/room; validation, unavailable, conflict, lock and success messages.

### DATA SOURCES

_load → currentSemesterProvider → AcademicRepository.getCurrentSemester SELECT active semester; RegistrationRepository.hasStudentRegistration SELECT student_registrations by auth student/semester id then legacy semester code; fetchScheduledCourses SELECT course_sections course_ids, SELECT active courses/prerequisites, getTranscript SELECT published grades/courses to compute prerequisite locks; fetchRegistrationGroups SELECT registration_groups and registration_section_availability; fetchMyRegistrationStatus RPC get_my_registration_status. Selection changes call get_my_registration_status again and fetchSelectedTimetable SELECT schedules joined courses/profiles by semester/group/selected ids, local section filter.

WRITE PATHS: Review button only changes local _reviewing. Confirm button → RegistrationRepository.confirmStudentRegistration → RPC confirm_student_registration with semester/group/section/courseIds → atomic INSERT student_registrations, student_course_registrations and approved enrollments; server checks courses.enroll, profile active/college, active semester, unique lock, group/section, published student priority snapshot/window, course ownership/active state, 9-credit minimum and GPA-based 12/18 maximum, prerequisites, section capacity, published timetable conflicts; conflict exception remapped to typed safe app error. On success locked state and snackbar.

### REALTIME

FEATURE_DATA_REALTIME: RegistrationScreen → RegistrationRepository.watchSectionAvailability(sectionId) → Supabase `.stream(primaryKey:[section_id])` on registration_capacity_events, filtered section_id. Initial/current rows and row changes update `_liveCapacity` via setState → registeredCount/capacity/availableSeats, dropdown and submit eligibility. `_listenToCapacity` cancels old subscription on group/section change and dispose; stream error only debug-logs, no reconnect/poll fallback; normal selection changes explicitly refetch status/timetable, but capacity fallback remains last fetched registration_section_availability. Server confirm RPC is authoritative.

### FORMS

Course checkboxes selectable unless registered/prerequisite locked; group and section selectors disabled after registration; one group/section chosen for every selected course; no text fields. Submit requires open priority window, 9–max credits (GPA<2 max 12 else 18), nonempty course set, group/section, live/fetched seat availability, nonempty timetable, no conflict. Client filters but server revalidates every rule transactionally.

### SCREEN STATES

Initial loading; initial failure with retry; loaded eligible; missing semester/identity failure; registration status unconfigured/closed/not-yet-priority/open; prerequisite locks; selected courses/credits valid or invalid; no groups/sections; no selected courses/timetable; empty published timetable; timetable conflict; no remaining capacity; review screen; confirming disabled spinner; confirm success registered/locked; typed failures (closed, priority not open, missing prerequisite, credit range, full section/group, mismatch, timetable conflict, unavailable, already registered, forbidden/network/unknown); Realtime stale/error advisory.

### SECURITY

Route any-of courses.enroll/registration.manage; confirm RPC explicitly requires courses.enroll (so route capability alone does not authorize mutation). RPC is SECURITY DEFINER with authenticated execute; checks auth.uid, permission, active non-banned profile/college, active semester, snapshot/window, group/section/college, prereqs/capacity/timetable. Direct student registration DML revoked; all mutation through RPC. Capacity-event SELECT RLS scopes active student college. BACKEND_AUTH_VERIFIED.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT: CustomScrollView, fixed paddings and stacked sections; no MediaQuery breakpoint/LayoutBuilder/adaptive scaffold or tablet/desktop alternative.

### RTL / LTR

Appbar title uses t.registration.title; most workflow labels/errors/helper strings are hardcoded English, while course names choose Arabic/English. Weekday and type labels backend strings; TimeOfDay uses locale formatting. Physical arrowLeft and left/right padding; no Directionality.

### LIGHT / DARK

StyleController glass/classic scaffold; GlassSliverAppBar/GlassContainer; theme text colors in classic; hardcoded white/amber/red/green colors; GoogleFonts; one-second Timer updates countdown and is disposed; Realtime subscription separately disposed; no imagery.

### TEST COVERAGE

`test/features/enrollment/data/repositories/registration_repository_test.dart` covers confirm RPC path/error mapping; `test/features/enrollment/data/repositories/registration_capacity_test.dart` covers capacity model; schedule builder tests are separate. No RegistrationScreen widget/route or runtime end-to-end test located.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES.


## SCREEN: FEED-027

Current name: Create Post
Arabic title: منشور جديد
English title: Create Post
Title key / evidence: AppBar title and post labels are hardcoded locale ternaries in `create_post_screen.dart`; `t.academic.error`, `t.extracted.posted_successfully`, and `t.extracted.your_post_is_now_live_on_the_feed` are generated localization keys.
Class: `CreatePostScreen`
File: `lib/features/feed/presentation/screens/create_post_screen.dart`
Route: `/create-post`

DOMAIN: feed
PURPOSE: Composes a post with text, optional link and media, audience/announcement controls, and submits it to the feed.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: RESOLVED
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: posts.create
ENTRY POINTS: Home create-post type sheet, Feed quick composer/photo/video/FAB, or direct `/create-post` (default type text; optional map `type: PostType`).
EXIT / NEXT DESTINATIONS:  close and successful submit call `context.backToHorus()` to prior route; successful submit writes before return.

### USER GOAL
Compose and submit a text, link, image/video, or announcement post. The screen can attach optional college/department targeting and can publish as the signed-in user or, when `posts.createAnnouncements` is present, as the dean’s college.

### VISIBLE STRUCTURE
Scaffold (dark `#0F172A` / light white) → centered AppBar with close/back and Post action/loading spinner → Expanded SingleChildScrollView → optional announcement banner → author row (profile avatar/full name, Public chip, permission-gated As College toggle) → optional Mention row with college dropdown and conditional department dropdown → autofocus multiline content field → detected URL LinkPreviewWidget OR manual link field for link type → optional horizontal media preview tiles with remove controls → bottom `_Toolbar` (Photo, Video, Link, Announcement) → reserved bottom spacing.

### COMPONENT TREE
CreatePostScreen → Scaffold/AppBar(_buildAppBar) → Expanded/SingleChildScrollView/Column → `_AnnouncementBanner` [part create_post_author_widgets.dart]; `_AuthorHeader` → `_BadgeChip`; `_MentionsRow` → `_dropdown` x college/department; `_ContentField`; conditional `LinkPreviewWidget` / `_LinkField`; `_MediaPreview` → horizontal ListView/Stack/Image.file or video placeholder/remove GestureDetector; `_Toolbar` → `_ToolBtn` x4; `PremiumSuccessOverlay` on completion.

### DATA DISPLAYED
Signed-in profile `profile.fullName`, `profile.avatarUrl`; Public/As College labels and active state; college names in Arabic/English; department names in Arabic/English; draft text; detected/manual link; link preview (widget-provided page metadata); selected local image files and video preview icons; post/loading state. Post success overlay title/body. No server-generated counter.

### DATA SOURCES
READ: `CreatePostScreen.initState` → `_loadInitialData` → `institutionalRepositoryProvider` → `InstitutionalRepository.getColleges()` → Supabase SELECT `colleges` (active records; localized names). College selection → `_loadDepartments(id)` → `InstitutionalRepository.getDepartments(collegeId)` → SELECT `departments` filtered by college/active. Dean publish-as-college → `getCollegeForDean(userId)` → SELECT dean/college mapping through institutional repository. Identity/profile/permission → `authControllerProvider` / AuthController state loaded from auth/profile/role-permission flow. WRITE: selected device files → `PostRepository.uploadMedia` → Storage upload bucket `post_media`, object path `<auth.uid>/<timestamp>.<ext>`; then `PostRepository.createPost` → INSERT `posts` (`author_id`, college_id, department_id, content, media_urls, link_url, type), returning joined profile/college/department and signing media paths; `feedProvider.notifier.addPost` prepends returned post to current in-memory feed. ERROR: generic academic error snackbar for picker and submit failures; finally clears loading; success overlay then back. LOCAL: text, type, URL detection, dropdown selections, selected File list, and post-as-college toggle are widget state. AUTH: posts insert RLS enforces author uid, `posts.create`, permitted college/department scope; unscoped post requires `colleges.manage`. Storage insert enforces uid folder and `posts.create`. `createAnnouncements` UI permission check gates toggle; source does not show separate announcement-specific RLS predicate.

### REALTIME
Feature-data Realtime: NONE. Global auth authorization-change channel may refresh role/profile state while signed in; not post content. Feed state only prepends locally after successful create and otherwise fetches on provider load/refresh.

### USER ACTIONS
All source callback sites are individually classified in `docs/evidence/ui_a0/actions.json`; the matrix is generated from that evidence. Batch action paths name the actual handler, local/provider/repository effect, backend operation, success and failure state. No runtime E2E action is claimed.

### NO-OP / FAKE ACTION CHECK
The controls and any empty callbacks are listed by visible label and exact file/line in the action evidence. This screen has no unlisted mock runtime values; source static content and backend-backed data are distinguished in the data matrix.

### FORMS
Content: multiline autofocus TextField; required by `_submitPost` trim non-empty guard; no max length or validation message. Link: optional plain TextField shown for link type if URL not detected; no URL validation in source. College and department: optional dropdowns; selecting college loads active departments and clears selected department. Media: optional gallery image multi-select limit 10 per picker call; video picker max 5 minutes; no total attachment cap shown. “As College” boolean available only with `createAnnouncements`. Backend target: posts / post_media. Error is generic `t.academic.error`; no field-level errors. No read-only fields.

### SCREEN STATES
Initial type from route extra `type` else text; empty draft makes Post action visually faded and callback null; submitting shows small progress indicator, prevents tap, and shows generic error on exception; loaded college list controls whether Mention row appears; departments row only when nonempty; announcement banner only for announcement type; detected link preview replaces manual link input; selected-media previews/removal; success overlay and back. No offline-specific state, retry control, field-level validation state, upload progress, or partial-upload cleanup in screen.

### BUSINESS RULES
UI rules are stated in the screen detail and action records (role/permission visibility, empty guards, pagination bounds, type selection). Server-authoritative rules are only those represented by inspected RLS policies; there is no RPC for this batch’s data flows.

### SECURITY
Route gate `posts.create`; As College additionally checks `RolePermission.createAnnouncements`. `getCollegeForDean(userId)` derives college, but insert policy does not itself verify dean role specifically. Posts RLS validates author, create capability, college/department against profile; storage RLS validates owner folder and posts.create. Backend auth `BACKEND_AUTH_VERIFIED` for create/post-media insert predicates inspected in 20260928170000_rls_database_authorization.sql and 20260928180000_storage_access.sql; dean identity lookup read scope is PARTIAL.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Color(0xFF0F172A), Color(0xFF10B981), Color(0xFF1E293B), Color(0xFF3B82F6), Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFE2E8F0), Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFFF97316), Colors.black, Colors.grey, Colors.white; Theme.of reads 1; animations AnimatedOpacity, AnimationController; images Image, NetworkImage.

### RESPONSIVE BEHAVIOR
MOBILE_ONLY_SOURCE. Source uses full-width Scaffold, Column, SingleChildScrollView, horizontal media ListView; no breakpoint/adaptive helper/width cap. Input-viewInsets are not used on this screen; fixed bottom toolbar remains after scroll.

### RTL / LTR
Arabic/English title/controls use source locale ternaries; `t.academic.error` and extracted success keys localized. Arabic title `منشور جديد`; English `Create Post`. Hardcoded Arabic and English form labels are present in the three part files. No explicit Directionality; most paddings are non-directional (left/right/fromLTRB); mixed URL/text relies on inherited direction. Arabic locale branch reads generated `t.$meta.locale`.

### LIGHT / DARK
Theme brightness selects dark/light background/text in several widgets, but source hardcodes `_kBg`, `_kSurface`, indigo/purple gradient, red error, amber/orange announcement, white/black/grey. GoogleFonts Outfit/Inter used. No design token layer for the screen colors; `Theme.of` read for brightness only. No logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES
See exact component tree, provider/repository data trace and route producers above. Shared dependencies: AuthController/global identity and authorization refresh; global auth realtime is not feature content.

### CURRENT PROBLEMS
FUNCTIONAL: search/filter/share/non-author post options are empty callbacks on Feed; CreatePost/Comment/Edit error handling is incomplete as specified above. UX/VISUAL: hardcoded colors/typography and inline strings; RESPONSIVE: see source classification; ACCESSIBILITY: source uses many GestureDetector controls without explicit Semantics; SECURITY/DATA: see verified row predicates; NAVIGATION: see route producers; CODE_STRUCTURE: screens contain substantial private inline UI with `part` files.

### TEST COVERAGE
No screen-specific create-post widget, route, or integration test found. `test/features/feed/data/post_media_path_test.dart` unit-tests only deterministic bucket object-path construction, not picker/upload/post submission.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE; future domain FEED.

## SCREEN: FEED-028

Current name: Feed
Arabic title: المنشورات
English title: Feed
Title key / evidence: `_FeedHeader` uses a hardcoded locale ternary (`Feed` / `المنشورات`) in `feed_screen.dart`.
Class: `FeedScreen`
File: `lib/features/feed/presentation/screens/feed_screen.dart`
Route: `/feed`

DOMAIN: feed
PURPOSE: Displays the post feed with author/content/media, like and comment controls, post options, create-post entry, and comment sheet.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: RESOLVED
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: forums.access, profiles.read
ENTRY POINTS: Home Feed tab when route capability passes, direct `/feed`. Exits: `/create-post` from quick prompt/image/video/FAB; comment sheet; author edit sheet/delete dialog. No post detail route.
EXIT / NEXT DESTINATIONS: Entry: Home Feed tab when route capability passes, direct `/feed`. Exits: `/create-post` from quick prompt/image/video/FAB; comment sheet; author edit sheet/delete dialog. No post detail route.

### USER GOAL
Load the newest post records and present post author/org, role, timestamp, body, link/media, engagement counts, and author-only edit/delete; allow likes, comments, quick creation, refresh, and local text expansion.

### VISIBLE STRUCTURE
Scaffold → `RefreshIndicator` → `CustomScrollView` → pinned/floating/snap `_FeedHeader` SliverAppBar (Feed/المنشورات, Latest updates/آخر التحديثات, search and filter buttons) → permission-gated `_QuickPostBar` (current avatar, composer prompt, image/video shortcuts) → spacing → posts `SliverList` of animated `_PostCard`s OR empty state / five animated skeletons / error state → trailing spacing; permission-gated `_PostFab`.

### COMPONENT TREE
FeedScreen → Scaffold/RefreshIndicator/CustomScrollView → `_FeedHeader`; conditional `_QuickPostBar` → `_AvatarWidget`, `_QuickActionBtn` x2; `_PostFab`; async body → `_EmptyFeedState` OR `_PostSkeleton` → `_Bone` x fields OR `_ErrorState` OR `_PostCard` (part feed_post_card.dart) → `_RoleChip`, `_AvatarWidget`, `_OptionsMenu` (part feed_post_options.dart), `_ActionButton`, `LinkPreviewWidget`, `MediaGrid`; actions open `_CommentSheet` → `_CommentItem` (feed_comments.dart/feed_comment_widgets.dart).

### DATA DISPLAYED
For each PostModel: author full name or college name; avatar URL; author role badge or department name; createdAt as timeago; official-announcement marker; content (collapsed at >280 chars with see more/show less); detected/stored link preview; media image/video grid; likesCount; commentsCount; current user isLiked state. Feed heading and latest-updates label. Empty/error/loading visual state. Comment sheet displays post commentsCount, each comment authorName/avatar/content/createdAt as timeago. Edit/delete dialog/bottom sheet shows existing/draft post content. No synthetic counters in source; engagement values arrive from model/query.

### DATA SOURCES
READ: `FeedScreen` → `feedProvider` AsyncNotifier → `FeedNotifier.build/refresh` → `PostRepository.getFeed` → SELECT `posts` joined `profiles(full_name,avatar_url)`, `colleges(name_en,name_ar)`, `departments(name_en,name_ar)`, `post_likes(user_id)`, newest `created_at,id`, range 0..19; repository filters current user like in memory and signs stored paths from `post_media` (Storage createSignedUrl). Decode via PostModel. Comments sheet → `commentsProvider(postId)` → `PostRepository.getComments` → SELECT `post_comments` joined profiles, filter post_id, chronological, first 50; decode CommentModel. WRITE: like/unlike → `FeedNotifier.toggleLike` optimistic local count/isLiked then INSERT/DELETE `post_likes`; on failure restores previous list. Comment → `PostRepository.addComment` INSERT `post_comments` then refresh comments/feed providers; callback lacks catch, so async failure may surface uncaught. Author edit → `PostRepository.updatePost` UPDATE `posts.content,updated_at`, return joined data and invalidate feed; no catch in sheet. Author delete → `FeedNotifier.deletePost` optimistic remove then DELETE `posts`, restore old list on error. RLS: posts SELECT limits active and college/department to profile scope; posts update/delete author-only; likes require self uid and visible active post; comments require active visible post, author on insert, own/post-author on delete. No RPC. Direct Supabase reads/writes are through PostRepository, not screen-owned direct Supabase.

### REALTIME
Feature-data Realtime: NONE for posts/comments/likes. All feature updates use one-shot queries/provider invalidation. Global auth channel is app-wide role/profile/permission refresh only.

### USER ACTIONS
All source callback sites are individually classified in `docs/evidence/ui_a0/actions.json`; the matrix is generated from that evidence. Batch action paths name the actual handler, local/provider/repository effect, backend operation, success and failure state. No runtime E2E action is claimed.

### NO-OP / FAKE ACTION CHECK
The controls and any empty callbacks are listed by visible label and exact file/line in the action evidence. This screen has no unlisted mock runtime values; source static content and backend-backed data are distinguished in the data matrix.

### FORMS
Comment sheet: one unbounded TextField; trim-empty guard; send on keyboard submit or icon; successful insert clears text, invalidates comments and feed, shows no explicit success; `_isSending` disables icon and shows spinner. Error has no catch/snackbar in `_sendComment`. Edit bottom sheet initializes text with `post.content`; trim non-empty and changed check before update; no length validation, no submit spinner, closes regardless of no-change; exceptions are uncaught. Delete requires confirmation dialog; cancel/dismiss local, confirm calls notifier delete. Search/filter buttons have no form/sheet/backend implementation.

### SCREEN STATES
Feed Future/AsyncNotifier: five skeleton cards while loading; populated list; empty no-post message; error visual with safe-mapped error text; refresh invalidates and reloads. Per-post content expanded/collapsed at >280 chars; like in-flight spinner, optimistic state and rollback; comments loading/empty/list/error; comment send spinner; author edit and delete confirm. No offline cache, pagination/load-more, search/filter implementation, or retry control in feed error state.

### BUSINESS RULES
UI rules are stated in the screen detail and action records (role/permission visibility, empty guards, pagination bounds, type selection). Server-authoritative rules are only those represented by inspected RLS policies; there is no RPC for this batch’s data flows.

### SECURITY
Route gate requires `forums.access` and `profiles.read`; create-post controls additionally shown to `posts.create`. Actual post read scope enforced by posts_read_active; mutation predicates in RLS constrain author/uid/visible post. Exact SQL policies are in 20260928170000_rls_database_authorization.sql lines 550-598; post_media policies in 20260928180000_storage_access.sql lines 125-150. Backend auth `BACKEND_AUTH_VERIFIED` for listed post/like/comment row policies; signed URL read’s access depends on storage policy and retained object path.

### CURRENT UI DESIGN

App bar SliverAppBar(; literal colors Color(0xFF0F172A), Color(0xFF10B981), Color(0xFF1E293B), Color(0xFF334155), Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFE2E8F0), Color(0xFFEF4444), Color(0xFFF1F5F9), Color(0xFFF59E0B), Color(0xFFF8FAFC), Color(0xFFF97316), Colors.black, Colors.grey, Colors.transparent, Colors.white; Theme.of reads 5; animations AnimatedBuilder, AnimatedContainer, AnimationController; images NetworkImage.

### RESPONSIVE BEHAVIOR
RESPONSIVE_SOURCE_PRESENT only through scroll/slivers and bounded child media grid; no page breakpoint or tablet/desktop composition. Source responsive widget test at widths 390, 768, 1440 checks layout exceptions with empty provider; does not certify runtime readiness.

### RTL / LTR
Arabic/English headings, role badges, action labels, announcement, content expansion, counts, empty strings, comment labels are mostly literal ternaries in screen/part source. Error label `t.academic.error`; safe error mapping. Arabic screen title `المنشورات`; English `Feed`. No explicit Directionality; several EdgeInsets.fromLTRB/left-right and comment bubble topRight/bottomRight are physical-direction assumptions. Locale data strings for extracted create-post available but these visible screen labels are not consistently keyed.

### LIGHT / DARK
Theme brightness selects background/surfaces/text but numerous literal colors and GoogleFonts remain: indigo/purple, gold, danger red, slate surfaces, white/black/grey. `Theme.of` used for brightness and some components. No app bar provided by parent Home when Feed is embedded, instead pinned SliverAppBar. Animated post entrance, FAB, skeleton shimmer, like animation. No logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES
See exact component tree, provider/repository data trace and route producers above. Shared dependencies: AuthController/global identity and authorization refresh; global auth realtime is not feature content.

### CURRENT PROBLEMS
FUNCTIONAL: search/filter/share/non-author post options are empty callbacks on Feed; CreatePost/Comment/Edit error handling is incomplete as specified above. UX/VISUAL: hardcoded colors/typography and inline strings; RESPONSIVE: see source classification; ACCESSIBILITY: source uses many GestureDetector controls without explicit Semantics; SECURITY/DATA: see verified row predicates; NAVIGATION: see route producers; CODE_STRUCTURE: screens contain substantial private inline UI with `part` files.

### TEST COVERAGE
`test/features/feed/feed_responsive_layout_test.dart` widget layout checks empty-feed render at 390/768/1440; `test/features/feed/presentation/media_grid_test.dart` widget tests media grid states; no widget/action test of actual post query, like, comments, edit/delete, or route; `test/features/feed/data/post_media_path_test.dart` repository helper unit test only.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE; future domain FEED.

## SCREEN: HOME-029

Current name: University management
Arabic title: إدارة الجامعة
English title: University management
Title key / evidence: `t.control.title` resolves to English “University management” and Arabic “إدارة الجامعة” in `strings_en.g.dart` / `strings_ar.g.dart`.
Class: `ControlDashboardScreen`
File: `lib/features/home/presentation/screens/control_dashboard_screen.dart`
Route: `/control`

DOMAIN: home
PURPOSE: Provides the university control dashboard’s permission-gated entry points for academic management, enrollment/advising, schedules, and finance.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: RESOLVED
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, registrar_officer, academic_advisor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: students.advise, registration.review, students.assign_advisor, courses.manage, registration.manage, schedules.manage
ENTRY POINTS: Home app-bar shield action when `/control` capability passes, direct `/control`. Exits: `/settings`; permission-filtered `/dean-assignment`, `/advisor-approval`, `/registration`, `/courses`, `/schedule-builder`, `/professor-dashboard`, `/attendance`, `/invoices`, `/home`.
EXIT / NEXT DESTINATIONS: Entry: Home app-bar shield action when `/control` capability passes, direct `/control`. Exits: `/settings`; permission-filtered `/dean-assignment`, `/advisor-approval`, `/registration`, `/courses`, `/schedule-builder`, `/professor-dashboard`, `/attendance`, `/invoices`, `/home`.

### USER GOAL
Show the signed-in control user identity/roles and a permission-filtered set of institutional operations: dean assignment, advisor approval, registration, course management, schedule builder, professor dashboard, attendance, invoices, and Home; plus settings.

### VISIBLE STRUCTURE
Scaffold → AppBar (localized control title, settings action) → top-centered Align/ConstrainedBox(maxWidth 1200) → ListView with academic AppCard identity block (full name, joined role display names, explanatory subtitle) → responsive Wrap of route-filtered AppCards; each card contains route icon, localized action label, chevron.

### COMPONENT TREE
ControlDashboardScreen → Scaffold/AppBar/IconButton → Align/ConstrainedBox/ListView → AppCard(academic profile) → LayoutBuilder → Wrap → for each permitted action SizedBox/AppCard(onTap) → Row/Icon/Expanded Text/Chevron.

### DATA DISPLAYED
auth.profile.fullName; each auth.profile.roles displayName joined by ` · `; `control.subtitle`; localized action labels: Students, Course Registration, Course Management, Weekly Schedule, Academic Results, Attendance Statistics, Financial Invoices, Horus University. Action availability is computed with `canAccessRouteForState` on each destination route. No KPI/count/table data.

### DATA SOURCES
LOCAL/STATE: `authControllerProvider` AuthState.profile (fullName, roles) and permissions, already loaded by AuthController auth identity path; no screen-specific provider/repository/Supabase query. ACTION list is static route/label/icon tuples filtered using current route capability state. Writes/data reads happen only after the destination push and are not initiated here.

### REALTIME
Only global AuthController authorization channel can update profile/roles/permissions; no screen feature-data subscription.

### USER ACTIONS
All source callback sites are individually classified in `docs/evidence/ui_a0/actions.json`; the matrix is generated from that evidence. Batch action paths name the actual handler, local/provider/repository effect, backend operation, success and failure state. No runtime E2E action is claimed.

### NO-OP / FAKE ACTION CHECK
The controls and any empty callbacks are listed by visible label and exact file/line in the action evidence. This screen has no unlisted mock runtime values; source static content and backend-backed data are distinguished in the data matrix.

### FORMS
NONE — NOT APPLICABLE. No inputs.

### SCREEN STATES
No available route-filtered action cards yields an empty Wrap while identity summary remains. Empty action set is not separately labelled. Auth profile nullable fields render as empty strings. No loading/error state managed locally; parent auth guard handles identity routing.

### BUSINESS RULES
UI rules are stated in the screen detail and action records (role/permission visibility, empty guards, pagination bounds, type selection). Server-authoritative rules are only those represented by inspected RLS policies; there is no RPC for this batch’s data flows.

### SECURITY
Route admission uses any-of capability set from route_guard. Every dashboard card independently filters destination with `canAccessRouteForState`; the card action is navigation only, and destination plus backend/RLS must still authorize. Backend scope is not exercised here. No mutation. Route/action matrix and local grants describe admission only.

### CURRENT UI DESIGN

App bar AppBar(; literal colors none found; Theme.of reads 2; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR
RESPONSIVE_SOURCE_PRESENT. LayoutBuilder columns: 1 below 580, 2 at >=580, 3 at >=900; Wrap cards sized to columns; content maxWidth 1200; source-level adaptation only.

### RTL / LTR
Title/subtitle/action labels via `t.control.*`, `t.academic.*`, `t.registration.*`, `t.schedule.*`, `t.attendance.title`, `t.invoices.title`, `t.settings.title`, `t.students.horus_university`; source has no hardcoded Arabic/English page labels except separators/icons. Text direction inherited, chevron is non-directional `Icons.chevron_right`; no explicit Directionality.

### LIGHT / DARK
Uses Theme.of for text styles/primary color/surface colors; AppCard academic variant and AppSpacing tokens; no screen-level hardcoded Color literals. No logo or animations.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES
See exact component tree, provider/repository data trace and route producers above. Shared dependencies: AuthController/global identity and authorization refresh; global auth realtime is not feature content.

### CURRENT PROBLEMS
FUNCTIONAL: search/filter/share/non-author post options are empty callbacks on Feed; CreatePost/Comment/Edit error handling is incomplete as specified above. UX/VISUAL: hardcoded colors/typography and inline strings; RESPONSIVE: see source classification; ACCESSIBILITY: source uses many GestureDetector controls without explicit Semantics; SECURITY/DATA: see verified row predicates; NAVIGATION: see route producers; CODE_STRUCTURE: screens contain substantial private inline UI with `part` files.

### TEST COVERAGE
`test/features/home/schedule_builder_navigation_test.dart` tests /control route guard and navigation to schedule builder, plus card rendering; not all action routes or backend screens. Route capability tests in `test/core/router/route_guard_test.dart`.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: COURSES + UNIVERSITY + PROFILE_MORE. Dashboard function-level actions and required data/permissions are preserved in `UI_A0_DASHBOARD_LEGACY_INVENTORY.md`; no dashboard function is removed or migrated in UI-A0C.


## SCREEN: HOME-030

Current name: Home
Arabic title: الرئيسية
English title: Home
Title key / evidence: selected tab uses `t.home.home` (“Home” / “الرئيسية”), `t.home.colleges`, or `t.extracted.dashboard`; no separate HomeScreen AppBar title.
Class: `HomeScreen`
File: `lib/features/home/presentation/screens/home_screen.dart`
Route: `/home`

DOMAIN: home
PURPOSE: Provides the authenticated role-dependent home shell and its primary tabs/shortcut sheet.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: RESOLVED
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: auth route guard’s signed-in default `/home`, or direct `/home`. Embedded tabs: Feed, Colleges, student Dashboard. App-bar exits: `/conversations`, `/control`, `/create-post` with typed map extra, `/settings`.
EXIT / NEXT DESTINATIONS: Entry: auth route guard’s signed-in default `/home`, or direct `/home`. Embedded tabs: Feed, Colleges, student Dashboard. App-bar exits: `/conversations`, `/control`, `/create-post` with typed map extra, `/settings`.

### USER GOAL
Authenticated application shell that composes role-capability filtered Feed, Colleges, and (for student roles) Student Dashboard tabs, while exposing permission-gated routes to Chats, Control, Create Post, and Settings.

### VISIBLE STRUCTURE
If no eligible tabs: Scaffold with centered localized no-data label. Otherwise AnnotatedRegion(system bar style) → Scaffold (glass mode may extend/transparent body) → AppBar with active tab icon/title and conditional Chats, Control, plus Create, Settings actions → IndexedStack retaining tab child state → custom floating pill bottom navigation in blurred rounded container; tab count/order is capability and student-role dependent.

### COMPONENT TREE
HomeScreen → AnnotatedRegion<SystemUiOverlayStyle> → Scaffold → `_buildAppBar` (active tab icon/label; conditional IconButtons; create-post menu) → IndexedStack(_TabItem.screen) → `_buildModernBottomNav` (Container/ClipRRect/BackdropFilter/SafeArea/Padding/Row/ GestureDetector/AnimatedContainer/AnimatedScale/AnimatedOpacity); `_showCreatePostMenu` bottom sheet → `_buildPostOption` x3 (Text, Image, Announcement); `_TabItem` holds icon,label,screen.

### DATA DISPLAYED
Active tab label/icon (Home/Feed, Colleges, Dashboard according to locale); control title tooltip; chats tooltip; settings action. Bottom tab labels appear only for selected item. Empty-tab `academic.no_data`. Feed and selected child render their own values. Static enum PostType extras: text/image/announcement. Does not itself query data.

### DATA SOURCES
No feature repository or Supabase request in HomeScreen. Watches `styleControllerProvider` for AppStyle glass and `authControllerProvider` for current role, permissions, profile-dependent role state; tab membership computed from `canAccessRoute` and `role.isStudent`; action visibility computed by `canAccessRouteForState`. User tab selection is widget `_currentIndex`; animations held in local AnimationController. Each IndexedStack child owns its separate data path (FeedScreen→FeedNotifier→PostRepository; CollegesScreen source traced separately; DashboardScreen separately catalogued).

### REALTIME
No Home feature-data Realtime. Global AuthController channel may refresh role/permission/profile values and cause shell tab/action recomputation.

### USER ACTIONS
All source callback sites are individually classified in `docs/evidence/ui_a0/actions.json`; the matrix is generated from that evidence. Batch action paths name the actual handler, local/provider/repository effect, backend operation, success and failure state. No runtime E2E action is claimed.

### NO-OP / FAKE ACTION CHECK
The controls and any empty callbacks are listed by visible label and exact file/line in the action evidence. This screen has no unlisted mock runtime values; source static content and backend-backed data are distinguished in the data matrix.

### FORMS
NONE — NOT APPLICABLE. Create-post bottom sheet is a choice menu, not a form.

### SCREEN STATES
No eligible tabs shows no-data shell; selected index local; on membership shrink index clamps to last surviving tab; initial selected tab is index 0; app style glass vs classic controls scaffold extension/background; action visibility conditional on route capability; student Dashboard tab conditional on role. No shell-owned async loading/error.

### BUSINESS RULES
UI rules are stated in the screen detail and action records (role/permission visibility, empty guards, pagination bounds, type selection). Server-authoritative rules are only those represented by inspected RLS policies; there is no RPC for this batch’s data flows.

### SECURITY
`_buildTabItems` checks current permission codes; dashboard additionally requires `role.isStudent`; app bar uses state-aware capability checks for conversations/control/create-post/settings. `/home` route permission `profiles.read`; the presence of Home does not grant destination or backend access. Children enforce their own route/read/write policies. Menu carries only PostType, not privileges.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Color(0xFF1E293B), Colors.black, Colors.blue, Colors.grey, Colors.orange, Colors.purple, Colors.transparent, Colors.white; Theme.of reads 1; animations AnimatedContainer, AnimatedOpacity, AnimatedScale, AnimationController; images Image.

### RESPONSIVE BEHAVIOR
MOBILE_ONLY_SOURCE for shell navigation: always custom horizontal bottom NavigationBar-like row with no breakpoint, rail, or desktop nav replacement. Child destinations may adapt independently.

### RTL / LTR
Home/Colleges/Dashboard titles use `t.home.home`, `t.home.colleges`, `t.extracted.dashboard`; conditional action tooltips use messaging/control titles, Arabic menu choices/title are hardcoded locale ternaries. English labels also hardcoded. No Directionality; shell uses physical `left/right` margins and menu row evenly spaced; inherited app locale direction.

### LIGHT / DARK
Reads Theme.of, StyleController `AppStyle.glass`; glass uses BackdropFilter blur, colors based on `theme.scaffoldBackgroundColor`, brightness and hardcoded slate/white/blue/purple/orange. Animated navigation entrance, selection scale/fade/size. Does not use app spacing tokens in custom nav. No logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES
See exact component tree, provider/repository data trace and route producers above. Shared dependencies: AuthController/global identity and authorization refresh; global auth realtime is not feature content.

### CURRENT PROBLEMS
FUNCTIONAL: search/filter/share/non-author post options are empty callbacks on Feed; CreatePost/Comment/Edit error handling is incomplete as specified above. UX/VISUAL: hardcoded colors/typography and inline strings; RESPONSIVE: see source classification; ACCESSIBILITY: source uses many GestureDetector controls without explicit Semantics; SECURITY/DATA: see verified row predicates; NAVIGATION: see route producers; CODE_STRUCTURE: screens contain substantial private inline UI with `part` files.

### TEST COVERAGE
No HomeScreen widget/route interaction test found. Route guard tests cover `/home`; dashboard route tests exercise related destinations but not the shell tab composition or create-post menu. No runtime E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING
STANDARDIZE; future mapping SHARED (shell) and FEED/UNIVERSITY/PROFILE_MORE for its exposed functions. Current Dashboard tab remains present.

## SCREEN: MESS-031

Current name: Chats
Arabic title: المحادثات
English title: Chats
Title key / evidence: `t.messaging.title` resolves to “Chats” / “المحادثات”.
Class: `ConversationListScreen`
File: `lib/features/messaging/presentation/screens/conversation_list_screen.dart`
Route: `/conversations`

DOMAIN: messaging
PURPOSE: Lists conversations for the signed-in user, supports refresh/load-more, and opens a selected conversation thread.
PRIMARY USER: Authenticated user with route admission: professor, lecturer, teaching_assistant, regular_student and other granted roles. Task: RESOLVED
SUPPORTED ROLES: professor, lecturer, teaching_assistant, regular_student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: forums.access
ENTRY POINTS: Home Chats app-bar action or direct `/conversations`. Compact row pushes `/conversations/<ConversationRecord.id>`; wide row selects an embedded thread without route push. Refresh/retry remain on list.
EXIT / NEXT DESTINATIONS: Entry: Home Chats app-bar action or direct `/conversations`. Compact row pushes `/conversations/<ConversationRecord.id>`; wide row selects an embedded thread without route push. Refresh/retry remain on list.

### USER GOAL
Read the signed-in user’s conversation memberships, display each direct/group conversation’s identity, last message/time and unread marker, paginate older conversations, refresh, and open a direct thread or select an embedded thread on wide layouts.

### VISIBLE STRUCTURE
LayoutBuilder → Scaffold with AppBar(title Chats, Refresh IconButton) → AsyncValue body: spinner / `_ConversationError` with Retry / data: compact layout `_ConversationListPanel` (empty placeholder or ListView of `_ConversationTile`s plus Load more), wide layout Row: fixed 352px conversation list, divider, active `ConversationThreadView` or `_ConversationPlaceholder`. At width >=760 default first row is selected for embedded thread; below threshold tile pushes conversation route.

### COMPONENT TREE
ConversationListScreen state → LayoutBuilder → Scaffold/AppBar/IconButton → `conversationsProvider.when`; compact `_ConversationListPanel` → ListView.builder → `_ConversationTile` → CircleAvatar/title-time/subtitle-unread dot; wide Row/SizedBox/VerticalDivider → same panel + `ConversationThreadView(embedded:true)`; `_ConversationPlaceholder`; `_ConversationError` → OutlinedButton.

### DATA DISPLAYED
Conversation title or localized Groups/User fallback; direct participant profile.fullName/avatarUrl; group has group icon and title (no avatar URL); last message text (empty if null); lastMessageAt local time formatted with locale DateFormat.jm; unread gold dot when lastMessageAt is after current user member.lastReadAt; selected highlight; load-more spinner/placeholder/error labels. Model includes group flag and membership; only above values render.

### DATA SOURCES
READ first page: `ConversationListScreen` → `conversationsProvider` FutureProvider.autoDispose → `ConversationRepository.getConversations(limit 30)` → SELECT `conversations` with nested `conversation_members` (joined/last_read_at/is_admin/is_muted) and `profiles(id,full_name,avatar_url)`, order last_message_at then created_at descending, range 0–29; decode ConversationRecord and client-filter to member containing current auth uid. Pagination `_loadMore` calls same repository with offset firstPage.length + additional.length; if fewer than 30 marks end. `authControllerProvider` supplies current uid for current member/unread projection. WRITE: refresh/retry invalidates provider after clears local selection/additional list/hasMore. Tile selection: compact pushes `/conversations/<id>` with ConversationRecord.id; wide stores `_selected` local and embeds thread. No feature realtime.

### REALTIME
Feature-data Realtime NONE. First-page/pagination are request/response reads; refresh/retry invalidates FutureProvider. Global authorization channel only.

### USER ACTIONS
All source callback sites are individually classified in `docs/evidence/ui_a0/actions.json`; the matrix is generated from that evidence. Batch action paths name the actual handler, local/provider/repository effect, backend operation, success and failure state. No runtime E2E action is claimed.

### NO-OP / FAKE ACTION CHECK
The controls and any empty callbacks are listed by visible label and exact file/line in the action evidence. This screen has no unlisted mock runtime values; source static content and backend-backed data are distinguished in the data matrix.

### FORMS
NONE — NOT APPLICABLE. No text input.

### SCREEN STATES
Async provider loading; error widget with retry; loaded empty placeholder; loaded list; wide list with no selection placeholder only if empty (when nonempty automatically first active); selected tile state; additional-page spinner; load-more only when first page/page length equals 30; failed load-more shows generic error snackbar; refresh clears transient pagination and invalidates first page. No explicit offline cache; no realtime push.

### BUSINESS RULES
UI rules are stated in the screen detail and action records (role/permission visibility, empty guards, pagination bounds, type selection). Server-authoritative rules are only those represented by inspected RLS policies; there is no RPC for this batch’s data flows.

### SECURITY
Route gate forums.access. SELECT `conversations_member_select` requires an existing `conversation_members` row with uid; members rows are visible to self/member; repository filters current uid again. Backend RLS `BACKEND_AUTH_VERIFIED` for conversation and membership reads, in 20260928170000_rls_database_authorization.sql lines 730–742. `getConversation`/message read for child separately scoped; user’s reaching list does not imply nonmember data visibility.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Colors.gold, Colors.navy, Colors.white; Theme.of reads 2; animations none detected; images NetworkImage.

### RESPONSIVE BEHAVIOR
RESPONSIVE_SOURCE_PRESENT: LayoutBuilder threshold 760; compact list-only with tap route; wide split view with fixed 352px left list and embedded thread. At >=760 list width is fixed; test widths listed. Layout test contains development fixture “Fixture message”, not product runtime data.

### RTL / LTR
Visible title, refresh/load more/empty/retry/error/fallback use generated keys `messaging.*`, `shared.*`, `academic.groups`, `extracted.user`; current name Chats / المحادثات. No hardcoded Arabic or English screen label. Date/time uses `Localizations.localeOf`; uses non-directional list alignments but standard ListTile; inherited RTL. Directional padding only in embedded thread header, not list.

### LIGHT / DARK
Theme.of color scheme/text styles for selection/title/list/placeholder; AppColors navy/gold/white and AppSpacing; no raw Color literals in screen except via palette; AppBar theme inherited; network avatar. No animations or logo.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES
See exact component tree, provider/repository data trace and route producers above. Shared dependencies: AuthController/global identity and authorization refresh; global auth realtime is not feature content.

### CURRENT PROBLEMS
FUNCTIONAL: search/filter/share/non-author post options are empty callbacks on Feed; CreatePost/Comment/Edit error handling is incomplete as specified above. UX/VISUAL: hardcoded colors/typography and inline strings; RESPONSIVE: see source classification; ACCESSIBILITY: source uses many GestureDetector controls without explicit Semantics; SECURITY/DATA: see verified row predicates; NAVIGATION: see route producers; CODE_STRUCTURE: screens contain substantial private inline UI with `part` files.

### TEST COVERAGE
`test/features/messaging/conversation_responsive_layout_test.dart` widget test at 390,768,1440 uses provider override and fixture records; proves layout render only. `test/core/router/route_guard_test.dart` covers conversations route capability/path. No repository action integration test.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE; future domain MESSAGES.

## SCREEN: MESS-032

Current name: Conversation title: record title or participant
Arabic title: عنوان المحادثة: عنوان السجل أو المشارك
English title: Conversation title: record title or participant
Title key / evidence: no fixed page title; `_ConversationTitle` renders group `conversation.title` or other member `profile.fullName`, falling back to localized Groups/User.
Class: `ConversationThreadScreen`
File: `lib/features/messaging/presentation/screens/conversation_thread_screen.dart`
Route: `/conversations/:conversationId`

DOMAIN: messaging
PURPOSE: Displays a conversation thread, loads earlier messages, composes/sends a message, and exposes message interaction.
PRIMARY USER: Authenticated user with route admission: professor, lecturer, teaching_assistant, regular_student and other granted roles. Task: RESOLVED
SUPPORTED ROLES: professor, lecturer, teaching_assistant, regular_student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: forums.access
ENTRY POINTS: compact list row produces `/conversations/<id>`; direct path requires conversationId and is route-permission gated. Wide list embeds same view.
EXIT / NEXT DESTINATIONS:  `context.backToHorus()`; refresh/retry stay in thread.

### USER GOAL
Open a selected conversation, render recent messages with sender/content/time, mark membership read, page older messages, refresh, and send non-empty text messages.

### VISIBLE STRUCTURE
Direct page: async conversation provider spinner/error/unavailable state or Scaffold with AppBar (back, direct participant/group title, Refresh) and `ConversationThreadView`. Embedded wide view: title/refresh strip above same thread content. Thread column: optional embedded header → expanded messages AsyncValue spinner/error/empty or reverse ListView of `_MessageBubble`s, optional Load earlier messages button → `_MessageComposer` in SafeArea with multiline send TextField and sending indicator.

### COMPONENT TREE
ConversationThreadScreen → `conversationProvider(id).when` → Scaffold/AppBar/`_ConversationTitle`/refresh → `ConversationThreadView`; state owns controller/focus/older list/loading flags and post-frame `_markRead`; Column → optional Material/Padding/Row title+refresh → `messagesProvider(id).when` → `_MessageLoadError` OR empty message OR RefreshIndicator/ListView.builder(reverse:true) → `_MessageBubble`; `_MessageComposer` → TextField/IconButton.filled; pagination TextButton.

### DATA DISPLAYED
Conversation title for group or other participant fullName fallback User; group flag; each message content; group non-own sender fullName; local time `DateFormat.Hm(locale)`; bubble side/foreground determined by whether senderId equals current user; empty/error/unavailable/retry strings; message draft; loading state. Projection also fetches message id/status/media_url/reply_to/is_edited/deleted_at but not all fields are rendered; screen filters deleted messages at repository.

### DATA SOURCES
Conversation route builder extracts `conversationId` path → `conversationProvider` → `ConversationRepository.getConversation(id)` SELECT conversations with member/profile projection and maybeSingle. Null renders unavailable. Post-frame `_markRead`: authenticated guard → repository `markConversationRead(id)` → UPDATE `conversation_members.last_read_at` where conversation_id and user_id=uid; invalidates conversationsProvider; snackbar generic on error. Messages: `messagesProvider(id)` → repository `getMessages(id)` SELECT `messages` with joined sender profile, conversation_id filter, deleted_at IS NULL, newest-first, limit 50; before cursor for older page; MessageRecord decode. Send: `_MessageComposer` calls `_send`; trims and rejects empty/in-flight; repository `sendMessage` INSERT messages (`conversation_id`,`sender_id`,`content`) returning joined sender projection; clears input, invalidates messages and conversations; on exception localized send_failed snackbar; finally loading false. Retry/refresh invalidates messages provider. RLS on conversations/messages/membership checks membership and sender uid; see security. No Realtime subscription.

### REALTIME
Feature-data Realtime NONE. Message list uses FutureProvider and explicit invalidation after send/refresh; no polling/reconnect. Global authorization channel separately affects auth state.

### USER ACTIONS
All source callback sites are individually classified in `docs/evidence/ui_a0/actions.json`; the matrix is generated from that evidence. Batch action paths name the actual handler, local/provider/repository effect, backend operation, success and failure state. No runtime E2E action is claimed.

### NO-OP / FAKE ACTION CHECK
The controls and any empty callbacks are listed by visible label and exact file/line in the action evidence. This screen has no unlisted mock runtime values; source static content and backend-backed data are distinguished in the data matrix.

### FORMS
Message composer one TextField, minLines1/maxLines5, sentence capitalization, keyboard send action; optional blank draft rejected after trim; no max length/source validation. Send icon disabled while `_sending`; keyboard submit still calls `_send`, which independently rejects while sending. Backend target messages INSERT. Failure snackbar `messaging.send_failed`; success clears field and reloads list. Read-only: prior messages. Retry is not a form.

### SCREEN STATES
Conversation load spinner/error/unavailable; message provider spinner/error with retry; empty thread label; loaded newest page; load older shown iff latest page length 50 and `_hasOlder`; loading older spinner; paging failure generic snackbar; send spinner and disabled icon; send failure snackbar; successful send clears draft and invalidates messages/conversations; read-state write failure snackbar; refresh invalidation. No offline/outbox state or feature realtime.

### BUSINESS RULES
UI rules are stated in the screen detail and action records (role/permission visibility, empty guards, pagination bounds, type selection). Server-authoritative rules are only those represented by inspected RLS policies; there is no RPC for this batch’s data flows.

### SECURITY
Route gate forums.access only; direct route receives ID path. Repository itself does not check membership before `getConversation`, but SELECT RLS returns only membership-scoped record; message SELECT and INSERT policies require current membership, INSERT additionally `sender_id=auth.uid()`. `conversation_members` UPDATE policy requires own user id; query also filters user_id. Backend `BACKEND_AUTH_VERIFIED` for message select/insert/read ownership predicates after reviewing `20260928170000_rls_database_authorization.sql` lines 739–765; no SECURITY DEFINER/RPC. Route opening does not guarantee target conversation exists or membership.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Colors.navy, Colors.white; Theme.of reads 3; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR
SHARED_ADAPTIVE_PARENT: class itself has no breakpoint; desktop split/phone route distinction provided by ConversationListScreen LayoutBuilder at 760. Bubble max width 560, composer SafeArea, max 5 text lines. Standalone route layout remains one column.

### RTL / LTR
Generated keys `messaging.*`, `shared.*`, `academic.groups`, `academic.send_message`, `extracted.user`; Arabic/English resolved via locale files. Current name dynamic participant/group title, not static screen title. DateFormat uses locale. Text/bubble alignment uses AlignmentDirectional and BorderRadiusDirectional; composer paddings are non-directional; no explicit TextDirection. Mixed Arabic/English content follows system bidi handling.

### LIGHT / DARK
Theme.of for surfaces/text/brightness; AppColors navy/white and AppSpacing; no raw screen literal Color() values, but bubble uses hardcoded navy palette. AppBar inherits theme. No logo/animation.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES
See exact component tree, provider/repository data trace and route producers above. Shared dependencies: AuthController/global identity and authorization refresh; global auth realtime is not feature content.

### CURRENT PROBLEMS
FUNCTIONAL: search/filter/share/non-author post options are empty callbacks on Feed; CreatePost/Comment/Edit error handling is incomplete as specified above. UX/VISUAL: hardcoded colors/typography and inline strings; RESPONSIVE: see source classification; ACCESSIBILITY: source uses many GestureDetector controls without explicit Semantics; SECURITY/DATA: see verified row predicates; NAVIGATION: see route producers; CODE_STRUCTURE: screens contain substantial private inline UI with `part` files.

### TEST COVERAGE
No ConversationThreadScreen or send/mark-read widget test located. `test/features/messaging/conversation_responsive_layout_test.dart` renders empty thread embedded via provider override through list screen only; route guard test covers parameterized admission. No repository test for message RLS/read/send.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE; future domain MESSAGES.

## SCREEN: ONBO-033

Current name: Academic Staff
Arabic title: الهيئة التدريسية
English title: Academic Staff
Title key: `colleges.details.staff`
Class: `AcademicStaffScreen`
File: `lib/features/onboarding/presentation/screens/academic_staff_screen.dart`
Route: `/academic-staff`

DOMAIN: onboarding
PURPOSE: Displays university academic staff for the selected college and lets a user open a professor profile or staff rating detail.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Displays university academic staff for the selected college and lets a user open a professor profile or staff rating detail.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: Route declaration `/academic-staff` at `lib/core/router/routes/onboarding_routes.dart:93`; UI producers: `lib/features/onboarding/presentation/screens/college_details_screen.dart`. Route gate: profiles.read. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Entry /academic-staff with CollegeModel/map extra from college details; row navigation pushes /professor-profile(extra profile) or /staff-rating-detail(extra member). Back uses backToHorus.

### ENTRY / EXIT NAVIGATION

Entry `/academic-staff`, payload required `collegeData` Map produced by `CollegeDetailsScreen` “view all”; route recovery if no Map. Exit backToHorus; `/professor-profile` for id-backed staff; `/staff-rating-detail` for no-id staff.

### USER GOAL

Displays university academic staff for the selected college and lets a user open a professor profile or staff rating detail.

### VISIBLE STRUCTURE

Scaffold/GlassScaffold → GlassSliverAppBar with back/title → AsyncValue body (spinner/error) → loaded staff ListView → _buildStaffListItem rows with staff avatar/name/title and _buildRatingMini average rating. Row tap resolves staff detail/profile and shows role-dependent dialog/route.

### COMPONENT TREE

AcademicStaffScreen → ConsumerWidget → legacyCollegeStaffProvider(college id) → Async state → ListView → _buildStaffListItem → _buildRatingMini; role-choice dialog → ProfessorProfileScreen or StaffRatingDetailScreen.

### DATA DISPLAYED

Selected college title; staff full name (localized profile name where available), avatar, academic role/title, average rating display and loaded-list count.

### DATA SOURCES

legacyCollegeStaffProvider → InstitutionalRepository staff query for selected college; rating mini invokes professorAverageRatingProvider per member → rating repository/RPC path. No writes from screen.

WRITE PATHS: NONE — NOT APPLICABLE. Staff: institutional staff data (profile_directory/professor details source as provider implementation); average ratings through rating provider. No mutation.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE for this screen write path; route admission and any underlying data-read scope are listed separately in route/data matrices.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT: scrollable ListView; fixed row/card structure, no verified width breakpoint.

### RTL / LTR

Localized title; profile Arabic/English values; directional back icon source uses arrowLeft.

### LIGHT / DARK

Glass style branch, Theme.of plus fixed accents; avatar image from profile data; row animations.

### TEST COVERAGE

Widget/action route tests: no exact screen test identified; provider/repository reads tested only if mapped separately.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: UNIVERSITY. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ONBO-034

Current name: College name: college.nameEn/nameAr
Arabic title: اسم الكلية: college.nameAr/nameEn
English title: College name: college.nameEn/nameAr
Title key: `dynamic/hardcoded, see source evidence`
Class: `CollegeDepartmentsScreen`
File: `lib/features/onboarding/presentation/screens/college_departments_screen.dart`
Route: `/college-departments`

DOMAIN: onboarding
PURPOSE: Lists departments belonging to a selected college and opens a department detail view.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Lists departments belonging to a selected college and opens a department detail view.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: Route declaration `/college-departments` at `lib/core/router/routes/onboarding_routes.dart:115`; UI producers: `lib/features/onboarding/presentation/screens/college_details_sections.dart`. Route gate: profiles.read. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Entry /college-departments with college/color extra from college detail; department row pushes department-detail with DepartmentModel extra; back returns.

### ENTRY / EXIT NAVIGATION

Entry `/college-departments` requires `CollegeModel` under extra key `college` and Color under `color`; produced by CollegeDetailsScreen department tile after legacyCollegeProvider lookup. Exit `/department-detail` with both required values; or backToHorus.

### USER GOAL

Lists departments belonging to a selected college and opens a department detail view.

### VISIBLE STRUCTURE

SafeArea → Column → padded header Row(back button, selected college localized name, student count) → Expanded FutureBuilder<List<DepartmentModel>> → spinner/error/empty copy or separated ListView → _DepartmentCard per department. Scaffold selected by style.

### COMPONENT TREE

CollegeDepartmentsScreen → _buildBackButton → FutureBuilder(getDepartments) → _DepartmentCard → route push department detail with department model.

### DATA DISPLAYED

College nameAr/nameEn; studentCount; each department nameAr/nameEn and passed color accent; empty message.

### DATA SOURCES

Requires CollegeModel and color through route extra. FutureBuilder reads InstitutionalRepository.getDepartments(collegeId) → department records scoped by college id.

WRITE PATHS: See source trace: InstitutionalRepository.getDepartments(collegeId) reads departments where college_id; no writes/realtime.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_PARTIAL — authenticated read authorization follows the provider/repository operation noted above; exact policies are in the data/security matrix.

### RESPONSIVE BEHAVIOR

Responsive scrollable ListView.separated; no breakpoint/adaptive parent inside screen.

### RTL / LTR

Arabic/English names chosen using locale; empty message explicit Arabic/English; back ChevronLeft physically oriented.

### LIGHT / DARK

Theme/style provider chooses GlassScaffold/Container; Theme.of colors and college color parameter.

### TEST COVERAGE

No exact widget test located; route caller test coverage separate.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: UNIVERSITY. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ONBO-035

Current name: College title: collegeData title callback
Arabic title: عنوان الكلية: دالة title في collegeData
English title: College title: collegeData title callback
Title key: `dynamic/hardcoded, see source evidence`
Class: `CollegeDetailsScreen`
File: `lib/features/onboarding/presentation/screens/college_details_screen.dart`
Route: `/college-details`

DOMAIN: onboarding
PURPOSE: Shows a selected college’s profile/summary, leadership and directory actions, with pathways to staff and departments.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Shows a selected college’s profile/summary, leadership and directory actions, with pathways to staff and departments.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: Route declaration `/college-details` at `lib/core/router/routes/onboarding_routes.dart:104`; UI producers: NONE — ORPHAN_CONFIRMED. Route gate: profiles.read. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Entry /college-details requires college map extra. Back; `/academic-staff` extra collegeData; department screen extra CollegeModel/color in both Glass and Classic callbacks.

### ENTRY / EXIT NAVIGATION

Route `/college-details` requires Map `collegeData` extra; current registered route has no in-app producer in repository search (legacy caller relation unresolved). Exits `/academic-staff`, `/college-departments`, backToHorus.

### USER GOAL

Shows a selected college’s profile/summary, leadership and directory actions, with pathways to staff and departments.

### VISIBLE STRUCTURE

Scaffold/GlassScaffold → CustomScrollView with GlassSliverAppBar/back and college hero/header → college info/stat sections from companion college_details_sections.dart → view-all-staff button → department navigation button; actual optional sections are composed by CollegeDetailsScreen.

### COMPONENT TREE

CollegeDetailsScreen → _buildBody/inline sections + companion college_details_sections.dart widgets/providers → buttons push academic-staff or fetch/show departments.

### DATA DISPLAYED

College localized name/code/description/dean identity and avatar, student count, department count, staff count, college visual theme; exact keys are sourced from map/model/college provider.

### DATA SOURCES

College payload (`collegeData`) is primary display input. Companion detail sections call legacyCollegeStaffProvider for staff and legacyCollegeProvider.future for authoritative college details where invoked; department button reads InstitutionalRepository.getDepartments(collegeId). No writes.

WRITE PATHS: See source trace: Payload/static college info plus InstitutionalRepository `legacyCollegeProvider` and `legacyCollegeStaffProvider`; department navigation queries InstitutionalRepository.getDepartments.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_PARTIAL — authenticated read authorization follows the provider/repository operation noted above; exact policies are in the data/security matrix.

### RESPONSIVE BEHAVIOR

Sliver scroll layout; source has no responsive breakpoints.

### RTL / LTR

Arabic/English title fields selected from college payload/provider; some button captions localized; back arrow non-directional.

### LIGHT / DARK

Theme/style provider selects GlassScaffold, theme primary/card; college theme color; network avatars where supplied.

### TEST COVERAGE

No exact CollegeDetails screen behavior test found.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: UNIVERSITY. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ONBO-036

Current name: Our Faculties
Arabic title: كلياتنا
English title: Our Faculties
Title key: `onboarding.faculties_directory.title`
Class: `CollegesScreen`
File: `lib/features/onboarding/presentation/screens/colleges_screen.dart`
Route: `/colleges-selection`

DOMAIN: onboarding
PURPOSE: Shows the static directory of university colleges and opens a college portal.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Shows the static directory of university colleges and opens a college portal.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: Route declaration `/colleges-selection` at `lib/core/router/routes/onboarding_routes.dart:34`; UI producers: `lib/features/home/presentation/screens/home_screen.dart`. Route gate: profiles.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry route `/colleges` (default isOnboarding=true); card pushes `/college-portal` with StaticCollegeData extra.

### ENTRY / EXIT NAVIGATION

`/colleges-selection` route creates `CollegesScreen(isOnboarding:false)`; also constructible with onboarding default true. Card exit `/college-portal` with `StaticCollegeData` extra; target builder requires and accepts this exact type.

### USER GOAL

Shows the static directory of university colleges and opens a college portal.

### VISIBLE STRUCTURE

CustomScrollView → SliverToBoxAdapter heading/subtitle → SliverPadding → fixed two-column SliverGrid → `_buildCollegeCard` (gradient/icon/title/metadata). Returns GlassScaffold/Scaffold when isOnboarding, otherwise raw scroll view.

### COMPONENT TREE

CollegesScreen → ConsumerStatefulWidget → allColleges static list → SliverGrid → _buildCollegeCard → _onCollegeTap → /college-portal(extra StaticCollegeData).

### DATA DISPLAYED

Localized title/subtitle; each static college Arabic/English name, themeColor, icon/art treatment and any metadata inside card; isOnboarding controls scaffold wrapper.

### DATA SOURCES

The directory uses `allColleges` from core/constants/colleges_data.dart and style preference; it does not query college records in this screen.

WRITE PATHS: NONE — NOT APPLICABLE. PRODUCT_STATIC_CONTENT: `allColleges`; no backend read/write/realtime.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE for this screen write path; route admission and any underlying data-read scope are listed separately in route/data matrices.

### RESPONSIVE BEHAVIOR

Fixed 2-column SliverGrid; no adaptive crossAxisCount.

### RTL / LTR

Title/subtitle localized; names branch Arabic/English; card layout uses physical left/right positions.

### LIGHT / DARK

styleControllerProvider and Theme.of; hardcoded gradient/accent, glass/classic branch, card animations.

### TEST COVERAGE

No exact screen test identified; route destinations tested separately.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: UNIVERSITY. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ONBO-037

Current name: Department name from route model
Arabic title: اسم القسم من بيانات المسار
English title: Department name from route model
Title key: `dynamic/hardcoded, see source evidence`
Class: `DepartmentDetailScreen`
File: `lib/features/onboarding/presentation/screens/department_detail_screen.dart`
Route: `/department-detail`

DOMAIN: onboarding
PURPOSE: Displays a selected department’s description, head-of-department identity, contact/profile data and staff rating summary.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Displays a selected department’s description, head-of-department identity, contact/profile data and staff rating summary.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: Route declaration `/department-detail` at `lib/core/router/routes/onboarding_routes.dart:81`; UI producers: `lib/features/onboarding/presentation/screens/college_departments_screen.dart`. Route gate: profiles.read. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Entry `/department-detail` with department payload from CollegeDepartments _DepartmentCard. Back via app helper; HOD card has no tap/navigation callback in DepartmentDetailScreen.

### ENTRY / EXIT NAVIGATION

`/department-detail` requires `DepartmentModel` under extra `department` and `Color` under `color`, produced by `_DepartmentCard` in `/college-departments`; no onward route from this page.

### USER GOAL

Displays a selected department’s description, head-of-department identity, contact/profile data and staff rating summary.

### VISIBLE STRUCTURE

Scaffold/GlassScaffold → CustomScrollView/GlassSliverAppBar(back/title) → department hero/description sections → `_buildHodSection` querying department head → `_HoDIdentityCard` with profile, chips/location/rating stats and custom `_HoloLinesPainter`; source helper sections render department metrics.

### COMPONENT TREE

DepartmentDetailScreen → `_buildHodSection` → profileDirectoryProvider → `_HoDIdentityCard` → `_buildProfileSection`, `_buildChip`, `_buildLocationStat`, `_buildRatingStat`; ratingAsync from professorAverageRatingProvider(hod.id); `_HoloLinesPainter`.

### DATA DISPLAYED

Department nameAr/nameEn, code/description; head full name/avatar/email or bio and role; rating average/count; location/stat chips and department theme color, with unknown-HOD hidden.

### DATA SOURCES

Department model passed as route payload; profileDirectoryProvider resolves HOD profile by role/user scope and professorAverageRatingProvider loads average rating; no writes.

WRITE PATHS: NONE — NOT APPLICABLE. Department payload plus InstitutionalRepository profile-directory provider and average-rating provider/repository. Need exact repository target/RPC follows in data matrix; no mutation.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE for this screen write path; route admission and any underlying data-read scope are listed separately in route/data matrices.

### RESPONSIVE BEHAVIOR

Scrollable details; no breakpoint/adaptive parent.

### RTL / LTR

Arabic/English model fields and locale-aware text; icon/position handling uses mix directional/physical layout; no explicit Directionality.

### LIGHT / DARK

Glass style and theme colors plus department accent; custom painter and star/rating color; profile avatar imagery.

### TEST COVERAGE

No exact screen/widget test identified; rating/provider tests not full E2E.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: UNIVERSITY. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ONBO-038

Current name: Choose Your Language
Arabic title: اختر لغتك
English title: Choose Your Language
Title key: `onboarding.choose_language`
Class: `LanguageScreen`
File: `lib/features/onboarding/presentation/screens/language_screen.dart`
Route: `/language-selection`

DOMAIN: onboarding
PURPOSE: Lets a first-run user choose Arabic, English, German or Chinese and continues to style selection.
PRIMARY USER: Public/signed-out user. Task: Lets a first-run user choose Arabic, English, German or Chinese and continues to style selection.
SUPPORTED ROLES: public Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/language-selection` at `lib/core/router/routes/onboarding_routes.dart:21`; UI producers: `lib/features/welcome/presentation/screens/welcome_screen.dart`, `lib/features/onboarding/presentation/screens/style_screen.dart`. Route gate: none. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry `/language-selection` from Welcome, back goes `/welcome`; selection goes `/transition` with nextPath `/ui-style-selection`.

### ENTRY / EXIT NAVIGATION

Public route `/language-selection`, entered from Welcome “Get Started” and transition flow; back `/welcome`; selection `/transition` → `/ui-style-selection`.

### USER GOAL

Lets a first-run user choose Arabic, English, German or Chinese and continues to style selection.

### VISIBLE STRUCTURE

Scaffold → Stack(AnimatedMeshBackground, SafeArea) → padded Column(back GestureDetector, localized heading/helper, two-column GridView.count of four _LanguageCard, bottom spacing). Cards animate press/selection.

### COMPONENT TREE

LanguageScreen → _LanguageScreenState._navigateToNext → LocaleSettings.setLocale → go(/transition,nextPath=/ui-style-selection) → _LanguageCard x4 (ar/en/de/zh).

### DATA DISPLAYED

Four language names/native labels, subtitles, selected language indicator, localized heading/helper and transition message.

### DATA SOURCES

LocaleSettings current value and setLocale local app localization state; no backend.

WRITE PATHS: See source trace: LOCAL_SETTING: LocaleSettings current locale; no API/repository.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_PARTIAL — authenticated read authorization follows the provider/repository operation noted above; exact policies are in the data/security matrix.

### RESPONSIVE BEHAVIOR

Two-column fixed GridView.count, SafeArea and symmetric 24 padding; no responsive breakpoint.

### RTL / LTR

Heading/helper use localization; option names are hardcoded native language names; languages Arabic/English/German/Chinese; physical arrowLeft.

### LIGHT / DARK

Theme.of brightness and primary; AnimatedMeshBackground, hardcoded translucent white, Google Fonts, card animations.

### TEST COVERAGE

No exact onboarding language widget test found.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: AUTH. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ONBO-039

Current name: Rate this Professional
Arabic title: Rate this Professional (hardcoded English)
English title: Rate this Professional
Title key: `hardcoded literal`
Class: `StaffRatingDetailScreen`
File: `lib/features/onboarding/presentation/screens/staff_rating_detail_screen.dart`
Route: `/staff-rating-detail`

DOMAIN: onboarding
PURPOSE: Shows a staff member’s profile/rating summary and opens the rating submission form.
PRIMARY USER: Authenticated user with route admission: academic_advisor, freshman, regular_student, student and other granted roles. Task: Shows a staff member’s profile/rating summary and opens the rating submission form.
SUPPORTED ROLES: academic_advisor, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: ratings.submit, grades.read
ENTRY POINTS: Route declaration `/staff-rating-detail` at `lib/core/router/routes/onboarding_routes.dart:59`; UI producers: `lib/features/onboarding/presentation/screens/academic_staff_screen.dart`. Route gate: ratings.submit OR grades.read. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Entry /staff-rating-detail with staffMember extra from academic staff row. Back; action pushes /submit-rating with same staffMember extra.

### ENTRY / EXIT NAVIGATION

`/staff-rating-detail` requires Map extra `staffMember`, produced from staff row only when member id is null. Exit to `/submit-rating` with same map or back.

### USER GOAL

Shows a staff member’s profile/rating summary and opens the rating submission form.

### VISIBLE STRUCTURE

Scaffold variant → CustomScrollView → GlassSliverAppBar/back/title → staff hero/profile and rating summary sections → `_buildRatingSection`, metric cards, action card, reviews header and `_buildReviews` list.

### COMPONENT TREE

StaffRatingDetailScreen → _buildBody → `_buildRatingSection`, `_buildMetricCard`, `_buildActionCard`, `_buildReviewsHeader`, `_buildReviews`; action card pushes SubmitRatingScreen(extra staffMember).

### DATA DISPLAYED

Staff name, role/title, avatar, department, overall/general/curriculum scores and metric values, review excerpts/counts/dates as sourced from passed map or literal fallback.

### DATA SOURCES

staffMember map is required extra; style provider only. Rating/review content is locally supplied by staffMember fields/static fallback in widget; no provider/repository read in this screen.

WRITE PATHS: NONE — NOT APPLICABLE. PRODUCT_STATIC_CONTENT / route payload for fields; no backend read/write/realtime in this screen.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE for this screen write path; route admission and any underlying data-read scope are listed separately in route/data matrices.

### RESPONSIVE BEHAVIOR

CustomScrollView; no width breakpoint.

### RTL / LTR

Some Arabic/English staff fields from payload/localization; submit title/action includes hardcoded English; physical back icon.

### LIGHT / DARK

GlassScaffold branch; Theme.of and hardcoded blue/orange/rating colors, profile image, painter/card animations if in source.

### TEST COVERAGE

No exact screen/action widget test found.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: UNIVERSITY. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ONBO-040

Current name: Choose Your App Style
Arabic title: اختر نمط التطبيق الخاص بك
English title: Choose Your App Style
Title key: `onboarding.choose_app_style`
Class: `StyleScreen`
File: `lib/features/onboarding/presentation/screens/style_screen.dart`
Route: `/ui-style-selection`

DOMAIN: onboarding
PURPOSE: Lets a user choose Classic Solid or Modern Glass appearance and continues to theme selection.
PRIMARY USER: Public/signed-out user. Task: Lets a user choose Classic Solid or Modern Glass appearance and continues to theme selection.
SUPPORTED ROLES: public Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/ui-style-selection` at `lib/core/router/routes/onboarding_routes.dart:25`; UI producers: `lib/features/onboarding/presentation/screens/language_screen.dart`, `lib/features/onboarding/presentation/screens/theme_screen.dart`. Route gate: none. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry `/ui-style-selection` after LanguageScreen; back `/language-selection`; selection `/transition` with nextPath `/theme-selection`.

### ENTRY / EXIT NAVIGATION

Public route `/ui-style-selection`; entry from Language transition; back `/language-selection`; choices `/transition` → `/theme-selection`.

### USER GOAL

Lets a user choose Classic Solid or Modern Glass appearance and continues to theme selection.

### VISIBLE STRUCTURE

Scaffold → Stack(AnimatedMeshBackground, SafeArea) → padded Column(back gesture, heading, helper, two _StyleCard options, bottom “almost there” copy).

### COMPONENT TREE

StyleScreen → styleControllerProvider current AppStyle → _selectStyle → StyleController.setStyle local preference → go(/transition,nextPath=/theme-selection) → _StyleCard Classic/Glass.

### DATA DISPLAYED

Localized choose-style title/helper, Classic Solid vs Modern Glass names/descriptions, active style state, premium label and transition message.

### DATA SOURCES

StyleController provider and local preference only; no backend.

WRITE PATHS: NONE — NOT APPLICABLE. LOCAL_SETTING via StyleController/SharedPreferences; no backend.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE for this screen write path; route admission and any underlying data-read scope are listed separately in route/data matrices.

### RESPONSIVE BEHAVIOR

Vertical card stack in fixed 24 padding; no breakpoint/adaptive layout.

### RTL / LTR

Labels localized; transition messages hardcoded English; arrowLeft fixed.

### LIGHT / DARK

Theme.of background/primary; AnimatedMeshBackground, animated cards, glass icon card and hardcoded opacity/colors.

### TEST COVERAGE

No exact widget test found.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: SHARED. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ONBO-041

Current name: Submit Rating
Arabic title: Submit Rating (hardcoded English)
English title: Submit Rating
Title key: `hardcoded literal`
Class: `SubmitRatingScreen`
File: `lib/features/onboarding/presentation/screens/submit_rating_screen.dart`
Route: `/submit-rating`

DOMAIN: onboarding
PURPOSE: Collects a user’s rating scores and optional comment for a selected staff member; submit control is disabled in current source.
PRIMARY USER: Authenticated user with route admission: academic_advisor, freshman, regular_student, student and other granted roles. Task: Collects a user’s rating scores and optional comment for a selected staff member; submit control is disabled in current source.
SUPPORTED ROLES: academic_advisor, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: ratings.submit, grades.read
ENTRY POINTS: Route declaration `/submit-rating` at `lib/core/router/routes/onboarding_routes.dart:70`; UI producers: `lib/features/onboarding/presentation/screens/staff_rating_detail_screen.dart`. Route gate: ratings.submit OR grades.read. state.extra: state.extra required.
EXIT / NEXT DESTINATIONS: Entry `/submit-rating` with staffMember extra from StaffRatingDetailScreen. Back is app bar/back stack; submit cannot proceed.

### ENTRY / EXIT NAVIGATION

`/submit-rating` requires staffMember Map, produced by StaffRatingDetailScreen action. No exit/back control in its app bar source; system back behavior remains platform Navigator behavior.

### USER GOAL

Collects a user’s rating scores and optional comment for a selected staff member; submit control is disabled in current source.

### VISIBLE STRUCTURE

Scaffold/GlassScaffold → CustomScrollView → GlassSliverAppBar with hardcoded “Submit Rating” → SliverPadding → staff prompt → General Performance rating section (5 stars) → Curriculum Excellence section (5 stars) → Optional Comments TextField → disabled ElevatedButton(onPressed:null).

### COMPONENT TREE

SubmitRatingScreen → _buildBody → `_buildRatingCategory` x2 → IconButton stars update `_generalRating` / `_curriculumRating` → `_buildCommentField` → `_buildSubmitButton` disabled.

### DATA DISPLAYED

Staff name; General Performance and Curriculum Excellence labels/descriptions; two 0–5 rating scores; optional comments; star selection; disabled submit action.

### DATA SOURCES

Requires staffMember route extra for interpolated name; style provider. Rating/comment state stays in screen controllers; no provider/repository/backend call exists.

WRITE PATHS: NONE — NOT APPLICABLE. LOCAL_ONLY; no backend.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

Optional comments TextField; no required validation; two local 0–5 star scores; submit button is disabled (onPressed:null), so no backend target.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE for this screen write path; route admission and any underlying data-read scope are listed separately in route/data matrices.

### RESPONSIVE BEHAVIOR

Sliver scroll; TextField keyboard insets not explicitly adapted; no responsive breakpoint.

### RTL / LTR

Title, prompt, categories and descriptions are hardcoded English; staff member name interpolated; back/icon no RTL handling.

### LIGHT / DARK

GlassScaffold/style provider; hardcoded blue/orange/amber/white colors; Google Fonts and icons.

### TEST COVERAGE

No exact widget test. No repository/database test because no operation exists.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: UNIVERSITY. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: ONBO-042

Current name: Choose Your Theme
Arabic title: اختر الموضوع الخاص بك
English title: Choose Your Theme
Title key: `onboarding.choose_app_theme`
Class: `ThemeScreen`
File: `lib/features/onboarding/presentation/screens/theme_screen.dart`
Route: `/theme-selection`

DOMAIN: onboarding
PURPOSE: Lets a user choose Light or Dark theme and routes to login.
PRIMARY USER: Public/signed-out user. Task: Lets a user choose Light or Dark theme and routes to login.
SUPPORTED ROLES: public Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/theme-selection` at `lib/core/router/routes/onboarding_routes.dart:29`; UI producers: `lib/features/onboarding/presentation/screens/style_screen.dart`. Route gate: none. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry `/theme-selection` after StyleScreen; back `/ui-style-selection`; selection `/transition` with nextPath `/login`.

### ENTRY / EXIT NAVIGATION

Public `/theme-selection`; entry from style transition; back `/ui-style-selection`; choice `/transition` → `/login`.

### USER GOAL

Lets a user choose Light or Dark theme and routes to login.

### VISIBLE STRUCTURE

Scaffold → Stack(AnimatedMeshBackground, SafeArea) → padded Column(back gesture, title/helper, horizontal Row of expanded _ThemeCard Light and Dark, three-step indicator with third active).

### COMPONENT TREE

ThemeScreen → themeControllerProvider current ThemeMode → _selectTheme → ThemeController.setTheme local preference → go(/transition,nextPath=/login) → _ThemeCard x2.

### DATA DISPLAYED

Localized title/helper, Light Mode/Dark Mode options, active choice, progress indicator; transition message hardcoded English.

### DATA SOURCES

ThemeController/SharedPreferences only; no backend.

WRITE PATHS: NONE — NOT APPLICABLE. LOCAL_SETTING via ThemeController; no backend.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE for this screen write path; route admission and any underlying data-read scope are listed separately in route/data matrices.

### RESPONSIVE BEHAVIOR

Two equal Expanded cards within Row (fixed spacing 20); no responsive breakpoint.

### RTL / LTR

Localized labels; hardcoded English transition message; arrowLeft physically directed.

### LIGHT / DARK

Theme.of brightness/primary; AnimatedMeshBackground, hardcoded translucent colors, animated theme cards and step indicator.

### TEST COVERAGE

No exact widget test found.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: SHARED. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: SETT-043

Current name: About App
Arabic title: حول التطبيق
English title: About App
Title key: `settings.about_app`
Class: `AboutScreen`
File: `lib/features/settings/presentation/screens/about_screen.dart`
Route: `/about`

DOMAIN: settings
PURPOSE: Presents static Horus application, university, developer, platform/backend, version and product-description information.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Presents static Horus application, university, developer, platform/backend, version and product-description information.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: Route declaration `/about` at `lib/core/router/routes/settings_routes.dart:19`; UI producers: `lib/features/settings/presentation/screens/settings_screen_items.dart`. Route gate: profiles.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /about from Settings About row. Back uses context.backToHorus. No child navigation.

### USER GOAL

Presents static Horus application, university, developer, platform/backend, version and product-description information.

### VISIBLE STRUCTURE

Scaffold/GlassScaffold → CustomScrollView → GlassSliverAppBar (back, About App title) → SliverPadding(24) → centered theme-aware logo, Horus Portal name, hardcoded v1.0.0 → GlassContainer info rows (university, developer, platform, backend) → GlassContainer description → copyright text.

### COMPONENT TREE

AboutScreen
├── GlassScaffold OR Scaffold
│   └── CustomScrollView
│       ├── GlassSliverAppBar + back IconButton
│       └── SliverPadding → SliverList
│           ├── theme-selected Image.asset logo
│           ├── Horus Portal Text + v1.0.0 Text
│           ├── GlassContainer → _buildInfoRow ×4
│           ├── GlassContainer description Text
│           └── copyright Text

### DATA DISPLAYED

Logo variant; “Horus Portal”; “v1.0.0”; Horus University; GT-AXE Team; Flutter / Dart; Supabase; localized product summary; “© 2026 Horus University. All rights reserved.”

### DATA SOURCES

Only styleControllerProvider local appearance state; remaining content is product static text and bundled logo assets.

WRITE PATHS: NONE — NOT APPLICABLE.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME only where app auth infrastructure is active.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static source content; no explicit async state unless stated in visible structure.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE — static product information; route permission is in route matrix.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: CustomScrollView/SliverList with fixed image dimensions and 24 padding; no breakpoint/adaptive scaffold.

### RTL / LTR

App bar, university/backend labels and summary use settings localization; brand/version/developer/platform/copyright are hardcoded English. ArrowLeft is non-directional.

### LIGHT / DARK

Theme.of selects primary/hint/body colors and logo asset by brightness; GlassScaffold/GlassContainer. Static imagery is bundled Logo_dark.png/Logo_light.png; fixed spacing/radius, no animation.

### TEST COVERAGE

No exact AboutScreen widget/action test located.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: PROFILE_MORE. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: SETT-044

Current name: Change Password
Arabic title: تغيير كلمة المرور
English title: Change Password
Title key: `settings.change_password`
Class: `ChangePasswordScreen`
File: `lib/features/settings/presentation/screens/change_password_screen.dart`
Route: `/change-password`

DOMAIN: settings
PURPOSE: Lets an authenticated user enter a new password twice, validates required fields, minimum length 6 and equality, then requests a password change through Supabase Auth.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Lets an authenticated user enter a new password twice, validates required fields, minimum length 6 and equality, then requests a password change through Supabase Auth.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni, dorm_supervisor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: Route declaration `/change-password` at `lib/core/router/routes/settings_routes.dart:15`; UI producers: `Repository-wide literal route search found no UI producer. Settings instead pushes `/forgot-password`; the route is declared and protected but ChangePasswordScreen has no normal entry.`. Route gate: profiles.self_edit. state.extra: NOT FOUND — no extra/state required..
EXIT / NEXT DESTINATIONS: Entry: /change-password route; callers include SecurityScreen action tile (currently wired as empty callback, so not reachable there), and other explicit route producers listed in routes.json. Back uses context.backToHorus; success also returns with backToHorus. No next workflow.

### USER GOAL

Lets an authenticated user enter a new password twice, validates required fields, minimum length 6 and equality, then requests a password change through Supabase Auth.

### VISIBLE STRUCTURE

CustomScrollView → GlassSliverAppBar(expandedHeight 120, pinned; arrow-left back; localized Change Password title) → SliverPadding(24) → SliverList: lock icon (60), helper sentence, new-password TextFormField with lock prefix and visibility toggle, confirm-password TextFormField with lock prefix and visibility toggle, ElevatedButton that displays a 24px progress indicator while submitting. Scaffold variant is GlassScaffold when style is glass, otherwise Scaffold.

### COMPONENT TREE

ChangePasswordScreen
└── _ChangePasswordScreenState
    ├── GlassScaffold OR Scaffold
    │   └── CustomScrollView
    │       ├── GlassSliverAppBar
    │       └── SliverPadding → SliverList
    │           ├── lock Icon
    │           ├── helper Text
    │           ├── new-password TextFormField + visibility IconButton
    │           ├── confirm-password TextFormField + visibility IconButton
    │           └── ElevatedButton / CircularProgressIndicator
    └── _showError → floating SnackBar

### DATA DISPLAYED

Localized title “Change Password” / “تغيير كلمة المرور”; helper “Enter your new password below” / “أدخل كلمة المرور الجديدة أدناه”; new password and confirmation inputs (obscured by default); inline-visible validation messages for empty values, fewer than 6 characters, mismatch; submitting spinner; success/error SnackBar. Password values themselves are user input and are not echoed.

### DATA SOURCES

Screen watches styleControllerProvider for Glass vs Classic presentation. Authentication state and Supabase client are owned by AuthController. No user/profile table read is made by this screen.

WRITE PATHS: ChangePasswordScreen._changePassword → AuthController.updatePassword(newPass) → Supabase Auth client.auth.updateUser(UserAttributes(password: newPass)); no app table/RPC. Auth errors propagate to AppErrorMapper.safeMessage and floating SnackBar. No repository layer.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME: shared authorization refresh subscription may affect active signed-in identity; this screen does not subscribe to feature content.

### FORMS

New password: TextFormField, required by submit check, obscured default, no preset, length >=6; confirm password: TextFormField, required, obscured default, must equal new password. No Form validator, autocorrect override, or read-only state. Submit disabled only while _isLoading. Server applies Auth password policy; exact project policy not inferred here.

### SCREEN STATES

Initial editable state; new/confirm text; each visibility toggle; field-empty, password-too-short, mismatch validation SnackBars; submitting disabled button + spinner; Auth success SnackBar then back; Auth failure SnackBar; disposed controller cleanup. No explicit offline/unauthorized/empty state.

### SECURITY

Route admission: profiles.self_edit capability (route guard). Supabase Auth updateUser requires the current authenticated session; no Postgres RLS applies. Backend status: BACKEND_AUTH_VERIFIED for authenticated Auth SDK operation; no separate app table authorization.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE. Source uses CustomScrollView/SliverList and fixed 24 padding; no MediaQuery/LayoutBuilder/breakpoint/adaptive scaffold. GlassSliverAppBar is shared. Runtime overflow not certified.

### RTL / LTR

Uses strings.g keys settings.change_password, enter_your_new_password, new_password, confirm_password, please_fill_all_fields, password_must_be_at_least_6_ch, passwords_do_not_match, password_changed_successfully. English and Arabic values present in localization resources. ArrowLeft is hardcoded non-directional; padding symmetric; no local Directionality override.

### LIGHT / DARK

Reads Theme.of primaryColor, hintColor, colorScheme; AppStyle chooses GlassScaffold vs Scaffold. Hardcoded green success/red error, white text, alpha white glass input fill, radius 12/16. No screen-specific logo. ThemeController is not read directly.

### TEST COVERAGE

Unit/Auth coverage exists elsewhere for authentication state, but no exact change-password widget, route, Auth updateUser behavior, or end-to-end test found. Screen/action verification: widget NO; unit PARTIAL; repository N/A; route test NO; database N/A; runtime E2E NO.

### CLASSIFICATION / MIGRATION MAPPING

Classification IMPROVE; migration mapping PROFILE_MORE + SHARED. Keep authenticated credential change flow and validation.


## SCREEN: SETT-045

Current name: Privacy Policy
Arabic title: سياسة الخصوصية
English title: Privacy Policy
Title key: `settings.privacy_policy`
Class: `PrivacyPolicyScreen`
File: `lib/features/settings/presentation/screens/privacy_policy_screen.dart`
Route: `/privacy-policy`

DOMAIN: settings
PURPOSE: Displays a hardcoded privacy policy in Arabic or English with a fixed February 2026 last-updated label.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Displays a hardcoded privacy policy in Arabic or English with a fixed February 2026 last-updated label.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: Route declaration `/privacy-policy` at `lib/core/router/routes/settings_routes.dart:20`; UI producers: `lib/features/settings/presentation/screens/settings_screen_items.dart`. Route gate: profiles.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /privacy-policy from Settings Privacy Policy row; back uses context.backToHorus; no child destinations.

### USER GOAL

Displays a hardcoded privacy policy in Arabic or English with a fixed February 2026 last-updated label.

### VISIBLE STRUCTURE

Scaffold/GlassScaffold → CustomScrollView → GlassSliverAppBar (back, Privacy Policy title) → SliverPadding(24) → centered “Last updated February 2026” → repeated GlassContainer sections with title and paragraph → copyright text.

### COMPONENT TREE

PrivacyPolicyScreen
├── GlassScaffold OR Scaffold
│   └── CustomScrollView
│       ├── GlassSliverAppBar + back IconButton
│       └── SliverPadding → SliverList
           ├── last-updated Text
           ├── GlassContainer × policy sections (title + content)
           └── copyright Text

### DATA DISPLAYED

Last updated February 2026; Information We Collect; How We Use Your Data; Data Security; Data Sharing; Your Rights; Contact Us with privacy@horus.edu.eg, Horus University, El-Horreya, Cairo, Egypt; © 2026 Horus University. Arabic section array is selected when locale languageCode is ar.

### DATA SOURCES

Reads styleControllerProvider and LocaleSettings current language only. Policy text comes from in-file _englishSections/_arabicSections constants.

WRITE PATHS: NONE — NOT APPLICABLE.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME only where app auth infrastructure is active.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static source content; no explicit async state unless stated in visible structure.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE — in-app static policy copy; no data operation.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: scrollable slivers, 24 fixed padding; no breakpoint/adaptive helper.

### RTL / LTR

Title and date use localization keys; policy sections are hardcoded bilingual arrays. ArrowLeft is non-directional, text alignment uses start.

### LIGHT / DARK

AppStyle chooses GlassScaffold; Theme.of primary/hint/body; GlassContainer cards, fixed 20 radius and hardcoded policy copy. No images/animations.

### TEST COVERAGE

No exact PrivacyPolicyScreen widget/action test found.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: PROFILE_MORE. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: SETT-046

Current name: Profile
Arabic title: الملف الشخصي
English title: Profile
Title key: `settings.edit_profile`
Class: `ProfileScreen`
File: `lib/features/settings/presentation/screens/profile_screen.dart`
Route: `/profile`

DOMAIN: settings
PURPOSE: Shows current authenticated profile information and allows editing name, phone and bio, selecting/removing an avatar, and saving the profile through update_my_profile.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Shows current authenticated profile information and allows editing name, phone and bio, selecting/removing an avatar, and saving the profile through update_my_profile.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni, dorm_supervisor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: Route declaration `/profile` at `lib/core/router/routes/settings_routes.dart:14`; UI producers: `lib/features/settings/presentation/screens/settings_screen_sections.dart`, `lib/features/onboarding/presentation/screens/college_details_screen.dart`, `lib/features/onboarding/presentation/screens/department_detail_screen.dart`, `lib/features/academic/presentation/screens/schedule_builder_screen.dart`. Route gate: profiles.self_edit. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /profile via settings/account rows and route producers in routes.json. Back action returns via app back helper. Avatar options are modal. Save remains on profile after success; no onward screen. Forgot-password is a sibling destination from settings, not profile form.

### USER GOAL

Shows current authenticated profile information and allows editing name, phone and bio, selecting/removing an avatar, and saving the profile through update_my_profile.

### VISIBLE STRUCTURE

Scaffold with SliverAppBar and profile identity header/avatar; sliver content includes Personal Info form fields (full name, phone, bio), account-information rows (email, role, national ID/status where profile model supplies them), save button. Avatar action opens bottom sheet with camera, gallery, and conditional remove-photo choices. Screen declares profile editing/display/field part files.

### COMPONENT TREE

ProfileScreen
├── _ProfileScreenState
├── Scaffold → CustomScrollView / SliverAppBar / Sliver content
├── profile header/avatar and _pickImage bottom sheet
│   ├── _imagePickerOption(Take photo)
│   ├── _imagePickerOption(Choose from gallery)
│   └── conditional _imagePickerOption(Remove photo)
├── Form + profile fields (profile_fields.dart)
├── profile_display_sections.dart account/personal sections
└── _saveProfile / _uploadAvatar → SnackBars

### DATA DISPLAYED

Auth profile fullName, email, phone, bio, avatarUrl, role, national ID/student ID and account status where present; form values name/phone/bio; avatar image or placeholder; saving/uploading indicators and success/failure SnackBars. Role/name text derives from AuthController profile.

### DATA SOURCES

ProfileScreen watches authControllerProvider for profile/user fields and styleControllerProvider for Glass presentation. No separate profile read at screen build; AuthController bootstrap loads profile state through its repository/RPC path documented for AUTH-020.

WRITE PATHS: Avatar camera/gallery → image_picker pickImage(imageQuality 80,maxWidth/maxHeight 800) → read bytes → Supabase Storage bucket avatars uploadBinary at {userId}/{timestamp}.{ext} → public URL → RPC update_my_profile(p_full_name,p_phone,p_bio,p_avatar_url). Save form → validate (full name required; phone/bio optional per profile_fields.dart) → direct RPC update_my_profile with full name/phone/bio. Catch shows upload/save error; success Snackbar; no explicit storage cleanup on replacement/removal. Remove-photo clears _selectedImage only; does not call RPC to clear avatar URL.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME may refresh shared auth profile state but this screen does not subscribe to profile table changes.

### FORMS

Full name TextField required validator; phone TextField uses phone keyboard and optional behavior; bio multiline optional. Initial values from current profile. Save validates form then RPC update_my_profile. Avatar is ImagePicker camera/gallery and conditional remove. Inputs writable; save/upload flags control progress. Exact validators recorded from profile_fields.dart.

### SCREEN STATES

Loaded profile; empty/missing values use fallback display; selected avatar, upload progress, save progress; picker cancelled; upload/save success and caught failure SnackBars. No explicit provider loading/error state on profile screen. Remove photo local selection only; no persisted removal state.

### SECURITY

Route admission profiles.self_edit. `update_my_profile` RPC is the app mutation endpoint; trace its migration definition and grants/RLS in policy sources before claiming complete scope. Storage avatars bucket policies constrain authenticated user folder where configured. Backend status BACKEND_AUTH_PARTIAL unless RPC and storage policies verified in current local migrations.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; profile sliver/form layout with fixed paddings; no breakpoint/adaptive scaffold evidence located in main/part files. Runtime certification separate.

### RTL / LTR

Uses extracted profile keys with Arabic/English localization. Upload success/error and profile update status use explicit Arabic/English branch; camera plugin/system sheet follows platform locale. Back icon is the fixed ArrowLeft glyph; source does not apply a locale-based icon flip. Form alignment follows app locale; no custom Directionality.

### LIGHT / DARK

Theme.of color scheme, primary, card, scaffold; GlassContainer and GlassScaffold for style mode. Hardcoded modal gradient and status colors; avatar imagery from network/storage URL; no explicit dark/light logo variant. Theme compatibility not runtime tested.

### TEST COVERAGE

No exact profile edit/avatar upload E2E identified; any auth/profile tests cover controller/RPC separately. Widget NO/PARTIAL depending `profile` test search; unit/repository tests not screen E2E; route test mapped in test matrix; runtime E2E NO.

### CLASSIFICATION / MIGRATION MAPPING

Classification IMPROVE; mapping PROFILE_MORE. Preserve profile editing, avatar upload and account identity fields.


## SCREEN: SETT-047

Current name: Settings
Arabic title: الإعدادات
English title: Settings
Title key: `settings.title`
Class: `SettingsScreen`
File: `lib/features/settings/presentation/screens/settings_screen.dart`
Route: `/settings`

DOMAIN: settings
PURPOSE: Central settings page for account/profile/password/about/privacy, visual style and theme, performance effects, local notification preference, notification center, app language, support/feedback/rating affordances, and logout.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Central settings page for account/profile/password/about/privacy, visual style and theme, performance effects, local notification preference, notification center, app language, support/feedback/rating affordances, and logout.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni, dorm_supervisor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: Route declaration `/settings` at `lib/core/router/routes/settings_routes.dart:10`; UI producers: `lib/features/settings/presentation/screens/settings_screen_preferences.dart`, `lib/features/home/presentation/screens/control_dashboard_screen.dart`, `lib/features/home/presentation/screens/home_screen.dart`. Route gate: profiles.self_edit. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /settings through shell/settings producers in routes.json. Header home button go(/home); account profile and edit-profile rows push /profile; password recovery pushes /forgot-password; notification center pushes /notifications; About and Privacy push /about and /privacy-policy; style/language route through /transition extra {nextPath:/settings,message,isRefresh,onComplete}; logout goes /login after signOut.

### USER GOAL

Central settings page for account/profile/password/about/privacy, visual style and theme, performance effects, local notification preference, notification center, app language, support/feedback/rating affordances, and logout.

### VISIBLE STRUCTURE

Classic Scaffold or GlassScaffold → CustomScrollView → _buildImmersiveHeader → SliverPadding(horizontal 18, vertical 24) → SliverList in order: Account header + account section; Appearance header + appearance section; Notifications header + notification section; Language/Region section; Support section; About section; logout button. Each section is a GlassContainer with rows/dividers; immersive header includes profile identity and home/back navigation. Bottom sheets: language selector; support contacts; feedback rating/text.

### COMPONENT TREE

SettingsScreen
├── _SettingsScreenState (glow AnimationController, notifications_enabled preference)
├── GlassScaffold OR Scaffold
│   └── CustomScrollView
│       ├── _buildImmersiveHeader
│       └── SliverPadding → SliverList
│           ├── _buildSectionHeader + _buildAccountSection
│           ├── _buildSectionHeader + _buildAppearanceSection
│           ├── _buildSectionHeader + _buildNotificationsSection
│           ├── _buildLanguageSection
│           ├── _buildSupportSection
│           ├── _buildAboutSection
│           └── _buildLogoutButton
├── language sheet: _buildLanguageItem
├── support sheet: _supportOption
└── feedback sheet: rating GestureDetectors + TextField + submit GestureDetector

### DATA DISPLAYED

Authenticated profile avatar, full name/email/account descriptors; appearance current Glass/Classic and Light/Dark; battery saver value when Glass style; notifications_enabled and notification-center entry; current locale name (English, العربية, Deutsch, 中文); support email support@horus.edu.eg, phone “20 10 0000 0000”, WhatsApp descriptor; feedback rating 1–5 and free text; about/privacy; app-version details destination; logout. Notification preference defaults true. Test notification/rating/feedback success copy is static confirmation.

### DATA SOURCES

SettingsScreen watches styleControllerProvider and themeControllerProvider. _loadNotificationPref reads SharedPreferences key notifications_enabled (default true). Header watches authControllerProvider for current profile. Other account display source is AuthController state; no feature repository is read by the settings screen.

WRITE PATHS: Theme: _handleThemeSwitch → ThemeController.setTheme → SharedPreferences theme_mode. Style: _handleStyleSwitch → StyleController.setStyle → SharedPreferences style key → /transition. Language: LocalePreferences.set via /transition onComplete. Performance: LowPerformanceController.toggle → SharedPreferences. Notifications: _toggleNotifications → SharedPreferences notifications_enabled only (does not invoke OS notification permission). Logout: AuthController.signOut → Supabase Auth signOut. Feedback submit, test-notification, rating, support contact options only show/dismiss local UI; no backend/platform service.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME: auth/controller refresh can update identity used by header; no settings feature subscription.

### FORMS

Feedback sheet has TextField maxLines 4, no required validation, default blank; selectedRating starts 5, updates locally; submit discards both values and shows a success SnackBar. No other form. Notification toggle is stored in SharedPreferences (`notifications_enabled`), default true.

### SCREEN STATES

Preference load defaults notifications_enabled=true; current theme/style/locales; animated entrance/glow; Glass-only battery saver row; support/language/feedback sheets; language/style transition; logout; test notification, feedback and rating SnackBars. No explicit loading/error states for local preferences; asynchronous persistence errors are not surfaced. No offline state.

### SECURITY

Settings route admission is route capability profiles.self_edit in route evidence. Logout uses Supabase Auth session signout; other persisted values are local preferences. Feedback/support/test-notification affordances have no server operation, so no backend authorization. Profile/password routes are separate targets.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: CustomScrollView/SliverList, padding 18; feedback bottom sheet reads MediaQuery.viewInsets; no explicit breakpoints/LayoutBuilder/adaptive scaffold/rail/grid. Settings responsive widget test exists but is not runtime certification.

### RTL / LTR

Screen strings through t.extracted and settings/shared keys; explicit English/Arabic selector plus Deutsch/Chinese; LocaleSettings.currentLocale drives Arabic detection. Support phone/email and “WhatsApp” are hardcoded. Directionality uses Flutter app locale; several icons (arrowLeft, arrowRight) are non-directional; support sheet uses crossAxisAlignment.start; some row paddings are symmetric.

### LIGHT / DARK

Reads Theme.of throughout, themeControllerProvider, styleControllerProvider, lowPerformanceControllerProvider. Classic/Glass scaffold; GlassContainer, GlassSliverAppBar. Numerous hardcoded gradients/colors (navy 0xFF1E1E3A/12122A, purple, cyan, amber, accent colors), spacing/radii, Google Fonts, AnimatedController glow plus flutter_animate. No logo in settings source.

### TEST COVERAGE

`test/features/settings/settings_responsive_layout_test.dart` references SettingsScreen and verifies source/widget layout behavior, not all settings operations. Widget: PARTIAL; unit tests for theme/style/locale controllers require targeted test matching; repository/database: N/A for local settings, Auth signout may have controller tests; route: test if present must be exact; runtime E2E NO.

### CLASSIFICATION / MIGRATION MAPPING

Classification STANDARDIZE; mapping PROFILE_MORE + SHARED. Preserve profile/password entry, theme/style/language/performance preferences, notification center, and logout. Contact/feedback/rating/test-notification controls are not integrated.


## SCREEN: SHAR-048

Current name: Forums
Arabic title: المنتديات
English title: Forums
Title key: `shared.forums`
Class: `ForumsScreen`
File: `lib/features/shared/presentation/screens/forums_screen.dart`
Route: `/forums`

DOMAIN: shared
PURPOSE: Lists forum records and shows each forum name with thread/member counts; forum row selection is currently a no-op.
PRIMARY USER: Authenticated user with route admission: professor, lecturer, teaching_assistant, regular_student and other granted roles. Task: Lists forum records and shows each forum name with thread/member counts; forum row selection is currently a no-op.
SUPPORTED ROLES: professor, lecturer, teaching_assistant, regular_student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: forums.access
ENTRY POINTS: Route declaration `/forums` at `lib/core/router/routes/shared_routes.dart:24`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`. Route gate: forums.access. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /forums route and producers in routes.json; back uses context.backToHorus. Forum row does not navigate.

### USER GOAL

Lists forum records and shows each forum name with thread/member counts; forum row selection is currently a no-op.

### VISIBLE STRUCTURE

Async loading/error early Scaffold → GlassScaffold/Scaffold → CustomScrollView → GlassSliverAppBar (back, Forums) → padded SliverList of _buildForumTile; each row is ListTile inside GlassContainer or card Container with icon, name, thread/member subtitle and chevron. Thread/member values are literal em dashes.

### COMPONENT TREE

ForumsScreen
├── ConsumerWidget reads forumsProvider/styleControllerProvider
├── loading/error branches
└── GlassScaffold OR Scaffold → CustomScrollView
    ├── GlassSliverAppBar + back
    └── SliverPadding → SliverList → _buildForumTile → ListTile(onTap: empty)

### DATA DISPLAYED

Forum name or nameAr by locale; thread count “—”; member count “—”; message-square icon; chevron; loading spinner/error/no explicit empty state.

### DATA SOURCES

ForumsScreen → forumsProvider → sharedRepositoryProvider → SharedRepository.getForums → SELECT public.forums; ForumRecord maps name/name_ar. Async provider errors become error page. No writes.

WRITE PATHS: NONE in row action; `onTap: () {}`. Repository supports forum posts elsewhere, but this screen has no post/detail route.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME only where app auth infrastructure is active.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static source content; no explicit async state unless stated in visible structure.

### SECURITY

BACKEND_AUTH_PARTIAL — SELECT public.forums is repository-backed and governed by current local RLS; no forum row mutation.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: sliver list, horizontal padding 20; no breakpoints/adaptive layout.

### RTL / LTR

Title/error/thread/member strings localized; forum name chooses Arabic name when locale is ar. ArrowLeft and chevronRight are non-directional. RTL runtime not tested.

### LIGHT / DARK

Theme/style providers, GlassScaffold/GlassContainer vs classic Container; hardcoded Colors.black12 border and primary accent. No imagery/animation beyond list page.

### TEST COVERAGE

No exact ForumsScreen widget/action test; No forum row-action test matched the test-source search; retrieval is covered only by provider/repository source, not an asserted UI test.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: SHARED. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: SHAR-049

Current name: Notifications
Arabic title: إشعارات
English title: Notifications
Title key: `shared.notifications`
Class: `NotificationsScreen`
File: `lib/features/shared/presentation/screens/notifications_screen.dart`
Route: `/notifications`

DOMAIN: shared
PURPOSE: Lists the signed-in user’s notification records with title, message, timestamp, category and read state; allows marking one or all notifications read.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Lists the signed-in user’s notification records with title, message, timestamp, category and read state; allows marking one or all notifications read.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni, dorm_supervisor, security_officer, parent Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: notifications.read
ENTRY POINTS: Route declaration `/notifications` at `lib/core/router/routes/shared_routes.dart:20`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`, `lib/features/settings/presentation/screens/settings_screen_sections.dart`. Route gate: notifications.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /notifications via Settings notification-center row and other route producers in routes.json. Back uses context.backToHorus. Tapping a notification only marks it read; there is no deep-link target or detail navigation.

### USER GOAL

Lists the signed-in user’s notification records with title, message, timestamp, category and read state; allows marking one or all notifications read.

### VISIBLE STRUCTURE

GlassScaffold when style is glass, otherwise Scaffold → CustomScrollView → GlassSliverAppBar(expandedHeight 140, floating and pinned; Notifications title; back button; done_all action with localized tooltip) → AsyncValue branch: centered spinner; error text; empty bell-off illustration and “No notifications yet”; or padded SliverList of notification tiles. Each tile shows category icon/color, title, message, relative timestamp, and read styling.

### COMPONENT TREE

NotificationsScreen
├── GlassScaffold OR Scaffold
│   └── CustomScrollView
│       ├── GlassSliverAppBar
│       │   ├── back IconButton
│       │   └── mark-all IconButton
│       └── notificationControllerProvider.when
│           ├── loading SliverFillRemaining
│           ├── error SliverFillRemaining
│           ├── empty SliverFillRemaining
│           └── SliverPadding → SliverList
│               └── _buildGravityTile → InkWell + category icon + title/message/time + read indicator

### DATA DISPLAYED

For each public.notifications record: id (used internally), title, message, created_at rendered by timeago, type mapped into academic/finance/security/social/general category, is_read (icon/title opacity). Empty-state copy, loading spinner, error label, “Mark all as read” tooltip.

### DATA SOURCES

NotificationsScreen → notificationControllerProvider (NotificationController.build/_fetchFromSupabase) → authControllerProvider current user → sharedRepositoryProvider.getNotifications(user.id) → SharedRepository SELECT public.notifications filtered user_id, ordered newest-first; map NotificationRecord → AppNotification; AsyncValue rendered in screen. Provider catches read exceptions, debug logs and returns [] (therefore fetch failure is rendered as empty, not error).

WRITE PATHS: Single row: tile tap → NotificationController.markAsRead(id), optimistic state update → SharedRepository.markAsRead(id) → UPDATE public.notifications read state for id; exception only debug-logged, optimistic state is not rolled back. Mark all: app-bar action → controller.markAllAsRead → repository UPDATE notifications for current user where unread; returns affected row count; provider updates local values only if returned count covers prior unread count; catches/logs errors.

### REALTIME

FEATURE_DATA_REALTIME: NONE — this provider fetches on build and mutation; no channel/stream or polling. GLOBAL_AUTH_REALTIME: app-level identity/authorization refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Async loading; loaded empty; loaded populated; error branch exists at widget but provider catches read errors and converts them to empty; read/unread visual variants; optimistic single-row update; mark-all conditional local update; write errors debug-log only. No offline indicator or retry control.

### SECURITY

Route admission notifications.read. Repository scopes SELECT and mark-all update by auth user id; inspect `shared_repository.dart` for single-row update implementation and local migrations for notifications RLS before asserting owner enforcement. Backend status: BACKEND_AUTH_PARTIAL for single-row mutation until owner predicate/policy established; mark-all filter is user-scoped. User-visible route permission does not prove notification table access.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: CustomScrollView/SliverList, horizontal page padding 20; no explicit breakpoint, MediaQuery, LayoutBuilder, adaptive shell or responsive grid.

### RTL / LTR

Title and empty/error content use shared localization keys. Mark-all tooltip is explicit Arabic/English branch. Notification content is backend-provided text and has no mixed-script direction wrapper; back arrow hardcoded ArrowLeft. Symmetric horizontal padding.

### LIGHT / DARK

Reads styleControllerProvider and Theme.of for scaffold/card/text colors; also hardcoded white/blue/green/red/orange category colors and white-on-glass opacity. GlassScaffold branch, no design token imports. No logo or significant animation.

### TEST COVERAGE

No exact NotificationsScreen widget/action test found. Shared repository tests, if any, do not prove screen E2E. Widget NO; unit/repository PARTIAL only if matching repository test exists; route NO; database policy test UNKNOWN pending targeted search; runtime E2E NO.

### CLASSIFICATION / MIGRATION MAPPING

Classification STANDARDIZE; migration mapping SHARED. Notification fetching/read state is unique shared functionality.


## SCREEN: SHAR-050

Current name: Runtime title argument
Arabic title: عنوان يمرر وقت التشغيل
English title: Runtime title argument
Title key: `shared.coming_soon`
Class: `PlaceholderScreen`
File: `lib/features/shared/presentation/screens/placeholder_screen.dart`
Route: `—`

DOMAIN: shared
PURPOSE: Reusable generic placeholder receiving a title parameter, displaying localized Coming Soon and under-development copy, and exposing a back action.
PRIMARY USER: No current route-granted user; reusable/unrouted class.. Task: Reusable generic placeholder receiving a title parameter, displaying localized Coming Soon and under-development copy, and exposing a back action.
SUPPORTED ROLES: NONE — no route role grant / route is unrouted. Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: NONE — no route declaration or callsite producer found in repository search; reusable widget class only.
EXIT / NEXT DESTINATIONS: Back helper returns to prior route if a future caller embeds the widget; currently no reachable flow.

### USER GOAL

Reusable generic placeholder receiving a title parameter, displaying localized Coming Soon and under-development copy, and exposing a back action.

### VISIBLE STRUCTURE

GlassScaffold → body with AppBar (back IconButton and caller-provided title) → centered Column containing localized Coming Soon heading and under-development description.

### COMPONENT TREE

PlaceholderScreen(title)
└── GlassScaffold
    ├── AppBar
    │   ├── back IconButton → context.backToHorus
    │   └── Text(title)
    └── Center → Column
        ├── Text(t.shared.coming_soon)
        └── Text(t.shared.this_feature_is_under_developm)

### DATA DISPLAYED

Constructor title string; localized Coming Soon heading; localized under-development description.

### DATA SOURCES

Title constructor argument and generated localization only. No provider, repository, cache, Supabase, storage, or external-service calls.

WRITE PATHS: NONE — NOT APPLICABLE.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME: NONE — no active route/producer.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static placeholder only; no loading, error, offline, form, or permission states.

### BUSINESS RULES

Only business rules explicitly found in this screen/provider/repository/RPC source are asserted above; no additional rule is inferred.

### SECURITY

No route gate and no backend data operation.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Colors.transparent; Theme.of reads 3; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: centered Column within GlassScaffold; no breakpoint/adaptive layout evidence.

### RTL / LTR

Uses shared.coming_soon and shared.this_feature_is_under_developm; title is caller supplied. Back icon is hardcoded arrowLeft.

### LIGHT / DARK

Shared GlassScaffold theme only; no screen-specific color override, asset or theme controller.

### ACCESSIBILITY

Static accessibility trace: no additional screen-specific Semantics/focus implementation was established in this source review; runtime screen-reader, keyboard-focus, and text-scaling behavior is not certified.

### DEPENDENCIES

Providers/controllers: none. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

No exact PlaceholderScreen widget test or route test found.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

UNREACHABLE reusable placeholder class. No future domain assigned because there is no current producer; preserve current placeholder behavior only if a future destination uses it.


## SCREEN: SHAR-051

Current name: Security
Arabic title: حماية
English title: Security
Title key: `shared.security`
Class: `SecurityScreen`
File: `lib/features/shared/presentation/screens/security_screen.dart`
Route: `/biometrics`

DOMAIN: shared
PURPOSE: Presents account-security information: biometric and two-factor switch rows, active-session navigation, and a change-password row.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Presents account-security information: biometric and two-factor switch rows, active-session navigation, and a change-password row.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni, dorm_supervisor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: Route declaration `/biometrics` at `lib/core/router/routes/shared_routes.dart:12`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`. Route gate: profiles.self_edit. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /security via routes and any settings producer recorded in routes.json. Back uses context.backToHorus. Active sessions pushes /sessions. Change-password row is visible but inert; direct /change-password route remains a separate route.

### USER GOAL

Presents account-security information: biometric and two-factor switch rows, active-session navigation, and a change-password row.

### VISIBLE STRUCTURE

GlassScaffold or Scaffold → CustomScrollView → GlassSliverAppBar(expanded 120, floating/pinned; Security title/back) → SliverToBoxAdapter with horizontal 20 padding → Authentication heading and two SwitchListTiles (biometric login true, two-factor false) → Device Management heading with active sessions ListTile and change-password ListTile. Tiles are wrapped in GlassContainer or card-colored Container.

### COMPONENT TREE

SecurityScreen
├── GlassScaffold OR Scaffold
│   └── CustomScrollView
│       ├── GlassSliverAppBar + back IconButton
│       └── SliverToBoxAdapter → Padding → Column
│           ├── _buildSecuritySection(Authentication)
│           │   ├── _buildSwitchTile(Biometric login, true)
│           │   └── _buildSwitchTile(Two-factor authentication, false)
│           └── _buildSecuritySection(Device management)
│               ├── _buildActionTile(View active sessions → /sessions)
│               └── _buildActionTile(Change password → empty callback)

### DATA DISPLAYED

Localized Security title; Authentication heading; Biometric login title/description; Two-factor authentication title/description; Device management heading; View active sessions title/description; Change password title/description. Biometric switch is hardcoded true, 2FA false; these values are not loaded from device/account state.

### DATA SOURCES

Only styleControllerProvider presentation value is watched. No security configuration or session data provider/repository is read on this page.

WRITE PATHS: SwitchListTile onChanged is empty for both biometric and two-factor rows. Change-password caller supplies () {}. No device credential, second-factor, password or backend mutation path. Active sessions row navigates to /sessions; session operations belong to that destination.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME only; no security setting/session subscription on this screen.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static loaded page only; switch values fixed; no loading/error/offline/unauthorized/empty state handling in screen. Session destination owns its states.

### SECURITY

Route gate from route matrix applies only to entry. No backend operation is invoked by this screen; the displayed fixed switch states provide no security control. Active-session target must be checked separately for its own route capability and backend scope.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE. CustomScrollView and sliver adapter with 20 horizontal padding; no breakpoint helper, LayoutBuilder, MediaQuery or adaptive scaffold.

### RTL / LTR

Uses t.shared keys for all labels/descriptions; localization resources include Arabic/English. ArrowLeft is non-directional. Layout uses cross-axis start and symmetric padding. No local Directionality override.

### LIGHT / DARK

Theme.of primaryColor, hintColor, cardColor, colorScheme; GlassScaffold branch and GlassContainer cards. Hardcoded Colors.white, Colors.black12 and fixed radii 16. No logo.

### TEST COVERAGE

No exact SecurityScreen action/widget test found. Widget NO; unit/repository N/A; route test NO identified; database test N/A; runtime E2E NO.

### CLASSIFICATION / MIGRATION MAPPING

Classification IMPROVE; migration mapping PROFILE_MORE + SHARED. Preserve active session entry; biometric/2FA toggles and password shortcut are currently inert.


## SCREEN: SHAR-052

Current name: Active Sessions
Arabic title: الجلسات النشطة
English title: Active Sessions
Title key: `shared.active_sessions`
Class: `SessionsScreen`
File: `lib/features/shared/presentation/screens/sessions_screen.dart`
Route: `/sessions`

DOMAIN: shared
PURPOSE: Lists authenticated user’s active session/device records with device, location, last-active date and current-session status; remote-session revoke control is rendered disabled.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Lists authenticated user’s active session/device records with device, location, last-active date and current-session status; remote-session revoke control is rendered disabled.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni, dorm_supervisor Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: Route declaration `/sessions` at `lib/core/router/routes/shared_routes.dart:16`; UI producers: `lib/features/shared/presentation/screens/security_screen.dart`. Route gate: profiles.self_edit. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /sessions from SecurityScreen View Active Sessions tile; route gate and any other producers in routes.json. Back via context.backToHorus.

### USER GOAL

Lists authenticated user’s active session/device records with device, location, last-active date and current-session status; remote-session revoke control is rendered disabled.

### VISIBLE STRUCTURE

Async loading/error early Scaffold → GlassScaffold/Scaffold → CustomScrollView → GlassSliverAppBar (back, Active Sessions title) → SliverList of session tiles. Tile contains current smartphone/other monitor icon, device name, location and locale-formatted medium date; non-current rows show disabled Logout TextButton.

### COMPONENT TREE

SessionsScreen
├── ConsumerWidget reads userSessionsProvider/styleControllerProvider
├── loading/error branches
└── GlassScaffold OR Scaffold → CustomScrollView
    ├── GlassSliverAppBar + back
    └── SliverPadding → SliverList → _buildSessionTile
        ├── device/current icon
        ├── device/location/date Texts
        └── disabled logout TextButton for non-current sessions

### DATA DISPLAYED

Device name or localized fallback, location or em dash, lastActive via MaterialLocalizations.formatMediumDate, isActive current session flag, icon type; no session IDs displayed.

### DATA SOURCES

SessionsScreen → userSessionsProvider → current auth user id → SharedRepository.getUserSessions(userId) → SELECT user_sessions scoped by user ID. Provider returns an empty list when signed out. The repository exposes revokeSession, but this screen does not call it.

WRITE PATHS: NONE from UI: non-current Logout TextButton has onPressed:null. SharedRepository.revokeSession exists independently; the visible control is disabled and no callsite is wired.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME only where app auth infrastructure is active.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static source content; no explicit async state unless stated in visible structure.

### SECURITY

BACKEND_AUTH_PARTIAL — SELECT is user-scoped by current uid; revokeSession backend method exists but UI has no invoking callback. RLS must be verified against local policy definitions.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: sliver list with fixed 20 horizontal padding; no adaptive breakpoint.

### RTL / LTR

Title/device/logout/error localized; location em dash fallback; date uses locale-aware MaterialLocalizations. ArrowLeft is non-directional.

### LIGHT / DARK

AppStyle chooses GlassScaffold; Theme.of colors, GlassContainer/classic card; hardcoded red logout color and black12 border.

### TEST COVERAGE

No exact SessionsScreen widget/action test found; userSessions repository test may cover query independently; disabled revoke has no screen action.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: PROFILE_MORE. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: SHAR-053

Current name: Support
Arabic title: يدعم
English title: Support
Title key: `shared.support`
Class: `SupportScreen`
File: `lib/features/shared/presentation/screens/support_screen.dart`
Route: `/support`

DOMAIN: shared
PURPOSE: Provides static support contact information and help options for Horus users.
PRIMARY USER: Authenticated user with route admission: professor, lecturer, teaching_assistant, registrar_officer and other granted roles. Task: Provides static support contact information and help options for Horus users.
SUPPORTED ROLES: professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, dorm_supervisor, security_officer Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: support.submit
ENTRY POINTS: Route declaration `/support` at `lib/core/router/routes/shared_routes.dart:35`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`, `lib/features/enrollment/presentation/screens/invoice_actions_widgets.dart`. Route gate: support.submit. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /support route per route matrix; back via context.backToHorus; contact controls are local/external intents only where explicitly wired.

### USER GOAL

Provides static support contact information and help options for Horus users.

### VISIBLE STRUCTURE

Scaffold/GlassScaffold → GlassSliverAppBar with back and Support title → scrollable content of contact/help cards built by inline section helpers, with phone/email/address and contact affordances; no provider read.

### COMPONENT TREE

SupportScreen
├── ConsumerWidget reads styleControllerProvider
├── GlassScaffold OR Scaffold
│   └── CustomScrollView
│       ├── GlassSliverAppBar + back
│       └── support contact/help sections
│           ├── contact cards
│           └── localized/hardcoded contact rows

### DATA DISPLAYED

Localized support title/category labels; hardcoded university help desk contact data, phone/email/address and operating/contact instructions as literal source strings.

### DATA SOURCES

Only styleControllerProvider; support copy/contact values are static source content.

WRITE PATHS: NONE — NOT APPLICABLE unless individual contact rows invoke an external launcher; source must be checked per action matrix.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME only where app auth infrastructure is active.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static source content; no explicit async state unless stated in visible structure.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE for static display; external contact launcher is not backend authorization.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: scrollable content and fixed card/padding; no explicit breakpoint.

### RTL / LTR

Some labels localized while contact values and any fixed contact copy remain hardcoded; arrowLeft non-directional.

### LIGHT / DARK

GlassScaffold/GlassContainer, Theme.of, hardcoded contact accent colors and radii; no backend imagery.

### TEST COVERAGE

No exact SupportScreen widget test identified.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: SHARED. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: SHAR-054

Current name: Please Wait...
Arabic title: انتظر من فضلك...
English title: Please Wait...
Title key: `shared.please_wait`
Class: `TransitionScreen`
File: `lib/features/shared/presentation/screens/transition_screen.dart`
Route: `/transition`

DOMAIN: shared
PURPOSE: Shows a short transition state, optionally runs a completion callback, then navigates to a supplied path or returns when refreshing a route.
PRIMARY USER: Public/signed-out user. Task: Shows a short transition state, optionally runs a completion callback, then navigates to a supplied path or returns when refreshing a route.
SUPPORTED ROLES: public Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/transition` at `lib/core/router/routes/onboarding_routes.dart:40`; UI producers: `lib/features/settings/presentation/screens/settings_screen_preferences.dart`, `lib/features/onboarding/presentation/screens/language_screen.dart`, `lib/features/onboarding/presentation/screens/style_screen.dart`, `lib/features/onboarding/presentation/screens/theme_screen.dart`. Route gate: none. state.extra: state.extra optional/fallback.
EXIT / NEXT DESTINATIONS: Callers pass nextPath, message, optional callback, newLocale/isRefresh in route extra. After one second, callback executes, then refresh back or go(nextPath). Missing/invalid payload guard is route-builder dependent.

### USER GOAL

Shows a short transition state, optionally runs a completion callback, then navigates to a supplied path or returns when refreshing a route.

### VISIBLE STRUCTURE

Scaffold → Stack(AnimatedMeshBackground, SafeArea) → centered Column with animated theme-aware logo, optional transition message/fallback brand text, progress/transition decoration. Timer fires after 1 second; no user control.

### COMPONENT TREE

TransitionScreen(nextPath,onComplete,message,newLocale,isRefresh)
└── _TransitionScreenState
    ├── initState → _startTimer(Timer 1000ms)
    ├── callback try/catch
    ├── context.backToHorus when isRefresh && canPop, else context.go(nextPath)
    └── Scaffold → Stack → AnimatedMeshBackground + SafeArea/Center/Column/logo/message

### DATA DISPLAYED

Theme-specific logo, optional message argument, default localized transition copy where supplied; no backend data.

### DATA SOURCES

Constructor state.extra values only; no provider/repository read. Timer lifecycle is local and canceled on dispose/restart in didUpdateWidget.

WRITE PATHS: onComplete callback supplied by caller may persist local locale preference; TransitionScreen itself performs no backend write.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME only where app auth infrastructure is active.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static source content; no explicit async state unless stated in visible structure.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE — local callback/navigation; caller-supplied callback authority is not independently server checked.

### RESPONSIVE BEHAVIOR

Centered SafeArea/Column with fixed 120×120 logo; no breakpoint/adaptive layout.

### RTL / LTR

Message is caller-provided, often hardcoded English; fallback uses generated localization if present. Logo direction-independent; no local RTL layout changes.

### LIGHT / DARK

Theme.of brightness selects Logo_dark/Logo_light; AnimatedMeshBackground and flutter_animate; hardcoded translucency/shadows.

### TEST COVERAGE

No rendered transition timing/animation test matched the test-source search; callers are tested only where named in the route matrix.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: SHARED. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: SHAR-055

Current name: Tutorials
Arabic title: دروس
English title: Tutorials
Title key: `shared.tutorials`
Class: `TutorialsScreen`
File: `lib/features/shared/presentation/screens/tutorials_screen.dart`
Route: `/tutorials`

DOMAIN: shared
PURPOSE: Presents static tutorial/help topics as cards for app use; source contains no tutorial content backend.
PRIMARY USER: Authenticated user with route admission: rector, dean, department_head, assistant_hod and other granted roles. Task: Presents static tutorial/help topics as cards for app use; source contains no tutorial content backend.
SUPPORTED ROLES: rector, dean, department_head, assistant_hod, academic_coordinator, professor, lecturer, teaching_assistant, registrar_officer, academic_advisor, librarian, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: Route declaration `/tutorials` at `lib/core/router/routes/shared_routes.dart:36`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`. Route gate: profiles.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry /tutorials route and callers in routes.json; back helper; inspect exact cards for any detail navigation (no provider or write).

### USER GOAL

Presents static tutorial/help topics as cards for app use; source contains no tutorial content backend.

### VISIBLE STRUCTURE

Scaffold/GlassScaffold → GlassSliverAppBar(back, Tutorials title) → scrollable SliverList of tutorial cards with topic icon, title, description and trailing affordance; each card structure is built by helper.

### COMPONENT TREE

TutorialsScreen
├── ConsumerWidget reads styleControllerProvider
└── GlassScaffold OR Scaffold → CustomScrollView
    ├── GlassSliverAppBar + back
    └── SliverList → Padding → tutorial card helper × N

### DATA DISPLAYED

Localized tutorial screen title; in-file tutorial titles/descriptions/category/icon values; trailing affordance. No progress/completion state backed by storage.

### DATA SOURCES

Only styleControllerProvider; tutorial catalog is static in screen source.

WRITE PATHS: NONE — NOT APPLICABLE.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME only where app auth infrastructure is active.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Static source content; no explicit async state unless stated in visible structure.

### SECURITY

BACKEND_AUTH_NOT_APPLICABLE — static learning content.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE: scrollable cards, fixed margins, no adaptive breakpoints.

### RTL / LTR

Tutorial labels use localization where keyed; some tutorial content is hardcoded English; back arrow non-directional.

### LIGHT / DARK

Theme/style provider, GlassScaffold/GlassContainer, Theme.of plus hardcoded icon/accent colors; no external assets.

### TEST COVERAGE

No exact TutorialsScreen widget/action test located.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: SHARED. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: SPLA-056

Current name: HORUS
Arabic title: HORUS (brand mark, no Arabic title)
English title: HORUS
Title key: `hardcoded brand text`
Class: `SplashScreen`
File: `lib/features/splash/presentation/screens/splash_screen.dart`
Route: `/splash`

DOMAIN: splash
PURPOSE: Displays the Horus splash animation while authentication initializes, then routes authenticated users to resolveInitialDestination or signed-out users to welcome.
PRIMARY USER: Public/signed-out user. Task: Displays the Horus splash animation while authentication initializes, then routes authenticated users to resolveInitialDestination or signed-out users to welcome.
SUPPORTED ROLES: public Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/splash` at `lib/core/router/routes/onboarding_routes.dart:33`; UI producers: `lib/core/router/app_router.dart:37 (initialLocation)`. Route gate: none. state.extra: none.
EXIT / NEXT DESTINATIONS: Launch route `/splash`; after timer and auth is not loading, authenticated route resolves from role/capabilities, otherwise `/welcome`.

### ENTRY / EXIT NAVIGATION

InitialLocation `/splash`; public route. On resolved identity: signed-out `/welcome`; authenticated ready `resolveInitialDestination`; failed/no-role identity `/access-pending`.

### USER GOAL

Displays the Horus splash animation while authentication initializes, then routes authenticated users to resolveInitialDestination or signed-out users to welcome.

### VISIBLE STRUCTURE

Scaffold → Stack(AnimatedMeshBackground, SafeArea Center Column) → animated 180px theme-specific Logo_dark/Logo_light image in shadowed circle → Horus wordmark/tagline and animated loading/brand elements; no user controls.

### COMPONENT TREE

SplashScreen → initState 3500ms timer sets animation finished → ref.listen(authControllerProvider) → _continueWhenReady → resolveInitialDestination(auth) or /welcome; AnimatedMeshBackground and assets.

### DATA DISPLAYED

Horus logo variant based on Theme brightness, brand name/tagline, progress/loading indicator and auth loading indirectly.

### DATA SOURCES

Reads authControllerProvider state only; auth bootstrap and role/profile/permission data path is owned by AuthController. No splash-specific backend call.

WRITE PATHS: See source trace: Auth provider/local runtime state; indirect backend work only from AuthController bootstrap (AUTH-020 trace); no splash data mutation.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_PARTIAL — authenticated read authorization follows the provider/repository operation noted above; exact policies are in the data/security matrix.

### RESPONSIVE BEHAVIOR

Center Column with fixed 180×180 image and SafeArea; no adaptive breakpoints.

### RTL / LTR

Brand copy largely hardcoded; logo variant dark/light; no language-sensitive title observed.

### LIGHT / DARK

Theme.of brightness/primary, dark/light logo assets; AnimatedMeshBackground, flutter_animate; fixed sizes/colors.

### TEST COVERAGE

No exact Splash widget/timing/route test identified; auth startup tests cover resolver separately, not rendered runtime.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: SYSTEM. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.


## SCREEN: STUD-057

Current name: Smart Digital ID
Arabic title: الهوية الرقمية الذكية
English title: Smart Digital ID
Title key: `students.smart_digital_id`
Class: `DigitalIDScreen`
File: `lib/features/students/presentation/screens/digital_id_screen.dart`
Route: `/digital-id`

DOMAIN: students
PURPOSE: Displays an interactive student identity card populated from authenticated profile, GPA summary, college and department, with local preview selectors for card college/department, flip animation, and a share-options sheet.
PRIMARY USER: Authenticated user with route admission: freshman, regular_student, student, class_representative. Task: Displays an interactive student identity card populated from authenticated profile, GPA summary, college and department, with local preview selectors for card college/department, flip animation, and a share-options sheet.
SUPPORTED ROLES: freshman, regular_student, student, class_representative Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: courses.enroll
ENTRY POINTS: Route declaration `/digital-id` at `lib/core/router/routes/home_routes.dart:21`; UI producers: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`, `lib/features/students/presentation/screens/student_dashboard_id_section.dart`. Route gate: courses.enroll. state.extra: state.extra optional/fallback.
EXIT / NEXT DESTINATIONS: Entry /digital-id from Student Dashboard ID card with extra {name,id,college,specialization,gpa,level}; also route producers listed in routes.json. Back uses context.backToHorus. Share opens local modal; options have no destination/action.

### USER GOAL

Displays an interactive student identity card populated from authenticated profile, GPA summary, college and department, with local preview selectors for card college/department, flip animation, and a share-options sheet.

### VISIBLE STRUCTURE

GlassScaffold/Scaffold with dark identity-card canvas; Stack overlays back button and share button; large _Interactive3DCard uses _FrontCard and _BackCard; source includes college horizontal selector and department selector with animated selected borders; bottom card hint/status/identity details. Share button opens sheet titled Share Identity with Download, Copy and Send icon-label options that are plain _ShareOption widgets without tap handlers.

### COMPONENT TREE

DigitalIDScreen
├── _DigitalIDScreenState (_identityData + local college/department overrides)
├── GlassScaffold OR Scaffold
│   └── Stack / scrollable identity layout
│       ├── back IconButton
│       ├── share IconButton → _showShareDialog
│       ├── _Interactive3DCard
│       │   ├── _FrontCard
│       │   └── _BackCard
│       ├── _buildThemeSelector
│       │   ├── horizontal college ListView
│       │   └── _buildDepartmentSelector → horizontal department ListView
│       └── identity/access/status content
└── _showShareDialog → GlassContainer + three _ShareOption display-only children

### DATA DISPLAYED

Profile fullNameAr/fullName by locale; studentId; college nameAr/nameEn; department nameAr/nameEn; GPA formatted to two decimals or em dash; level hardcoded em dash; selected preview college/department; card theme colors/pattern/icon; front/back identity fields from card parts (name, student ID, college, specialization, GPA and status/access-log labels as actual fields in card part); share sheet Download/Copy/Send labels. Dashboard passes extra with placeholders for GPA and level, but screen derives GPA from academicSummaryProvider and level remains “—”.

### DATA SOURCES

DigitalIDScreen._identityData → authControllerProvider profile → academicSummaryProvider (AcademicRepository grades summary); legacyCollegeProvider(collegeId) and legacyCollegeDepartmentsProvider(collegeId) → InstitutionalRepository legacy college/departments query path. Widget studentData extra is not the authority for computed profile/college/GPA fields; screen derives current identity. DigitalIDThemeRepository.getTheme is static theme configuration, no backend read.

WRITE PATHS: NONE — NOT APPLICABLE for backend. College/department selectors modify _overrideCollegeId/_overrideSpecId only in local screen state and affect card preview; no profile mutation. Share button only opens modal; Download/Copy/Send children have no handlers and perform no action.

### REALTIME

FEATURE_DATA_REALTIME: NONE. Global authorization refresh only. GPA/profile/institution data are provider reads, not live subscriptions from this screen.

### FORMS

NONE — NOT APPLICABLE. Selectors are transient preview controls, not profile-edit form fields.

### SCREEN STATES

Provider-backed profile/college/department/GPA values with em-dash/empty-list fallbacks; front/back card flip; pan tilt/reset; selected college/department preview; share sheet. No explicit loading/error UI for these provider values; absent values fall back silently. No offline state.

### SECURITY

Route admission from route matrix; screen read access comes from authenticated AuthController/profile and corresponding provider repository scopes. No mutation/RPC/storage action from this screen. Backend authorization for reads is enforced in respective repository/RLS; no extra permission is enforced by card UI beyond route admission.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE. Horizontal college/department ListViews, card sizes and custom 3D layout use fixed dimensions; no breakpoint or adaptive scaffold evidence. Tablet/desktop runtime not certified.

### RTL / LTR

Uses t.students keys plus profile/college/department Arabic and English fields. Arabic selects GoogleFonts.tajawal; English uses Outfit. Text content has locale-specific branches. ArrowLeft and share icons are fixed direction-neutral glyphs; no Directionality override. Share sheet labels localized.

### LIGHT / DARK

Theme selection based on college/specialization via DigitalIDThemeRepository static configuration; GlassScaffold/GlassContainer; numerous hardcoded card palette/pattern colors, image/decoration gradients and animation values. No logo variant evidence. Dark identity-card styling remains fixed regardless app theme in several parts.

### TEST COVERAGE

`test/features/auth/startup_identity_test.dart` references DigitalIDScreen/startup identity but is not an end-to-end test of share or selector actions. Widget/action exact coverage NO; provider unit tests may cover AcademicRepository separately; route test identified only if route test exists; runtime E2E NO.

### CLASSIFICATION / MIGRATION MAPPING

Classification STANDARDIZE; mapping PROFILE_MORE. Preserve student identity fields, GPA/college/department display, local card preview selectors and card back details. Sharing affordances are currently nonfunctional.


## SCREEN: STUD-058

Current name: Student Dashboard
Arabic title: لوحة تحكم الطالب
English title: Student Dashboard
Title key: `students.dashboard_title`
Class: `DashboardScreen`
File: `lib/features/students/presentation/screens/student_dashboard_screen.dart`
Route: `/dashboard`

DOMAIN: students
PURPOSE: Student-oriented dashboard that summarizes identity/academic context and groups permission-aware shortcut tiles for transcript/progress/action plan/grades, courses, digital ID, schedule, attendance/exams, registration, invoices and payment.
PRIMARY USER: Authenticated user with route admission: professor, lecturer, academic_advisor, freshman and other granted roles. Task: Student-oriented dashboard that summarizes identity/academic context and groups permission-aware shortcut tiles for transcript/progress/action plan/grades, courses, digital ID, schedule, attendance/exams, registration, invoices and payment.
SUPPORTED ROLES: professor, lecturer, academic_advisor, freshman, regular_student, student, class_representative, alumni Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: grades.manage, grades.read, students.progress.read
ENTRY POINTS: Route declaration `/dashboard` at `lib/core/router/routes/home_routes.dart:16`; UI producers: `lib/features/students/presentation/screens/student_dashboard_screen.dart`, `lib/features/home/presentation/screens/home_screen.dart`. Route gate: grades.read OR grades.manage OR students.progress.read. state.extra: none.
EXIT / NEXT DESTINATIONS: Root/dashboard route through current app shell/startup resolution. Child routes: /transcript, /progress, /action-plan, /subject-result, /digital-id (extra required by this caller but destination has defaults), /schedule, /attendance, /exam-schedule, /registration, /invoices, /payment. Locked controls show SnackBar rather than route. Exact callsites and route payloads in routes.json.

### USER GOAL

Student-oriented dashboard that summarizes identity/academic context and groups permission-aware shortcut tiles for transcript/progress/action plan/grades, courses, digital ID, schedule, attendance/exams, registration, invoices and payment.

### VISIBLE STRUCTURE

DashboardScreen ConsumerWidget reads auth/profile, style, semester/academic and college providers. Glass dashboard scaffold with scrollable header/welcome identity, term/status and academic summary cards; digital ID card; academic shortcuts; course/service action sections; registration/finance shortcut groups. Child parts: student_dashboard_academic_sections.dart, student_dashboard_action_sections.dart, student_dashboard_id_section.dart, student_dashboard_list_sections.dart. Square/grid/horizontal shortcut builders visually lock denied items and show an access-denied SnackBar; allowed callers navigate to specific routes. Digital ID card pushes /digital-id with explicit extra payload.

### COMPONENT TREE

DashboardScreen
├── ConsumerWidget.build (auth/style/academic/current-term/college provider reads)
├── GlassScaffold or Scaffold (as source chooses)
│   └── CustomScrollView / Column sections
│       ├── welcome/profile/semester header
│       ├── academic summary section (student_dashboard_academic_sections.dart)
│       ├── _buildDigitalIDCard (student_dashboard_id_section.dart)
│       ├── _buildSquareItem / shortcut cards (student_dashboard_action_sections.dart)
│       ├── _buildGridItem (student_dashboard_list_sections.dart)
│       └── _buildHorizontalItem (student_dashboard_list_sections.dart)
└── route callbacks: transcript, progress, action-plan, subject-result, digital-id, schedule, attendance, exam-schedule, registration, invoices, payment

### DATA DISPLAYED

Auth profile full name/student ID/college/department where populated; current semester name/status; academic summary GPA, earned/registered credits and progress values explicitly sourced from provider; college-specific Digital ID theme; shortcut labels/icons for transcript, progress, action plan, subject results, Digital ID, schedule, attendance, exam schedule, registration, invoices, payment; lock glyphs for denied shortcuts. Verify every metric in academic part; no synthetic KPI inferred.

### DATA SOURCES

DashboardScreen → authControllerProvider; academicSummaryProvider → AcademicRepository summary/grades query; current semester/academic providers → AcademicRepository; legacyCollegeProvider(collegeId) → InstitutionalRepository; DigitalIDThemeRepository.getTheme static configuration. Each shortcut tile itself performs only permission predicate/route callback; destination screen owns its data path.

WRITE PATHS: NONE — NOT APPLICABLE on dashboard. Tapping an allowed shortcut pushes destination route. Locked shortcut shows local SnackBar. Digital ID route passes auth profile values plus literal gpa/level placeholders (destination computes GPA itself).

### REALTIME

FEATURE_DATA_REALTIME: NONE in dashboard widget tree; provider reads are snapshot/future-backed. GLOBAL_AUTH_REALTIME may refresh auth/role permissions shared across active app.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Auth/profile fallback labels; asynchronous provider values read using .value (temporarily null until available); permission-locked/unlocked shortcuts; displayed summary may show fallback/empty values. No explicit page-level loading/error/offline shell for the watched async values was established in this source block.

### SECURITY

Dashboard shortcut visibility checks AuthState.hasPermission(permission) client-side and can show a lock message. Route guard separately admits destination capabilities; backend authorization remains at each destination’s RLS/RPC and is not proven by dashboard visibility. No backend mutation/read initiated by shortcut handler itself.

### RESPONSIVE BEHAVIOR

Source uses fixed 100px square shortcut width and fixed 260px ID card; grid/list wrappers in parts use explicit item geometry. Classify FIXED_LAYOUT unless a parent adaptive shell wraps this destination; no responsive breakpoint is implemented within DashboardScreen/parts.

### RTL / LTR

Uses t.students/extracted localized title, welcome, dashboard shortcut strings; auth profile locale name where supplied. Some labels/placeholder values are literal em dash. Cards use crossAxisAlignment.start and fixed directional placement; right-position decorative icon in horizontal card may remain physically right in RTL. No local Directionality override.

### LIGHT / DARK

Theme.of for surface/text; style provider chooses glass presentation; uses GlassContainer and DigitalIDThemeRepository. Many hardcoded Colors.white/accent/opacity values, fixed card radii and GoogleFonts. Entrance animations in source. No dashboard logo variant evidence.

### TEST COVERAGE

`test/features/home/schedule_builder_navigation_test.dart` references dashboard-to-schedule navigation path; this is route/callsite coverage, not dashboard E2E for all shortcuts. Widget: PARTIAL; route: PARTIAL for tested schedule path; unit: provider tests only, if exact files mapped; DB: destination-specific; runtime E2E NO.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: COURSES + UNIVERSITY + PROFILE_MORE. Dashboard function-level actions and required data/permissions are preserved in `UI_A0_DASHBOARD_LEGACY_INVENTORY.md`; no dashboard function is removed or migrated in UI-A0C.


## SCREEN: WELC-059

Current name: Welcome to the Smart University
Arabic title: مرحبا بكم في الجامعة الذكية
English title: Welcome to the Smart University
Title key: `welcome.welcome_to_the_smart_universit`
Class: `WelcomeScreen`
File: `lib/features/welcome/presentation/screens/welcome_screen.dart`
Route: `/; /welcome`

DOMAIN: welcome
PURPOSE: Introduces Horus to signed-out users and offers entry into onboarding or login.
PRIMARY USER: No current route-granted user; reusable/unrouted class.. Task: Introduces Horus to signed-out users and offers entry into onboarding or login.
SUPPORTED ROLES: NONE — no route role grant / route is unrouted. Route admission only; backend permission and data scope are separately traced.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: Route declaration `/` at `lib/core/router/routes/onboarding_routes.dart:38`; UI producers: `lib/features/messaging/presentation/screens/conversation_list_screen.dart`, `lib/features/messaging/presentation/screens/conversation_thread_screen.dart`, `lib/features/welcome/presentation/screens/welcome_screen.dart`, `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`, `lib/features/students/presentation/screens/digital_id_screen.dart`, `lib/features/students/presentation/screens/student_dashboard_id_section.dart`, `lib/features/students/presentation/screens/student_dashboard_screen.dart`, `lib/features/students/presentation/screens/digital_id_card_interaction.dart`, `lib/features/splash/presentation/screens/splash_screen.dart`, `lib/features/shared/presentation/screens/forums_screen.dart`, `lib/features/shared/presentation/screens/notifications_screen.dart`, `lib/features/shared/presentation/screens/security_screen.dart`, `lib/features/shared/presentation/screens/sessions_screen.dart`, `lib/features/shared/presentation/screens/support_screen.dart`, `lib/features/shared/presentation/screens/transition_screen.dart`, `lib/features/shared/presentation/screens/tutorials_screen.dart`, `lib/features/shared/presentation/screens/placeholder_screen.dart`, `lib/features/settings/presentation/screens/about_screen.dart`, `lib/features/settings/presentation/screens/change_password_screen.dart`, `lib/features/settings/presentation/screens/privacy_policy_screen.dart`, `lib/features/settings/presentation/screens/profile_editing_sections.dart`, `lib/features/settings/presentation/screens/profile_screen.dart`, `lib/features/settings/presentation/screens/settings_screen.dart`, `lib/features/settings/presentation/screens/settings_screen_items.dart`, `lib/features/settings/presentation/screens/settings_screen_preferences.dart`, `lib/features/settings/presentation/screens/settings_screen_sections.dart`, `lib/features/onboarding/presentation/screens/academic_staff_screen.dart`, `lib/features/onboarding/presentation/screens/college_departments_screen.dart`, `lib/features/onboarding/presentation/screens/college_details_screen.dart`, `lib/features/onboarding/presentation/screens/college_details_sections.dart`, `lib/features/onboarding/presentation/screens/colleges_screen.dart`, `lib/features/onboarding/presentation/screens/department_detail_screen.dart`, `lib/features/onboarding/presentation/screens/staff_rating_detail_screen.dart`, `lib/features/onboarding/presentation/screens/submit_rating_screen.dart`, `lib/features/onboarding/presentation/screens/language_screen.dart`, `lib/features/onboarding/presentation/screens/style_screen.dart`, `lib/features/onboarding/presentation/screens/theme_screen.dart`, `lib/features/home/presentation/screens/control_dashboard_screen.dart`, `lib/features/home/presentation/screens/home_screen.dart`, `lib/features/feed/presentation/screens/create_post_author_widgets.dart`, `lib/features/feed/presentation/screens/create_post_content_widgets.dart`, `lib/features/feed/presentation/screens/create_post_screen.dart`, `lib/features/feed/presentation/screens/feed_comment_widgets.dart`, `lib/features/feed/presentation/screens/feed_comments.dart`, `lib/features/feed/presentation/screens/feed_post_card.dart`, `lib/features/feed/presentation/screens/feed_post_options.dart`, `lib/features/feed/presentation/screens/feed_screen.dart`, `lib/features/enrollment/presentation/screens/advisor_approval_screen.dart`, `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart`, `lib/features/enrollment/presentation/screens/invoice_actions_widgets.dart`, `lib/features/enrollment/presentation/screens/invoice_summary_widgets.dart`, `lib/features/enrollment/presentation/screens/invoices_screen.dart`, `lib/features/enrollment/presentation/screens/payment_screen.dart`, `lib/features/enrollment/presentation/screens/registration_screen.dart`, `lib/features/colleges/presentation/screens/college_portal_overview.dart`, `lib/features/colleges/presentation/screens/college_portal_screen.dart`, `lib/features/auth/presentation/screens/access_pending_screen.dart`, `lib/features/auth/presentation/screens/forgot_password_screen.dart`, `lib/features/auth/presentation/screens/guest_registration_screen.dart`, `lib/features/auth/presentation/screens/login_screen.dart`, `lib/features/academic/presentation/screens/academic_progress_screen.dart`, `lib/features/academic/presentation/screens/action_plan_screen.dart`, `lib/features/academic/presentation/screens/attendance_screen.dart`, `lib/features/academic/presentation/screens/courses_screen.dart`, `lib/features/academic/presentation/screens/daily_schedule_screen.dart`, `lib/features/academic/presentation/screens/exam_schedule_screen.dart`, `lib/features/academic/presentation/screens/grades_screen.dart`, `lib/features/academic/presentation/screens/manage_groups_screen.dart`, `lib/features/academic/presentation/screens/manage_tas_screen.dart`, `lib/features/academic/presentation/screens/professor_chat_screen.dart`, `lib/features/academic/presentation/screens/professor_dashboard_actions.dart`, `lib/features/academic/presentation/screens/professor_dashboard_management.dart`, `lib/features/academic/presentation/screens/professor_dashboard_screen.dart`, `lib/features/academic/presentation/screens/professor_profile_screen.dart`, `lib/features/academic/presentation/screens/specialization_projects_screen.dart`, `lib/features/academic/presentation/screens/subject_results_screen.dart`, `lib/features/academic/presentation/screens/transcript_screen.dart`, `lib/features/academic/presentation/screens/subject_analytical_layout.dart`, `lib/features/academic/presentation/screens/subject_immersive_layout.dart`, `lib/features/academic/presentation/screens/subject_minimal_layout.dart`, `lib/features/academic/presentation/screens/subject_result_components.dart`, `lib/features/academic/presentation/screens/schedule_builder_screen.dart`. Route gate: none. state.extra: none.
EXIT / NEXT DESTINATIONS: Entry from Splash signed-out redirect; Get Started goes /language-selection; account button pushes /login.

### ENTRY / EXIT NAVIGATION

Both `/` and `/welcome` route to this same class. App auth redirect sends signed-out users to `/welcome`. Exit routes `/language-selection` and `/login`.

### USER GOAL

Introduces Horus to signed-out users and offers entry into onboarding or login.

### VISIBLE STRUCTURE

Scaffold → Stack(AnimatedMeshBackground, SafeArea) → padded Column with flexible spacers → animated logo centerpiece → localized hero title/subtitle → animated Get Started gradient button → “I already have an account” TextButton.

### COMPONENT TREE

WelcomeScreen → _buildLogoCenterpiece → _buildHeroText → _buildActionButtons; Get Started go(/language-selection); account button push(/login).

### DATA DISPLAYED

Theme-specific Horus logo; localized Student Portal title, welcome subtitle, Get Started and I already have an account labels.

### DATA SOURCES

No provider/backend data; theme only.

WRITE PATHS: See source trace: NONE — no data read/write/realtime.

### REALTIME

FEATURE_DATA_REALTIME: NONE. GLOBAL_AUTH_REALTIME is separate app-wide auth refresh only.

### FORMS

NONE — NOT APPLICABLE.

### SCREEN STATES

Loading/loaded/empty/error states are listed in visible structure; other state changes are local selection/navigation only. No offline or realtime state.

### SECURITY

BACKEND_AUTH_PARTIAL — authenticated read authorization follows the provider/repository operation noted above; exact policies are in the data/security matrix.

### RESPONSIVE BEHAVIOR

Centered responsive flex spacers; fixed 180×180 image, 24 horizontal padding and full-width CTA; no breakpoints.

### RTL / LTR

Welcome keys localized Arabic/English; fixed arrowRight glyph; no local Directionality override.

### LIGHT / DARK

Theme brightness/primary colors; dark/light logo assets, animated mesh background, gradient CTA and flutter_animate logo/button.

### TEST COVERAGE

No exact Welcome widget test identified; route target tests separate.

### CLASSIFICATION / MIGRATION MAPPING

MIGRATION_MAPPING: AUTH. Preserve current purpose and existing route behavior; no redesign or domain migration is implemented in UI-A0C.
