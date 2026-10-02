# UI-A0B Forensic Screen Detail Catalog

Audit baseline: UI-A0 commit `772ac73b5d09ff6187fdc06b99278ff04099c9ba`; starting HEAD `67d249885a2976d9a127ca4b3d0a78a25b213701`, branch `feat/s1-student-registration`.

Source evidence includes each screen and declared part files, localization references, provider identifiers, layout constructors and route callsite extraction. This is not runtime certification. An unresolved edge remains UNKNOWN; route capability is not backend permission proof.

## SCREEN: ACAD-001

Current name: Academic Progress
Arabic title: التقدم الأكاديمي
English title: Academic Progress
Title key: `academic.academic_progress`
Class: `AcademicProgressScreen`
File: `lib/features/academic/presentation/screens/academic_progress_screen.dart`
Route: `/progress`

DOMAIN: academic
PURPOSE: Presents the student’s completed, remaining, major, elective, and university requirement progress, with completion statistics.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: grades.read, students.progress.read
ENTRY POINTS: `/progress`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Presents the student’s completed, remaining, major, elective, and university requirement progress, with completion statistics.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Stack → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`AcademicProgressScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `title`.
Localized labels/helper/status strings found (8): `academic.academic_progress`: 'Academic Progress' / 'التقدم الأكاديمي'; `academic.completed`: 'Completed' / 'مكتمل'; `academic.electives`: 'Electives' / 'الاختيارية'; `academic.error`: 'Error' / 'خطأ'; `academic.faculty_requirements`: 'Faculty Requirements' / 'متطلبات الكلية'; `academic.major_requirements`: 'Major Requirements' / 'المتطلبات الرئيسية'; `academic.remaining`: 'Remaining' / 'متبقي'; `academic.university_requirements`: 'University Requirements' / 'متطلبات الجامعة'

### DATA SOURCES

Screen provider/controller references: `academicSummaryProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: grades.read, students.progress.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.purpleAccent, Colors.transparent, Colors.white; Theme.of reads 10; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.academic_progress`, `academic.completed`, `academic.electives`, `academic.error`, `academic.faculty_requirements`, `academic.major_requirements`, `academic.remaining`, `academic.university_requirements`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 10; source color expressions: Colors.black, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.purpleAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: academicSummaryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-002

Current name: Degree Action Plan
Arabic title: خطة عمل الدرجة
English title: Degree Action Plan
Title key: `academic.action_plan`
Class: `ActionPlanScreen`
File: `lib/features/academic/presentation/screens/action_plan_screen.dart`
Route: `/action-plan`

DOMAIN: academic
PURPOSE: Shows a student a degree action plan organized as foundational skills and planned/completed requirements, including overall completion progress.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: grades.read
ENTRY POINTS: `/action-plan`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows a student a degree action plan organized as foundational skills and planned/completed requirements, including overall completion progress.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row → Stack.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`ActionPlanScreen`
├── `_TimelineItem`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `ActionPlanStatus.enrolled`, `item.status`, `name`, `status`, `studentId`, `title`.
Localized labels/helper/status strings found (5): `academic.action_plan`: 'Degree Action Plan' / 'خطة عمل الدرجة'; `academic.error`: 'Error' / 'خطأ'; `academic.foundational_skills`: 'Foundational Skills' / 'المهارات التأسيسية'; `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'; `academic.overall_progress`: 'Overall Progress' / 'التقدم الشامل'

### DATA SOURCES

Screen provider/controller references: `FutureProvider`, `academicRepositoryProvider`, `actionPlanProvider`, `authControllerProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/models/academic_records.dart`, `features/academic/data/repositories/academic_repository.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`, `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: grades.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF10B981), Color(0xFF6366F1), Colors.black, Colors.transparent, Colors.white; Theme.of reads 0; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.action_plan`, `academic.error`, `academic.foundational_skills`, `academic.no_data`, `academic.overall_progress`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Color(0xFF10B981), Color(0xFF6366F1), Colors.black, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: FutureProvider, academicRepositoryProvider, actionPlanProvider, authControllerProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-003

Current name: Attendance Statistics
Arabic title: إحصائيات الحضور
English title: Attendance Statistics
Title key: `attendance.title`
Class: `AttendanceScreen`
File: `lib/features/academic/presentation/screens/attendance_screen.dart`
Route: `/attendance`

DOMAIN: academic
PURPOSE: Summarizes attendance by course and attendance record, including present, late, absent totals, attendance ratios, and a paged record view.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: attendance.manage, attendance.read
ENTRY POINTS: `/attendance`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Summarizes attendance by course and attendance record, including present, late, absent totals, attendance ratios, and a paged record view.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row → Stack.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`AttendanceScreen`
├── `_AttendanceGauge`
├── `_AttendanceCourseCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `code`, `r.status`, `record.status`, `t.attendance`, `title`.
Localized labels/helper/status strings found (7): `academic.error`: 'Error' / 'خطأ'; `academic.overall_attendance`: 'Overall Attendance' / 'الحضور الشامل'; `academic.ratio`: 'Ratio' / 'نسبة'; `attendance.absent`: 'Absent' / 'غائب'; `attendance.late`: 'Late' / 'متأخر'; `attendance.present`: 'Present' / 'حاضر'; `attendance.title`: 'Attendance Statistics' / 'إحصائيات الحضور'

### DATA SOURCES

Screen provider/controller references: `studentAttendanceProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/models/academic_records.dart`, `features/academic/presentation/providers/student_attendance_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: attendance.manage, attendance.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF6366F1), Colors.greenAccent, Colors.orangeAccent, Colors.redAccent, Colors.transparent, Colors.white; Theme.of reads 0; animations CustomPainter; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `academic.overall_attendance`, `academic.ratio`, `attendance.absent`, `attendance.late`, `attendance.present`, `attendance.title`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Color(0xFF6366F1), Colors.greenAccent, Colors.orangeAccent, Colors.redAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: studentAttendanceProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-004

Current name: Courses
Arabic title: الدورات
English title: Courses
Title key: `academic.courses`
Class: `CoursesScreen`
File: `lib/features/academic/presentation/screens/courses_screen.dart`
Route: `/courses`

DOMAIN: academic
PURPOSE: Shows the course catalog and the signed-in student’s enrolled courses, with course and credit information.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: courses.enroll, courses.manage
ENTRY POINTS: `/courses`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows the course catalog and the signed-in student’s enrolled courses, with course and credit information.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: NestedScrollView → GlassSliverAppBar → TabBar → TabBarView → AppBar → ListView → Column → Row.
App bar: AppBar(, GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`CoursesScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `academic.credits`, `academic.enrolled`, `content`, `course.code`, `course.credits`, `course.name`, `credits`, `name`, `studentId`, `title`.
Localized labels/helper/status strings found (6): `academic.available`: 'Available' / 'متاح'; `academic.courses`: 'Courses' / 'الدورات'; `academic.credits`: 'Credits' / 'الاعتمادات'; `academic.enrolled`: 'Enrolled' / 'مسجل'; `academic.error`: 'Error' / 'خطأ'; `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `courseCatalogProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/presentation/providers/course_catalog_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`, `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: courses.enroll, courses.manage. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(, GlassSliverAppBar(; literal colors Colors.black, Colors.transparent, Colors.white; Theme.of reads 16; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.available`, `academic.courses`, `academic.credits`, `academic.enrolled`, `academic.error`, `academic.no_data`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 16; source color expressions: Colors.black, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, courseCatalogProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-005

Current name: Daily Schedule
Arabic title: الجدول اليومي
English title: Daily Schedule
Title key: `schedule.daily_title`
Class: `DailyScheduleScreen`
File: `lib/features/academic/presentation/screens/daily_schedule_screen.dart`
Route: `/schedule`

DOMAIN: academic
PURPOSE: Shows the signed-in student’s scheduled classes by day and offers navigation to the schedule builder.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: schedules.manage, schedule.read
ENTRY POINTS: `/schedule`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows the signed-in student’s scheduled classes by day and offers navigation to the schedule builder.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → SingleChildScrollView → Row → Column.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`DailyScheduleScreen`
├── `_ScheduleItem`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `day.name`, `slot.endTime`, `slot.room`, `slot.startTime`, `title`.
Localized labels/helper/status strings found (7): `academic.completed_1`: 'Completed' / 'مكتمل'; `academic.error`: 'Error' / 'خطأ'; `academic.lecture`: 'Lecture' / 'محاضرة'; `academic.live`: 'Live' / 'يعيش'; `academic.section`: 'Section' / 'قسم'; `schedule.daily_title`: 'Daily Schedule' / 'الجدول اليومي'; `schedule.no_lectures`: 'No lectures today' / 'لا توجد محاضرات اليوم'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `studentScheduleProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/models/academic_records.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: schedules.manage, schedule.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF10B981), Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFF59E0B), Colors.blueGrey, Colors.transparent, Colors.white; Theme.of reads 0; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.completed_1`, `academic.error`, `academic.lecture`, `academic.live`, `academic.section`, `schedule.daily_title`, `schedule.no_lectures`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Color(0xFF10B981), Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFF59E0B), Colors.blueGrey, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, studentScheduleProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-006

Current name: Exam Schedule
Arabic title: جدول الامتحانات
English title: Exam Schedule
Title key: `academic.exam_schedule`
Class: `ExamScheduleScreen`
File: `lib/features/academic/presentation/screens/exam_schedule_screen.dart`
Route: `/exam-schedule`

DOMAIN: academic
PURPOSE: Shows scheduled examinations for the current semester, lets the user select a date, and presents the next-exam countdown and exam details.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: schedules.manage, schedule.read
ENTRY POINTS: `/exam-schedule`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows scheduled examinations for the current semester, lets the user select a date, and presents the next-exam countdown and exam details.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → SingleChildScrollView → Row.
App bar: GlassSliverAppBar(.
Companion parts: `lib/features/academic/presentation/screens/exam_date_scroller.dart`, `lib/features/academic/presentation/screens/exam_countdown.dart`, `lib/features/academic/presentation/screens/exam_card.dart`.

### COMPONENT TREE

`ExamScheduleScreen`
├── `_DateScroller`
├── `_ExamCountdown`
├── `_ExamCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `date`, `e.room`, `room`, `semester`, `semester.code`, `title`.
Localized labels/helper/status strings found (11): `academic.add_to_calendar`: 'Add to Calendar' / 'أضف إلى التقويم'; `academic.all`: 'All' / 'الجميع'; `academic.artificial_intelligence`: 'Artificial Intelligence' / 'الذكاء الاصطناعي'; `academic.d_mmmm`: 'd MMMM' / 'د ط ط ط ط'; `academic.days`: 'Days' / 'أيام'; `academic.exam_schedule`: 'Exam Schedule' / 'جدول الامتحانات'; `academic.hours`: 'Hours' / 'ساعات'; `academic.mins`: 'Mins' / 'دقيقة'; `academic.next_exam_in`: 'Next Exam In' / 'الامتحان القادم في'; `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'; `academic.no_exams_on_this_day`: 'No Exams on This Day' / 'لا يوجد امتحانات في هذا اليوم'

### DATA SOURCES

Screen provider/controller references: `FutureProvider`, `academicRepositoryProvider`, `currentSemesterProvider`, `examScheduleProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/models/academic_records.dart`, `features/academic/data/repositories/academic_repository.dart`, `features/academic/presentation/providers/semester_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: schedules.manage, schedule.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF10B981), Color(0xFF6366F1), Color(0xFFEC4899), Color(0xFFF59E0B), Colors.red, Colors.transparent, Colors.white; Theme.of reads 0; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.add_to_calendar`, `academic.all`, `academic.artificial_intelligence`, `academic.d_mmmm`, `academic.days`, `academic.exam_schedule`, `academic.hours`, `academic.mins`, `academic.next_exam_in`, `academic.no_data`, `academic.no_exams_on_this_day`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Color(0xFF10B981), Color(0xFF6366F1), Color(0xFFEC4899), Color(0xFFF59E0B), Colors.red, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: FutureProvider, academicRepositoryProvider, currentSemesterProvider, examScheduleProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-007

Current name: Academic Results
Arabic title: النتائج الأكاديمية
English title: Academic Results
Title key: `academic.academic_results`
Class: `GradesScreen`
File: `lib/features/academic/presentation/screens/grades_screen.dart`
Route: `/grades`

DOMAIN: academic
PURPOSE: Presents student academic results by semester, cumulative GPA, earned credits, rank/completion statistics, and individual course grades.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: grades.read
ENTRY POINTS: `/grades`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Presents student academic results by semester, cumulative GPA, earned credits, rank/completion statistics, and individual course grades.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → CustomScrollView → GlassSliverAppBar → Column → Row → SingleChildScrollView.
App bar: AppBar(, GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`GradesScreen`
├── `_GPAHeader`
├── `_SemesterSelector`
├── `_GradeCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `academic.credits`, `academic.rank`, `academic.score`, `code`, `credits`, `g.semester`, `gpa`, `grade`, `grade.semester`, `name`, `rank`, `score`, `semester`, `summary.gpa`, `this.gpa`, `this.grade`, `this.rank`, `title`.
Localized labels/helper/status strings found (10): `academic.academic_results`: 'Academic Results' / 'النتائج الأكاديمية'; `academic.completion_rate`: 'Completion Rate' / 'معدل الإنجاز'; `academic.credits`: 'Credits' / 'الاعتمادات'; `academic.credits_1`: 'Credits' / 'الاعتمادات'; `academic.cumulative_gpa`: 'Cumulative GPA' / 'المعدل التراكمي'; `academic.error`: 'Error' / 'خطأ'; `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'; `academic.points`: 'Points' / 'نقاط'; `academic.rank`: 'Rank' / 'رتبة'; `academic.score`: 'Score' / 'نتيجة'

### DATA SOURCES

Screen provider/controller references: `studentGradesProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/academic/presentation/legacy_academic_view_data.dart`, `features/academic/presentation/providers/student_grades_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`, `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: grades.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(, GlassSliverAppBar(; literal colors Color(0xFF6366F1), Colors.transparent, Colors.white; Theme.of reads 0; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.academic_results`, `academic.completion_rate`, `academic.credits`, `academic.credits_1`, `academic.cumulative_gpa`, `academic.error`, `academic.no_data`, `academic.points`, `academic.rank`, `academic.score`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Color(0xFF6366F1), Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: studentGradesProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-008

Current name: Groups
Arabic title: المجموعات
English title: Groups
Title key: `professor.stats.groups`
Class: `ManageGroupsScreen`
File: `lib/features/academic/presentation/screens/manage_groups_screen.dart`
Route: `/manage-groups`

DOMAIN: academic
PURPOSE: Lets a professor select and deselect their student groups, including a select-all control, for group-scoped professor actions.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: groups.manage
ENTRY POINTS: `/manage-groups`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lets a professor select and deselect their student groups, including a select-all control, for group-scoped professor actions.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Row → Column → Card.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`ManageGroupsScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `group.name`, `t.professor`, `title`.
Localized labels/helper/status strings found (5): `professor.deselect_all`: 'Deselect All' / 'إلغاء التحديد'; `professor.no_groups`: 'No Groups Available' / 'لا توجد مجموعات'; `professor.preparing_announcement`: 'Preparing Announcement...' / 'جاري تجهيز الإعلان...'; `professor.select_all`: 'Select All' / 'تحديد الكل'; `professor.stats.groups`: 'Groups' / 'المجموعات'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/models/professor_profile_models.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: groups.manage. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.grey, Colors.indigo, Colors.transparent, Colors.white; Theme.of reads 1; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `professor.deselect_all`, `professor.no_groups`, `professor.preparing_announcement`, `professor.select_all`, `professor.stats.groups`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 1; source color expressions: Colors.black, Colors.grey, Colors.indigo, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-009

Current name: Manage TAs
Arabic title: إدارة المساعدات الفنية
English title: Manage TAs
Title key: `academic.manage_tas`
Class: `ManageTasScreen`
File: `lib/features/academic/presentation/screens/manage_tas_screen.dart`
Route: `/manage-tas`

DOMAIN: academic
PURPOSE: Lets a professor view assigned teaching assistants, add an available TA through a sheet, and confirm removal of an assigned TA.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: teaching_assistants.manage
ENTRY POINTS: `/manage-tas`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lets a professor view assigned teaching assistants, add an available TA through a sheet, and confirm removal of an assigned TA.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → showDialog → AlertDialog → showModalBottomSheet → Column → ListView → Row → Stack.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`ManageTasScreen`
├── `_TACard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `ta.email`, `ta.name`, `title`.
Localized labels/helper/status strings found (14): `academic.add`: 'Add' / 'يضيف'; `academic.add_new_ta`: 'Add New TA' / 'إضافة تا جديد'; `academic.added_successfully`: 'Added Successfully' / 'تمت الإضافة بنجاح'; `academic.are_you_sure_you_want_to_remov`: 'Are you sure you want to remove this TA?' / 'هل أنت متأكد أنك تريد إزالة TA هذا؟'; `academic.cancel`: 'Cancel' / 'يلغي'; `academic.confirm_removal`: 'Confirm Removal' / 'تأكيد الإزالة'; `academic.error`: 'Error' / 'خطأ'; `academic.manage_tas`: 'Manage TAs' / 'إدارة المساعدات الفنية'; `academic.no_available_tas_currently`: 'No Available TAs Currently' / 'لا توجد مساعدات مساعدة متاحة حاليًا'; `academic.no_tas_assigned_yet`: 'No TAs Assigned Yet' / 'لم يتم تعيين مساعدات فنية حتى الآن'; `academic.remove`: 'Remove' / 'يزيل'; `academic.removed_successfully`: 'Removed Successfully' / 'تمت الإزالة بنجاح'; `academic.select_a_ta_from_the_list_to_a`: 'Select a TA from the list to add' / 'حدد TA من القائمة لإضافتها'; `academic.start_by_adding_the_first_ta_f`: 'Start by adding the first TA for your course' / 'ابدأ بإضافة أول TA للدورة التدريبية الخاصة بك'

### DATA SOURCES

Screen provider/controller references: `availableTAsProvider`, `professorProfileProvider`, `professorRepositoryProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/models/professor_profile_models.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`, `features/shared/presentation/widgets/horus_empty_state.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.added_successfully`, `academic.error`, `academic.removed_successfully`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: teaching_assistants.manage. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF10B981), Color(0xFF6366F1), Colors.redAccent, Colors.transparent, Colors.white; Theme.of reads 0; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: MediaQuery; runtime unknown.

### RTL / LTR

Localization keys: `academic.add`, `academic.add_new_ta`, `academic.added_successfully`, `academic.are_you_sure_you_want_to_remov`, `academic.cancel`, `academic.confirm_removal`, `academic.error`, `academic.manage_tas`, `academic.no_available_tas_currently`, `academic.no_tas_assigned_yet`, `academic.remove`, `academic.removed_successfully`, `academic.select_a_ta_from_the_list_to_a`, `academic.start_by_adding_the_first_ta_f`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Color(0xFF10B981), Color(0xFF6366F1), Colors.redAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: availableTAsProvider, professorProfileProvider, professorRepositoryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-010

Current name: TA Team Chat
Arabic title: دردشة فريق TA
English title: TA Team Chat
Title key: `academic.ta_team_chat`
Class: `ProfessorChatScreen`
File: `lib/features/academic/presentation/screens/professor_chat_screen.dart`
Route: `/professor-chat`

DOMAIN: academic
PURPOSE: Displays and sends messages in the professor’s TA team conversation.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: forums.access
ENTRY POINTS: `/professor-chat`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays and sends messages in the professor’s TA team conversation.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → Row → Column → ListView.
App bar: AppBar(.
Companion parts: none.

### COMPONENT TREE

`ProfessorChatScreen`
├── `_ChatMessage`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `fullName`, `m.content`, `m.createdAt`, `title`.
Localized labels/helper/status strings found (4): `academic.error`: 'Error' / 'خطأ'; `academic.members`: 'Members' / 'أعضاء'; `academic.ta_team_chat`: 'TA Team Chat' / 'دردشة فريق TA'; `academic.type_a_message`: 'Type a message...' / 'اكتب رسالة...'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `conversationRepositoryProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/models/professor_profile_models.dart`, `features/messaging/data/repositories/conversation_repository.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: forums.access. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Colors.black, Colors.grey, Colors.teal, Colors.white; Theme.of reads 2; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: MediaQuery; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `academic.members`, `academic.ta_team_chat`, `academic.type_a_message`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 2; source color expressions: Colors.black, Colors.grey, Colors.teal, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, conversationRepositoryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-011

Current name: Course Management
Arabic title: إدارة الدورة
English title: Course Management
Title key: `academic.course_management`
Class: `ProfessorDashboardScreen`
File: `lib/features/academic/presentation/screens/professor_dashboard_screen.dart`
Route: `/professor-dashboard`

DOMAIN: academic
PURPOSE: Aggregates professor course-management statistics, student groups, announcements, quick actions, and management entry points.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: courses.manage, grades.manage
ENTRY POINTS: `/professor-dashboard`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Aggregates professor course-management statistics, student groups, announcements, quick actions, and management entry points.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → CustomScrollView → SliverAppBar → Stack → Column → Row → showDialog.
App bar: AppBar(, SliverAppBar(.
Companion parts: `lib/features/academic/presentation/screens/professor_dashboard_header.dart`, `lib/features/academic/presentation/screens/professor_dashboard_groups.dart`, `lib/features/academic/presentation/screens/professor_dashboard_announcements.dart`, `lib/features/academic/presentation/screens/professor_dashboard_actions.dart`, `lib/features/academic/presentation/screens/professor_dashboard_management.dart`.

### COMPONENT TREE

`ProfessorDashboardScreen`
├── `_ImmersiveHeader`
├── `_BentoStatsGrid`
├── `_BentoCard`
├── `_GroupsBentoList`
├── `_AnnouncementsList`
├── `_QuickActionsPanel`
├── `_ActionTile`
├── `_ManagementGrid`
├── `_ManagementRow`
├── `_SectionHeader`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `announcement.content`, `announcement.date`, `announcement.title`, `group.name`, `professor`, `profile.department`, `profile.name`, `this.title`, `title`.
Localized labels/helper/status strings found (21): `academic.across_all_groups`: 'Across All Groups' / 'عبر جميع المجموعات'; `academic.advisor_assignment`: 'Advisor Assignment' / 'تعيين مستشار'; `academic.course_management`: 'Course Management' / 'إدارة الدورة'; `academic.error`: 'Error' / 'خطأ'; `academic.live_now`: 'Live Now' / 'عش الآن'; `academic.manage_tas`: 'Manage TAs' / 'إدارة المساعدات الفنية'; `academic.messages`: 'Messages' / 'رسائل'; `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'; `academic.office_hours`: 'Office Hours' / 'ساعات العمل'; `academic.quick_actions`: 'Quick Actions' / 'إجراءات سريعة'; `academic.rating`: 'Rating' / 'تصنيف'; `academic.registration_requests`: 'Registration Requests' / 'طلبات التسجيل'; `academic.sessions_this_week`: 'Sessions This Week' / 'جلسات هذا الأسبوع'; `academic.shared_files`: 'Shared Files' / 'الملفات المشتركة'; `academic.students`: 'Students' / 'طلاب'; `academic.tas`: 'Teaching Assistants' / 'مساعدو التدريس'; `academic.total_students`: 'Total Students' / 'إجمالي الطلاب'; `academic.upload_files`: 'Upload Files' / 'تحميل الملفات'; `academic.urgent_news`: 'Urgent News' / 'أخبار عاجلة'; `academic.view_all`: 'View All' / 'عرض الكل'; `extracted.mmm_dd_yyyy`: 'MMM dd, yyyy' / 'MMM dd, yyyy'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `pendingRequestCountProvider`, `professorProfileProvider`, `styleControllerProvider`, `unassignedStudentsCountProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/theme/style_provider.dart`, `features/academic/data/models/professor_profile_models.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/academic/presentation/widgets/course_file_upload_dialog.dart`, `features/enrollment/presentation/providers/advisor_provider.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`, `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: courses.manage, grades.manage. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(, SliverAppBar(; literal colors Color(0xFF10B981), Color(0xFF4338CA), Color(0xFF4F46E5), Color(0xFF6366F1), Color(0xFFEC4899), Color(0xFFF59E0B), Colors.amber, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.redAccent, Colors.tealAccent, Colors.transparent, Colors.white; Theme.of reads 0; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.across_all_groups`, `academic.advisor_assignment`, `academic.course_management`, `academic.error`, `academic.live_now`, `academic.manage_tas`, `academic.messages`, `academic.no_data`, `academic.office_hours`, `academic.quick_actions`, `academic.rating`, `academic.registration_requests`, `academic.sessions_this_week`, `academic.shared_files`, `academic.students`, `academic.tas`, `academic.total_students`, `academic.upload_files`, `academic.urgent_news`, `academic.view_all`, `extracted.mmm_dd_yyyy`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Color(0xFF10B981), Color(0xFF4338CA), Color(0xFF4F46E5), Color(0xFF6366F1), Color(0xFFEC4899), Color(0xFFF59E0B), Colors.amber, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.redAccent, Colors.tealAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, pendingRequestCountProvider, professorProfileProvider, styleControllerProvider, unassignedStudentsCountProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-012

Current name: Professor profile: profile.name
Arabic title: الملف الشخصي للأستاذ: profile.name
English title: Professor profile: profile.name
Title key: `dynamic/hardcoded, see source evidence`
Class: `ProfessorProfileScreen`
File: `lib/features/academic/presentation/screens/professor_profile_screen.dart`
Route: `/professor-profile`

DOMAIN: academic
PURPOSE: Displays a professor profile with office hours, urgent announcements, groups, shared resources, and profile actions.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: courses.manage, grades.manage
ENTRY POINTS: `/professor-profile`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays a professor profile with office hours, urgent announcements, groups, shared resources, and profile actions.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Stack → Column → Row → Card → ListView.
App bar: GlassSliverAppBar(.
Companion parts: `lib/features/academic/presentation/screens/professor_profile_header.dart`, `lib/features/academic/presentation/screens/professor_profile_announcements.dart`, `lib/features/academic/presentation/screens/professor_profile_groups_files.dart`.

### COMPONENT TREE

`ProfessorProfileScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `ann.content`, `ann.date`, `ann.title`, `content`, `file.title`, `fileType.name`, `group.name`, `message`, `profile.department`, `profile.name`, `t.professor`, `ta.name`, `title`.
Localized labels/helper/status strings found (13): `academic.clicked`: 'Clicked' / 'تم النقر عليه'; `academic.joined`: 'Joined' / 'انضم'; `professor.downloading`: 'Downloading...' / 'جاري التحميل...'; `professor.join`: 'Join' / 'انضمام'; `professor.message`: 'Message' / 'مراسلة'; `professor.profile.office_hours`: 'Office Hours' / 'الساعات المكتبية'; `professor.profile.shared_resources`: 'Shared Resources' / 'المصادر المشتركة'; `professor.profile.teaching_assistants`: 'Teaching Assistants' / 'المعيدين'; `professor.profile.urgent_announcements`: 'Urgent Announcements' / 'التنبيهات العاجلة'; `professor.quick_actions.action_clicked`: 'Clicked' / 'تم النقر'; `professor.stats.groups`: 'Groups' / 'المجموعات'; `professor.stats.office_hours`: 'Office Hours' / 'الساعات المكتبية'; `professor.walk_in`: 'Walk-in' / 'بدون موعد'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/security/axe_fingerprint.dart`, `core/theme/style_provider.dart`, `features/academic/data/models/professor_profile_models.dart`, `features/shared/data/models/shared_records.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `professor.downloading`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: courses.manage, grades.manage. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.amber, Colors.black, Colors.blueAccent, Colors.green, Colors.grey, Colors.redAccent, Colors.teal, Colors.transparent, Colors.white; Theme.of reads 3; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.clicked`, `academic.joined`, `professor.downloading`, `professor.join`, `professor.message`, `professor.profile.office_hours`, `professor.profile.shared_resources`, `professor.profile.teaching_assistants`, `professor.profile.urgent_announcements`, `professor.quick_actions.action_clicked`, `professor.stats.groups`, `professor.stats.office_hours`, `professor.walk_in`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 3; source color expressions: Colors.amber, Colors.black, Colors.blueAccent, Colors.green, Colors.grey, Colors.redAccent, Colors.teal, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-013

Current name: Schedule builder (source hardcoded English)
Arabic title: Schedule builder (no Arabic localized title)
English title: Schedule builder (source hardcoded English)
Title key: `hardcoded literal`
Class: `ScheduleBuilderScreen`
File: `lib/features/academic/presentation/screens/schedule_builder_screen.dart`
Route: `/schedule-builder`

DOMAIN: academic
PURPOSE: Lets authorized academic staff manage schedule-builder context, registration priority bands/windows, group creation, and schedule slots.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: schedules.manage
ENTRY POINTS: `/schedule-builder`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lets authorized academic staff manage schedule-builder context, registration priority bands/windows, group creation, and schedule slots.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: NestedScrollView → GlassSliverAppBar → TabBar → TabBarView → ListView → Row → Column → Card.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`ScheduleBuilderScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `UserRole.professor`, `capacity`, `code`, `college`, `content`, `date`, `endTime`, `error.message`, `message`, `name`, `professor`, `room`, `semester`, `startTime`, `title`.
Localized labels/helper/status strings found (0): none via generated translation getter

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `currentSemesterProvider`, `registrationRepositoryProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/error/app_exception.dart`, `core/models/profile_model.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/presentation/providers/semester_provider.dart`, `features/enrollment/data/repositories/registration_repository.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: schedules.manage. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.green, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; Theme.of reads 2; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: none; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 2; source color expressions: Colors.green, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, currentSemesterProvider, registrationRepositoryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-014

Current name: Specialization Projects
Arabic title: مشاريع التخصص
English title: Specialization Projects
Title key: `academic.specialization_projects`
Class: `SpecializationProjectsScreen`
File: `lib/features/academic/presentation/screens/specialization_projects_screen.dart`
Route: `/specialization-projects`

DOMAIN: academic
PURPOSE: Lists department specialization projects and their lifecycle states/details.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: courses.enroll, courses.manage
ENTRY POINTS: `/specialization-projects`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lists department specialization projects and their lifecycle states/details.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`SpecializationProjectsScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `name`, `project.createdAt`, `project.status`, `status`, `title`.
Localized labels/helper/status strings found (7): `academic.specialization_projects`: 'Specialization Projects' / 'مشاريع التخصص'; `extracted.active`: 'Active' / 'نشط'; `extracted.cancelled`: 'Cancelled' / 'Cancelled'; `extracted.completed`: 'Completed' / 'Completed'; `extracted.details`: 'Details' / 'Details'; `extracted.no_projects_available_yet`: 'No projects available yet' / 'No projects available yet'; `extracted.paused`: 'Paused' / 'Paused'

### DATA SOURCES

Screen provider/controller references: `FutureProvider`, `academicRepositoryProvider`, `authControllerProvider`, `departmentProjectsProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/academic_repository.dart`, `features/institutional/data/models/institutional_models.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `extracted.active`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: courses.enroll, courses.manage. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.blue, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; Theme.of reads 2; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.specialization_projects`, `extracted.active`, `extracted.cancelled`, `extracted.completed`, `extracted.details`, `extracted.no_projects_available_yet`, `extracted.paused`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 2; source color expressions: Colors.blue, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: FutureProvider, academicRepositoryProvider, authControllerProvider, departmentProjectsProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-015

Current name: Results Analysis
Arabic title: تحليل النتائج
English title: Results Analysis
Title key: `academic.results_analysis`
Class: `SubjectResultsScreen`
File: `lib/features/academic/presentation/screens/subject_results_screen.dart`
Route: `/subject-result`

DOMAIN: academic
PURPOSE: Analyzes the signed-in student’s course results using subject selection and immersive, analytical, or minimal result layouts.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: grades.read
ENTRY POINTS: `/subject-result`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Analyzes the signed-in student’s course results using subject selection and immersive, analytical, or minimal result layouts.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → CustomScrollView → GlassSliverAppBar → SingleChildScrollView → Row → Column → Stack → GridView.
App bar: AppBar(, GlassSliverAppBar(.
Companion parts: `lib/features/academic/presentation/screens/subject_scroller.dart`, `lib/features/academic/presentation/screens/subject_layout_switcher.dart`, `lib/features/academic/presentation/screens/subject_immersive_layout.dart`, `lib/features/academic/presentation/screens/subject_analytical_layout.dart`, `lib/features/academic/presentation/screens/subject_minimal_layout.dart`, `lib/features/academic/presentation/screens/subject_result_components.dart`.

### COMPONENT TREE

`SubjectResultsScreen`
├── `_SubjectScroller`
├── `_LayoutSwitcher`
├── `_ImmersiveLayout`
├── `_AnalyticalLayout`
├── `_MinimalLayout`
├── `_ComponentCard`
├── `_StatCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `code`, `grade`, `name`, `score`, `title`.
Localized labels/helper/status strings found (4): `academic.error`: 'Error' / 'خطأ'; `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'; `academic.performance_distribution`: 'Performance Distribution' / 'توزيع الأداء'; `academic.results_analysis`: 'Results Analysis' / 'تحليل النتائج'

### DATA SOURCES

Screen provider/controller references: `studentGradesProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/presentation/legacy_academic_view_data.dart`, `features/academic/presentation/providers/student_grades_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`, `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: grades.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(, GlassSliverAppBar(; literal colors Colors.amber, Colors.green, Colors.transparent, Colors.white; Theme.of reads 0; animations AnimatedContainer, AnimatedSwitcher; images none detected.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: grid widget; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `academic.no_data`, `academic.performance_distribution`, `academic.results_analysis`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Colors.amber, Colors.green, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: studentGradesProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: ACAD-016

Current name: Academic Journey
Arabic title: رحلة أكاديمية
English title: Academic Journey
Title key: `academic.academic_journey`
Class: `TranscriptScreen`
File: `lib/features/academic/presentation/screens/transcript_screen.dart`
Route: `/transcript`

DOMAIN: academic
PURPOSE: Presents the student academic journey as a summary and semester/course transcript timeline.
PRIMARY USER: Student for read-only academic result/schedule views; professor or authorized academic staff for professor management screens. The permission gate, not the label, is authoritative.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: grades.read
ENTRY POINTS: `/transcript`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Presents the student academic journey as a summary and semester/course transcript timeline.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → CustomScrollView → GlassSliverAppBar → Column → Row.
App bar: AppBar(, GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`TranscriptScreen`
├── `_AcademicSummary`
├── `_SemesterTimelineNode`
├── `_TranscriptCourseCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `academic.gpa`, `code`, `credits`, `g.semester`, `gpa`, `grade`, `grade.semester`, `name`, `semester`, `summary.gpa`, `title`.
Localized labels/helper/status strings found (9): `academic.academic_journey`: 'Academic Journey' / 'رحلة أكاديمية'; `academic.academic_standing_excellent`: 'Excellent' / 'ممتاز'; `academic.active`: 'Active' / 'نشيط'; `academic.credits_1`: 'Credits' / 'الاعتمادات'; `academic.error`: 'Error' / 'خطأ'; `academic.gpa`: 'GPA' / 'المعدل التراكمي'; `academic.graduation_progress`: 'Graduation Progress' / 'تقدم التخرج'; `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'; `academic.progress`: 'Progress' / 'تقدم'

### DATA SOURCES

Screen provider/controller references: `studentGradesProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/academic/presentation/legacy_academic_view_data.dart`, `features/academic/presentation/providers/student_grades_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.active`, `academic.error`, `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: grades.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(, GlassSliverAppBar(; literal colors Color(0xFF6366F1), Colors.green, Colors.transparent, Colors.white; Theme.of reads 0; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.academic_journey`, `academic.academic_standing_excellent`, `academic.active`, `academic.credits_1`, `academic.error`, `academic.gpa`, `academic.graduation_progress`, `academic.no_data`, `academic.progress`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Color(0xFF6366F1), Colors.green, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: studentGradesProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping COURSES. See evidence report.

## SCREEN: AUTH-017

Current name: Access is pending
Arabic title: الصلاحية قيد الانتظار
English title: Access is pending
Title key: `auth.access_pending.title`
Class: `AccessPendingScreen`
File: `lib/features/auth/presentation/screens/access_pending_screen.dart`
Route: `/access-pending`

DOMAIN: auth
PURPOSE: Explains that the authenticated account has no active role authorization and provides the pending-access state.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/access-pending`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Explains that the authenticated account has no active role authorization and provides the pending-access state.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Column.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`AccessPendingScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `copy.title`.
Localized labels/helper/status strings found (0): none via generated translation getter

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/theme/app_spacing.dart`, `shared/widgets/app_button.dart`, `shared/widgets/app_card.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `auth.access_pending`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors none found; Theme.of reads 2; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `auth.access_pending`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 2; source color expressions: none detected; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping AUTH. See evidence report.

## SCREEN: AUTH-018

Current name: Forgot Password
Arabic title: هل نسيت كلمة السر
English title: Forgot Password
Title key: `settings.forgot_password`
Class: `ForgotPasswordScreen`
File: `lib/features/auth/presentation/screens/forgot_password_screen.dart`
Route: `/forgot-password`

DOMAIN: auth
PURPOSE: Offers account recovery through an online method or student-affairs path, with phone/ID fields and an ID-upload affordance.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/forgot-password`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Offers account recovery through an online method or student-affairs path, with phone/ID fields and an ID-upload affordance.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: showDialog → Column → Row → SingleChildScrollView.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`ForgotPasswordScreen`
├── `_MethodTab`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `LucideIcons.phone`, `TextInputType.phone`, `code`, `content`, `email`, `login.email`, `message`, `this.title`, `title`.
Localized labels/helper/status strings found (15): `academic.error`: 'Error' / 'خطأ'; `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'; `auth.back`: 'Back' / 'خلف'; `auth.choose_account_recovery_method`: 'Choose Account Recovery Method' / 'اختر طريقة استرداد الحساب'; `auth.forgot_password.error_empty_phone`: 'Please enter your phone number' / 'الرجاء إدخال رقم الهاتف'; `auth.forgot_password.error_no_id`: 'Please upload your ID photo' / 'يرجى تحميل صورة الهوية'; `auth.forgot_password.id_uploaded`: 'ID Uploaded' / 'تم تحميل الهوية'; `auth.forgot_password.method_online`: 'Online Request' / 'طلب إلكتروني'; `auth.forgot_password.phone_label`: 'Phone Number' / 'رقم الهاتف'; `auth.forgot_password.success`: 'Request submitted successfully' / 'تم تقديم الطلب بنجاح'; `auth.forgot_password.upload_id`: 'Upload ID Photo' / 'رفع صورة الهوية'; `auth.forgot_password.upload_id_hint`: 'Tap to upload a clear photo of your university ID' / 'اضغط لرفع صورة واضحة لهويتك الجامعية'; `auth.login.email`: 'Email' / 'البريد الإلكتروني'; `auth.login.submit`: 'Login' / 'تسجيل الدخول'; `settings.forgot_password`: 'Forgot Password' / 'هل نسيت كلمة السر'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/error/app_exception.dart`, `core/error/error_handler.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`, `academic.no_data`, `auth.forgot_password.error_empty_phone`, `auth.forgot_password.error_no_id`, `auth.forgot_password.success`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Colors.black, Colors.green, Colors.grey, Colors.red, Colors.transparent, Colors.white; Theme.of reads 9; animations AnimatedContainer, AnimatedCrossFade; images Image.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `academic.no_data`, `auth.back`, `auth.choose_account_recovery_method`, `auth.forgot_password.error_empty_phone`, `auth.forgot_password.error_no_id`, `auth.forgot_password.id_uploaded`, `auth.forgot_password.method_online`, `auth.forgot_password.phone_label`, `auth.forgot_password.success`, `auth.forgot_password.upload_id`, `auth.forgot_password.upload_id_hint`, `auth.login.email`, `auth.login.submit`, `settings.forgot_password`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 9; source color expressions: Colors.black, Colors.green, Colors.grey, Colors.red, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping AUTH. See evidence report.

## SCREEN: AUTH-019

Current name: Create a guest account
Arabic title: إنشاء حساب زائر
English title: Create a guest account
Title key: `auth.guest_registration.title`
Class: `GuestRegistrationScreen`
File: `lib/features/auth/presentation/screens/guest_registration_screen.dart`
Route: `/guest-registration`

DOMAIN: auth
PURPOSE: Collects guest-account registration fields and submits the guest registration flow.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/guest-registration`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Collects guest-account registration fields and submits the guest registration flow.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → SingleChildScrollView → Column.
App bar: AppBar(.
Companion parts: none.

### COMPONENT TREE

`GuestRegistrationScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `copy.email`, `copy.title`, `email`, `fullName`, `message`.
Localized labels/helper/status strings found (2): `auth.login.email_hint`: 'Enter your university email or username' / 'أدخل بريدك الجامعي الكامل أو اسم المستخدم'; `auth.login.invalid_email`: 'Use a valid university email ending in @horus.edu.eg.' / 'استخدم بريدًا جامعيًا صالحًا ينتهي بـ @horus.edu.eg.'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/route_guard.dart`, `core/theme/app_spacing.dart`, `shared/widgets/app_button.dart`, `shared/widgets/app_card.dart`, `shared/widgets/app_text_field.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(; literal colors none found; Theme.of reads 2; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `auth.guest_registration`, `auth.login.email_hint`, `auth.login.invalid_email`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 2; source color expressions: none detected; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping AUTH. See evidence report.

## SCREEN: AUTH-020

Current name: Welcome Back
Arabic title: مرحباً بعودتك
English title: Welcome Back
Title key: `auth.login.welcome`
Class: `LoginScreen`
File: `lib/features/auth/presentation/screens/login_screen.dart`
Route: `/login`

DOMAIN: auth
PURPOSE: Collects email and password credentials and submits sign-in, with navigation to recovery and guest registration.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/login`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Collects email and password credentials and submits sign-in, with navigation to recovery and guest registration.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Row → Stack → SingleChildScrollView → Column.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`LoginScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `code`, `content`, `email`, `login.email`, `message`.
Localized labels/helper/status strings found (14): `auth.login.account_unavailable`: 'This account cannot sign in. Contact university support.' / 'لا يمكن تسجيل الدخول بهذا الحساب. تواصل مع دعم الجامعة.'; `auth.login.email`: 'Email' / 'البريد الإلكتروني'; `auth.login.email_not_confirmed`: 'Confirm your email address before signing in.' / 'أكد بريدك الإلكتروني قبل تسجيل الدخول.'; `auth.login.forgot_password`: 'Forgot Password?' / 'نسيت كلمة المرور؟'; `auth.login.invalid_email`: 'Use a valid university email ending in @horus.edu.eg.' / 'استخدم بريدًا جامعيًا صالحًا ينتهي بـ @horus.edu.eg.'; `auth.login.network_error`: "Couldn't reach Horus. Check your connection and try again." / 'تعذر الاتصال بهورس. تحقق من اتصالك بالإنترنت ثم حاول مجددًا.'; `auth.login.password`: 'Password' / 'كلمة المرور'; `auth.login.required_fields`: 'Enter your email and password.' / 'أدخل البريد الإلكتروني وكلمة المرور.'; `auth.login.sign_in_failed`: 'Unable to sign in. Check your details and try again.' / 'تعذر تسجيل الدخول. تحقق من بياناتك ثم حاول مجددًا.'; `auth.login.submit`: 'Login' / 'تسجيل الدخول'; `auth.login.subtitle`: 'Sign in to continue' / 'سجل الدخول للمتابعة'; `auth.login.too_many_attempts`: 'Too many sign-in attempts. Wait a moment and try again.' / 'تكررت محاولات تسجيل الدخول. انتظر قليلًا ثم حاول مجددًا.'; `auth.login.welcome`: 'Welcome Back' / 'مرحباً بعودتك'; `students.horus_university`: 'Horus University' / 'جامعة حورس'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/route_guard.dart`, `shared/widgets/app_button.dart`, `shared/widgets/app_text_field.dart`, `shared/widgets/press_feedback.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `auth.login.account_unavailable`, `auth.login.network_error`, `auth.login.sign_in_failed`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Color(0xFF020617), Color(0xFF030712), Color(0xFF059669), Color(0xFF0F172A), Color(0xFF111827), Color(0xFF1E293B), Color(0xFF334155), Color(0xFF34D399), Color(0xFF6B7280), Color(0xFF7C3AED), Color(0xFF8B5CF6), Color(0xFF94A3B8), Color(0xFFDC2626), Color(0xFFE5E7EB), Color(0xFFEFF6FF), Color(0xFFF1F5F9), Color(0xFFF8FAFC), Colors.white; Theme.of reads 1; animations AnimatedBuilder, AnimationController, CustomPainter; images Image.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: MediaQuery; runtime unknown.

### RTL / LTR

Localization keys: `auth.login.account_unavailable`, `auth.login.email`, `auth.login.email_not_confirmed`, `auth.login.forgot_password`, `auth.login.invalid_email`, `auth.login.network_error`, `auth.login.password`, `auth.login.required_fields`, `auth.login.sign_in_failed`, `auth.login.submit`, `auth.login.subtitle`, `auth.login.too_many_attempts`, `auth.login.welcome`, `students.horus_university`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 1; source color expressions: Color(0xFF020617), Color(0xFF030712), Color(0xFF059669), Color(0xFF0F172A), Color(0xFF111827), Color(0xFF1E293B), Color(0xFF334155), Color(0xFF34D399), Color(0xFF6B7280), Color(0xFF7C3AED), Color(0xFF8B5CF6), Color(0xFF94A3B8), Color(0xFFDC2626), Color(0xFFE5E7EB), Color(0xFFEFF6FF), Color(0xFFF1F5F9), Color(0xFFF8FAFC), Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping AUTH. See evidence report.

## SCREEN: COLL-021

Current name: College portal: localized college name
Arabic title: بوابة الكلية: اسم الكلية حسب اللغة
English title: College portal: localized college name
Title key: `dynamic/hardcoded, see source evidence`
Class: `CollegePortalScreen`
File: `lib/features/colleges/presentation/screens/college_portal_screen.dart`
Route: `/college-portal`

DOMAIN: colleges
PURPOSE: Presents a college portal with college overview, dean, departments, statistics, and staff sections.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/college-portal`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Presents a college portal with college overview, dean, departments, statistics, and staff sections.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → Column → SliverAppBar → Stack → Row → ExpansionTile → ListView.
App bar: SliverAppBar(.
Companion parts: `lib/features/colleges/presentation/screens/college_portal_overview.dart`, `lib/features/colleges/presentation/screens/college_portal_staff_sections.dart`, `lib/features/colleges/presentation/screens/college_portal_departments.dart`.

### COMPONENT TREE

`CollegePortalScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `college`, `content`, `dean.fullName`, `member.avatarUrl`, `member.fullName`, `name`, `this.college`, `title`, `widget.college`.
Localized labels/helper/status strings found (10): `academic.error`: 'Error' / 'خطأ'; `colleges.details.dean_title`: 'The Dean' / 'العميد'; `extracted.about_college`: 'About College' / 'About College'; `extracted.faculty_management`: 'Faculty Management' / 'Faculty Management'; `extracted.faculty_staff`: 'Faculty & Staff' / 'Faculty & Staff'; `extracted.no_staff_registered_yet`: 'No staff registered yet' / 'No staff registered yet'; `extracted.origins_roots`: 'Origins & Roots' / 'Origins & Roots'; `extracted.scientific_departments`: 'Scientific Departments' / 'Scientific Departments'; `extracted.strategic_goals`: 'Strategic Goals' / 'Strategic Goals'; `extracted.vision_mission`: 'Vision & Mission' / 'Vision & Mission'

### DATA SOURCES

Screen provider/controller references: `legacyCollegeStaffProvider`, `legacyCollegeStatsProvider`, `styleControllerProvider`.
Horus imports: `core/auth/roles.dart`, `core/constants/colleges_data.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/colleges/presentation/legacy_college_data.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar SliverAppBar(; literal colors Colors.black, Colors.grey, Colors.transparent, Colors.white; Theme.of reads 6; animations none detected; images NetworkImage.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: LayoutBuilder; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `colleges.details.dean_title`, `extracted.about_college`, `extracted.faculty_management`, `extracted.faculty_staff`, `extracted.no_staff_registered_yet`, `extracted.origins_roots`, `extracted.scientific_departments`, `extracted.strategic_goals`, `extracted.vision_mission`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 6; source color expressions: Colors.black, Colors.grey, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: legacyCollegeStaffProvider, legacyCollegeStatsProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping UNIVERSITY. See evidence report.

## SCREEN: ENRO-022

Current name: Registration Requests
Arabic title: طلبات التسجيل
English title: Registration Requests
Title key: `enrollment.registration_requests`
Class: `AdvisorApprovalScreen`
File: `lib/features/enrollment/presentation/screens/advisor_approval_screen.dart`
Route: `/advisor-approval`

DOMAIN: enrollment
PURPOSE: Lists advisor registration requests, filters by request status, and lets an authorized advisor approve or reject a request with optional notes.
PRIMARY USER: Student for invoice/payment/registration; advisor for request review; dean or delegated college authority for advisor assignment.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: students.advise, registration.review
ENTRY POINTS: `/advisor-approval`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lists advisor registration requests, filters by request status, and lets an authorized advisor approve or reject a request with optional notes.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → SingleChildScrollView → Row → ExpansionTile → Column.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`AdvisorApprovalScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `course.name`, `fullName`, `name`, `r.status`, `request.semester`, `request.status`, `status`, `title`.
Localized labels/helper/status strings found (12): `academic.error`: 'Error' / 'خطأ'; `enrollment.all`: 'All' / 'الجميع'; `enrollment.approve`: 'Approve' / 'يعتمد'; `enrollment.approved_1`: 'Approved' / 'موافقة'; `enrollment.approved_courses_registered`: 'Approved — Courses Registered' / 'تمت الموافقة عليه - الدورات المسجلة'; `enrollment.no_requests_found`: 'No Requests Found' / 'لم يتم العثور على أي طلبات'; `enrollment.notes_optional`: 'Notes (Optional)' / 'ملاحظات (اختياري)'; `enrollment.pending`: 'Pending' / 'قيد الانتظار'; `enrollment.registration_requests`: 'Registration Requests' / 'طلبات التسجيل'; `enrollment.reject`: 'Reject' / 'يرفض'; `enrollment.rejected`: 'Rejected' / 'مرفوض'; `enrollment.request_rejected`: 'Request Rejected' / 'تم رفض الطلب'

### DATA SOURCES

Screen provider/controller references: `advisorRequestsProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/theme/style_provider.dart`, `features/enrollment/data/models/registration_models.dart`, `features/enrollment/presentation/providers/advisor_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`, `features/shared/presentation/widgets/horus_empty_state.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`, `enrollment.pending`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: students.advise, registration.review. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.amber, Colors.blueGrey, Colors.green, Colors.greenAccent, Colors.indigoAccent, Colors.purpleAccent, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; Theme.of reads 1; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `enrollment.all`, `enrollment.approve`, `enrollment.approved_1`, `enrollment.approved_courses_registered`, `enrollment.no_requests_found`, `enrollment.notes_optional`, `enrollment.pending`, `enrollment.registration_requests`, `enrollment.reject`, `enrollment.rejected`, `enrollment.request_rejected`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 1; source color expressions: Colors.amber, Colors.blueGrey, Colors.green, Colors.greenAccent, Colors.indigoAccent, Colors.purpleAccent, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: advisorRequestsProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping UNIVERSITY. See evidence report.

## SCREEN: ENRO-023

Current name: Advisor Assignment
Arabic title: تعيين مستشار
English title: Advisor Assignment
Title key: `enrollment.advisor_assignment`
Class: `DeanAdvisorAssignmentScreen`
File: `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart`
Route: `/dean-assignment`

DOMAIN: enrollment
PURPOSE: Lists college students and advisors, supports student search/filtering, and assigns or clears a student’s advisor.
PRIMARY USER: Student for invoice/payment/registration; advisor for request review; dean or delegated college authority for advisor assignment.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: students.assign_advisor
ENTRY POINTS: `/dean-assignment`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lists college students and advisors, supports student search/filtering, and assigns or clears a student’s advisor.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`DeanAdvisorAssignmentScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `a.fullName`, `content`, `name`, `s.fullName`, `student.fullName`, `studentId`, `title`.
Localized labels/helper/status strings found (9): `enrollment.academic_advisor`: 'Academic Advisor' / 'مستشار أكاديمي'; `enrollment.advisor_assignment`: 'Advisor Assignment' / 'تعيين مستشار'; `enrollment.advisor_updated_successfully`: 'Advisor Updated Successfully' / 'تم تحديث المستشار بنجاح'; `enrollment.assigned`: 'Assigned' / 'مُكَلَّف'; `enrollment.no_advisor`: 'No Advisor' / 'لا مستشار'; `enrollment.no_students_found`: 'No Students Found' / 'لم يتم العثور على أي طلاب'; `enrollment.search_students`: 'Search students...' / 'بحث عن الطلاب...'; `enrollment.unassigned`: 'Unassigned' / 'غير معين'; `enrollment.unassigned_only`: 'Unassigned Only' / 'غير المعينة فقط'

### DATA SOURCES

Screen provider/controller references: `advisorRepositoryProvider`, `authControllerProvider`, `collegeAdvisorsProvider`, `collegeStudentsProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/theme/style_provider.dart`, `features/enrollment/data/models/registration_models.dart`, `features/enrollment/data/repositories/advisor_repository.dart`, `features/enrollment/presentation/providers/advisor_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `enrollment.advisor_updated_successfully`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: students.assign_advisor. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Color(0xFF1C1C2E), Colors.green, Colors.greenAccent, Colors.indigoAccent, Colors.orangeAccent, Colors.transparent, Colors.white; Theme.of reads 1; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `enrollment.academic_advisor`, `enrollment.advisor_assignment`, `enrollment.advisor_updated_successfully`, `enrollment.assigned`, `enrollment.no_advisor`, `enrollment.no_students_found`, `enrollment.search_students`, `enrollment.unassigned`, `enrollment.unassigned_only`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 1; source color expressions: Color(0xFF1C1C2E), Colors.green, Colors.greenAccent, Colors.indigoAccent, Colors.orangeAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: advisorRepositoryProvider, authControllerProvider, collegeAdvisorsProvider, collegeStudentsProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping UNIVERSITY. See evidence report.

## SCREEN: ENRO-024

Current name: Financial Portal
Arabic title: البوابة المالية
English title: Financial Portal
Title key: `enrollment.financial_portal`
Class: `InvoicesScreen`
File: `lib/features/enrollment/presentation/screens/invoices_screen.dart`
Route: `/invoices`

DOMAIN: enrollment
PURPOSE: Shows invoice summary and invoice records with status filters, payment entry, PDF/download affordances, and empty/error states.
PRIMARY USER: Student for invoice/payment/registration; advisor for request review; dean or delegated college authority for advisor assignment.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: finance.read
ENTRY POINTS: `/invoices`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows invoice summary and invoice records with status filters, payment entry, PDF/download affordances, and empty/error states.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → SliverAppBar → Stack → Column → Row → ListView → showDialog → AlertDialog.
App bar: SliverAppBar(.
Companion parts: `lib/features/enrollment/presentation/screens/invoice_summary_widgets.dart`, `lib/features/enrollment/presentation/screens/invoice_actions_widgets.dart`, `lib/features/enrollment/presentation/screens/invoice_list_widgets.dart`, `lib/features/enrollment/presentation/screens/invoice_card_widget.dart`, `lib/features/enrollment/presentation/screens/invoice_state_widgets.dart`.

### COMPONENT TREE

`InvoicesScreen`
├── `_InvoicesAppBar`
├── `_FinancialSummaryCard`
├── `_QuickActionsRow`
├── `_QuickActionBtn`
├── `_FilterTabBar`
├── `_InvoicesList`
├── `_InvoiceCard`
├── `_MiniStat`
├── `_VertDivider`
├── `_ErrorWidget`
├── `_SummaryCardShimmer`
├── `_SummaryCardError`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `amount`, `content`, `invoice.amount`, `invoice.createdAt`, `invoice.dueDate`, `invoice.semester`, `invoice.status`, `title`.
Localized labels/helper/status strings found (26): `enrollment.all`: 'All' / 'الجميع'; `enrollment.download`: 'Download' / 'تحميل'; `enrollment.due`: 'Due' / 'حق'; `enrollment.error_loading_summary`: 'Error Loading Summary' / 'حدث خطأ أثناء تحميل الملخص'; `enrollment.failed_to_load_invoices`: 'Failed to Load Invoices' / 'فشل في تحميل الفواتير'; `enrollment.financial_portal`: 'Financial Portal' / 'البوابة المالية'; `enrollment.financial_summary`: 'Financial Summary' / 'الملخص المالي'; `enrollment.help`: 'Help' / 'يساعد'; `enrollment.history`: 'History' / 'تاريخ'; `enrollment.invoices`: 'Invoices' / 'الفواتير'; `enrollment.manage_your_tuition_and_paymen`: 'Manage your tuition and payments' / 'إدارة الرسوم الدراسية والمدفوعات الخاصة بك'; `enrollment.mmm_dd_yyyy`: 'MMM dd, yyyy' / 'ط ط ط ي ي، س س س'; `enrollment.my_invoices`: 'My Invoices' / 'فواتيري'; `enrollment.no_invoices_found`: 'No Invoices Found' / 'لم يتم العثور على فواتير'; `enrollment.outstanding_balance`: 'Outstanding Balance' / 'الرصيد المتميز'; `enrollment.overdue`: 'Overdue' / 'تأخرت'; `enrollment.paid`: 'Paid' / 'مدفوع'; `enrollment.pay`: 'Pay' / 'يدفع'; `enrollment.pay_now`: 'Pay Now' / 'ادفع الآن'; `enrollment.preparing_pdf_statement`: 'Preparing PDF Statement...' / 'جارٍ تحضير بيان PDF...'; `enrollment.remaining`: 'Remaining' / 'متبقي'; `enrollment.summaryoverduecount_overdue`: '${count} Overdue' / '${count} متأخر'; `enrollment.total_invoices`: 'Total Invoices' / 'إجمالي الفواتير'; `enrollment.unpaid`: 'Unpaid' / 'غير مدفوعة الأجر'; `enrollment.your_account_is_clearnno_invoi`: 'Your account is clear. No invoices found.' / 'حسابك واضح لم يتم العثور على فواتير.'; `shared.coming_soon`: 'Coming Soon' / 'قريباً'

### DATA SOURCES

Screen provider/controller references: `filteredInvoicesProvider`, `invoiceFilterProvider`, `invoiceSummaryProvider`, `styleControllerProvider`.
Horus imports: `core/error/app_error_mapper.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/enrollment/data/models/invoice_models.dart`, `features/enrollment/presentation/providers/invoice_provider.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `enrollment.error_loading_summary`, `enrollment.failed_to_load_invoices`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: finance.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar SliverAppBar(; literal colors Color(0xFF047857), Color(0xFF059669), Color(0xFF10B981), Color(0xFF1A1A2E), Color(0xFF6366F1), Color(0xFFF59E0B), Colors.black, Colors.blueAccent, Colors.grey, Colors.orangeAccent, Colors.pinkAccent, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; Theme.of reads 3; animations AnimatedContainer; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `enrollment.all`, `enrollment.download`, `enrollment.due`, `enrollment.error_loading_summary`, `enrollment.failed_to_load_invoices`, `enrollment.financial_portal`, `enrollment.financial_summary`, `enrollment.help`, `enrollment.history`, `enrollment.invoices`, `enrollment.manage_your_tuition_and_paymen`, `enrollment.mmm_dd_yyyy`, `enrollment.my_invoices`, `enrollment.no_invoices_found`, `enrollment.outstanding_balance`, `enrollment.overdue`, `enrollment.paid`, `enrollment.pay`, `enrollment.pay_now`, `enrollment.preparing_pdf_statement`, `enrollment.remaining`, `enrollment.summaryoverduecount_overdue`, `enrollment.total_invoices`, `enrollment.unpaid`, `enrollment.your_account_is_clearnno_invoi`, `shared.coming_soon`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 3; source color expressions: Color(0xFF047857), Color(0xFF059669), Color(0xFF10B981), Color(0xFF1A1A2E), Color(0xFF6366F1), Color(0xFFF59E0B), Colors.black, Colors.blueAccent, Colors.grey, Colors.orangeAccent, Colors.pinkAccent, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: filteredInvoicesProvider, invoiceFilterProvider, invoiceSummaryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping UNIVERSITY. See evidence report.

## SCREEN: ENRO-025

Current name: Tuition Payment
Arabic title: الدفع الإلكتروني
English title: Tuition Payment
Title key: `payment.title`
Class: `PaymentScreen`
File: `lib/features/enrollment/presentation/screens/payment_screen.dart`
Route: `/payment`

DOMAIN: enrollment
PURPOSE: Shows outstanding financial balance and payment-method choices, and links to invoices; no payment processor submission is present in this screen source.
PRIMARY USER: Student for invoice/payment/registration; advisor for request review; dean or delegated college authority for advisor assignment.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: finance.read
ENTRY POINTS: `/payment`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows outstanding financial balance and payment-method choices, and links to invoices; no payment processor submission is present in this screen source.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`PaymentScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `name`, `payment.title`, `title`.
Localized labels/helper/status strings found (8): `enrollment.failed_to_load_invoices`: 'Failed to Load Invoices' / 'فشل في تحميل الفواتير'; `enrollment.invoices`: 'Invoices' / 'الفواتير'; `payment.bank_transfer`: 'Bank Transfer' / 'تحويل بنكي'; `payment.credit_debit`: 'Credit / Debit Card' / 'بطاقة ائتمان / خصم مباشر'; `payment.fawry`: 'Fawry / E-Payment' / 'فوري / دفع إلكتروني'; `payment.methods`: 'Payment Methods' / 'طرق الدفع'; `payment.outstanding`: 'Outstanding Balance' / 'المبلغ المستحق'; `payment.title`: 'Tuition Payment' / 'الدفع الإلكتروني'

### DATA SOURCES

Screen provider/controller references: `invoiceSummaryProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/enrollment/presentation/providers/invoice_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `enrollment.failed_to_load_invoices`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: finance.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.transparent, Colors.white; Theme.of reads 9; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `enrollment.failed_to_load_invoices`, `enrollment.invoices`, `payment.bank_transfer`, `payment.credit_debit`, `payment.fawry`, `payment.methods`, `payment.outstanding`, `payment.title`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 9; source color expressions: Colors.black, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: invoiceSummaryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping UNIVERSITY. See evidence report.

## SCREEN: ENRO-026

Current name: Course Registration
Arabic title: التسجيل الأكاديمي
English title: Course Registration
Title key: `registration.title`
Class: `RegistrationScreen`
File: `lib/features/enrollment/presentation/screens/registration_screen.dart`
Route: `/registration`

DOMAIN: enrollment
PURPOSE: Lets an eligible student select a registration group and section, review course/prerequisite/timetable state, and submit registration through the registration RPC workflow.
PRIMARY USER: Student for invoice/payment/registration; advisor for request review; dean or delegated college authority for advisor assignment.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: courses.enroll, registration.manage
ENTRY POINTS: `/registration`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lets an eligible student select a registration group and section, review course/prerequisite/timetable state, and submit registration through the registration RPC workflow.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`RegistrationScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `capacity`, `code`, `content`, `course.code`, `course.credits`, `course.name`, `credits`, `error.message`, `g.name`, `name`, `p.code`, `professor`, `registration.title`, `room`, `row.capacity`, `s.capacity`, `s.name`, `semester`, `semester.code`, `status`, `status.status`, `studentId`, `title`.
Localized labels/helper/status strings found (1): `registration.title`: 'Course Registration' / 'التسجيل الأكاديمي'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `currentSemesterProvider`, `registrationRepositoryProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/error/app_exception.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/presentation/providers/semester_provider.dart`, `features/enrollment/data/models/registration_capacity.dart`, `features/enrollment/data/models/registration_models.dart`, `features/enrollment/data/repositories/registration_repository.dart`, `features/enrollment/domain/registration_rules.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- RegistrationRepository.watchSectionAvailability -> registration_capacity_events stream filtered by section_id; RegistrationScreen updates _liveCapacity; subscription canceled on section change and dispose; stream error is logged, registration RPC remains authoritative.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: courses.enroll, registration.manage. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.amber, Colors.greenAccent, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; Theme.of reads 7; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `registration.title`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 7; source color expressions: Colors.amber, Colors.greenAccent, Colors.red, Colors.redAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, currentSemesterProvider, registrationRepositoryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping UNIVERSITY. See evidence report.

## SCREEN: FEED-027

Current name: Create Post
Arabic title: منشور جديد
English title: Create Post
Title key: `dynamic/hardcoded, see source evidence`
Class: `CreatePostScreen`
File: `lib/features/feed/presentation/screens/create_post_screen.dart`
Route: `/create-post`

DOMAIN: feed
PURPOSE: Composes a post with text, optional link and media, audience/announcement controls, and submits it to the feed.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: posts.create
ENTRY POINTS: `/create-post`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Composes a post with text, optional link and media, audience/announcement controls, and submits it to the feed.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Column → SingleChildScrollView → AppBar → Row → ListView → Stack.
App bar: AppBar(.
Companion parts: `lib/features/feed/presentation/screens/create_post_author_widgets.dart`, `lib/features/feed/presentation/screens/create_post_content_widgets.dart`, `lib/features/feed/presentation/screens/create_post_toolbar_widgets.dart`.

### COMPONENT TREE

`CreatePostScreen`
├── `_AnnouncementBanner`
├── `_AuthorHeader`
├── `_BadgeChip`
├── `_MentionsRow`
├── `_ContentField`
├── `_LinkField`
├── `_MediaPreview`
├── `_Toolbar`
├── `_ToolBtn`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `avatarUrl`, `college`, `content`, `department`, `fullName`, `message`, `title`, `url`.
Localized labels/helper/status strings found (3): `academic.error`: 'Error' / 'خطأ'; `extracted.posted_successfully`: 'Posted Successfully!' / 'Posted Successfully!'; `extracted.your_post_is_now_live_on_the_feed`: 'Your post is now live on the feed' / 'Your post is now live on the feed'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `feedProvider`, `institutionalRepositoryProvider`, `postRepositoryProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `features/feed/data/repositories/post_repository.dart`, `features/feed/domain/models/post_model.dart`, `features/feed/presentation/providers/feed_provider.dart`, `features/feed/presentation/widgets/link_preview_widget.dart`, `features/institutional/data/models/institutional_models.dart`, `features/institutional/data/repositories/institutional_repository.dart`, `features/shared/presentation/widgets/premium_success_overlay.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`, `extracted.posted_successfully`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: posts.create. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Color(0xFF0F172A), Color(0xFF10B981), Color(0xFF1E293B), Color(0xFF3B82F6), Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFE2E8F0), Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFFF97316), Colors.black, Colors.grey, Colors.white; Theme.of reads 1; animations AnimatedOpacity, AnimationController; images Image, NetworkImage.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: MediaQuery; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `extracted.posted_successfully`, `extracted.whats_on_your_mind.isNotEmpty`, `extracted.your_post_is_now_live_on_the_feed`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 1; source color expressions: Color(0xFF0F172A), Color(0xFF10B981), Color(0xFF1E293B), Color(0xFF3B82F6), Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFE2E8F0), Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFFF97316), Colors.black, Colors.grey, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, feedProvider, institutionalRepositoryProvider, postRepositoryProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping FEED. See evidence report.

## SCREEN: FEED-028

Current name: Feed
Arabic title: المنشورات
English title: Feed
Title key: `hardcoded locale ternary in _FeedHeader`
Class: `FeedScreen`
File: `lib/features/feed/presentation/screens/feed_screen.dart`
Route: `/feed`

DOMAIN: feed
PURPOSE: Displays the post feed with author/content/media, like and comment controls, post options, create-post entry, and comment sheet.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: forums.access, profiles.read
ENTRY POINTS: `/feed`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays the post feed with author/content/media, like and comment controls, post options, create-post entry, and comment sheet.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: RefreshIndicator → CustomScrollView → SliverAppBar → Row → Card → Column → showModalBottomSheet → showDialog → AlertDialog → ListView.
App bar: SliverAppBar(.
Companion parts: `lib/features/feed/presentation/screens/feed_post_card.dart`, `lib/features/feed/presentation/screens/feed_post_options.dart`, `lib/features/feed/presentation/screens/feed_comments.dart`, `lib/features/feed/presentation/screens/feed_comment_widgets.dart`.

### COMPONENT TREE

`FeedScreen`
├── `_FeedHeader`
├── `_QuickPostBar`
├── `_QuickActionBtn`
├── `_PostFab`
├── `_PostCard`
├── `_ActionButton`
├── `_RoleChip`
├── `_OptionsMenu`
├── `_CommentSheet`
├── `_CommentItem`
├── `_AvatarWidget`
├── `_PostSkeleton`
├── `_Bone`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `UserRole.professor`, `UserRole.teachingAssistant`, `avatarUrl`, `comment.content`, `comment.createdAt`, `content`, `fullName`, `name`, `post.content`, `post.createdAt`, `this.avatarUrl`, `this.name`, `title`, `url`.
Localized labels/helper/status strings found (1): `academic.error`: 'Error' / 'خطأ'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `commentsProvider`, `feedProvider`, `postRepositoryProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/error/app_error_mapper.dart`, `core/i18n/strings.g.dart`, `features/feed/data/repositories/post_repository.dart`, `features/feed/domain/models/post_model.dart`, `features/feed/presentation/providers/feed_provider.dart`, `features/feed/presentation/widgets/link_preview_widget.dart`, `features/feed/presentation/widgets/media_grid.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: forums.access, profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar SliverAppBar(; literal colors Color(0xFF0F172A), Color(0xFF10B981), Color(0xFF1E293B), Color(0xFF334155), Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFE2E8F0), Color(0xFFEF4444), Color(0xFFF1F5F9), Color(0xFFF59E0B), Color(0xFFF8FAFC), Color(0xFFF97316), Colors.black, Colors.grey, Colors.transparent, Colors.white; Theme.of reads 5; animations AnimatedBuilder, AnimatedContainer, AnimationController; images NetworkImage.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: MediaQuery; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 5; source color expressions: Color(0xFF0F172A), Color(0xFF10B981), Color(0xFF1E293B), Color(0xFF334155), Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFE2E8F0), Color(0xFFEF4444), Color(0xFFF1F5F9), Color(0xFFF59E0B), Color(0xFFF8FAFC), Color(0xFFF97316), Colors.black, Colors.grey, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, commentsProvider, feedProvider, postRepositoryProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping FEED. See evidence report.

## SCREEN: HOME-029

Current name: University management
Arabic title: إدارة الجامعة
English title: University management
Title key: `control.title`
Class: `ControlDashboardScreen`
File: `lib/features/home/presentation/screens/control_dashboard_screen.dart`
Route: `/control`

DOMAIN: home
PURPOSE: Provides the university control dashboard’s permission-gated entry points for academic management, enrollment/advising, schedules, and finance.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: students.advise, registration.review, students.assign_advisor, courses.manage, registration.manage, schedules.manage
ENTRY POINTS: `/control`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Provides the university control dashboard’s permission-gated entry points for academic management, enrollment/advising, schedules, and finance.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → ListView → Column → Row.
App bar: AppBar(.
Companion parts: none.

### COMPONENT TREE

`ControlDashboardScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `attendance`, `control.title`, `fullName`, `invoices.title`, `professor`, `registration.title`, `schedule.title`, `settings.title`, `t.attendance`, `title`.
Localized labels/helper/status strings found (11): `academic.academic_results`: 'Academic Results' / 'النتائج الأكاديمية'; `academic.course_management`: 'Course Management' / 'إدارة الدورة'; `academic.students`: 'Students' / 'طلاب'; `attendance.title`: 'Attendance Statistics' / 'إحصائيات الحضور'; `control.subtitle`: 'Your authorized academic and operational workspace' / 'مساحة العمل الأكاديمية والإدارية وفق صلاحياتك'; `control.title`: 'University management' / 'إدارة الجامعة'; `invoices.title`: 'Financial Invoices' / 'الفواتير والمالية'; `registration.title`: 'Course Registration' / 'التسجيل الأكاديمي'; `schedule.title`: 'Weekly Schedule' / 'جدول المحاضرات'; `settings.title`: 'Settings' / 'الإعدادات'; `students.horus_university`: 'Horus University' / 'جامعة حورس'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/route_guard.dart`, `core/theme/app_spacing.dart`, `shared/widgets/app_card.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: students.advise, registration.review, students.assign_advisor, courses.manage, registration.manage, schedules.manage. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(; literal colors none found; Theme.of reads 2; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: LayoutBuilder; runtime unknown.

### RTL / LTR

Localization keys: `academic.academic_results`, `academic.course_management`, `academic.students`, `attendance.title`, `control.subtitle`, `control.title`, `invoices.title`, `registration.title`, `schedule.title`, `settings.title`, `students.horus_university`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 2; source color expressions: none detected; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: HOME-030

Current name: Home
Arabic title: الرئيسية
English title: Home
Title key: `home.home`
Class: `HomeScreen`
File: `lib/features/home/presentation/screens/home_screen.dart`
Route: `/home`

DOMAIN: home
PURPOSE: Provides the authenticated role-dependent home shell and its primary tabs/shortcut sheet.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/home`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Provides the authenticated role-dependent home shell and its primary tabs/shortcut sheet.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: showModalBottomSheet → Column → Row → AppBar.
App bar: AppBar(.
Companion parts: none.

### COMPONENT TREE

`HomeScreen`
├── `_TabItem`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `control.title`, `messaging.title`, `title`.
Localized labels/helper/status strings found (6): `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'; `control.title`: 'University management' / 'إدارة الجامعة'; `extracted.dashboard`: 'Dashboard' / 'Dashboard'; `home.colleges`: 'Colleges' / 'الكليات'; `home.home`: 'Home' / 'الرئيسية'; `messaging.title`: 'Chats' / 'المحادثات'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/route_guard.dart`, `core/theme/style_provider.dart`, `features/feed/domain/models/post_model.dart`, `features/feed/presentation/screens/feed_screen.dart`, `features/onboarding/presentation/screens/colleges_screen.dart`, `features/students/presentation/screens/student_dashboard_screen.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Color(0xFF1E293B), Colors.black, Colors.blue, Colors.grey, Colors.orange, Colors.purple, Colors.transparent, Colors.white; Theme.of reads 1; animations AnimatedContainer, AnimatedOpacity, AnimatedScale, AnimationController; images Image.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: NavigationBar; runtime unknown.

### RTL / LTR

Localization keys: `academic.no_data`, `control.title`, `extracted.dashboard`, `home.colleges`, `home.home`, `messaging.title`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 1; source color expressions: Color(0xFF1E293B), Colors.black, Colors.blue, Colors.grey, Colors.orange, Colors.purple, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: MESS-031

Current name: Chats
Arabic title: المحادثات
English title: Chats
Title key: `messaging.title`
Class: `ConversationListScreen`
File: `lib/features/messaging/presentation/screens/conversation_list_screen.dart`
Route: `/conversations`

DOMAIN: messaging
PURPOSE: Lists conversations for the signed-in user, supports refresh/load-more, and opens a selected conversation thread.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: forums.access
ENTRY POINTS: `/conversations`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lists conversations for the signed-in user, supports refresh/load-more, and opens a selected conversation thread.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → Row → ListView → Column.
App bar: AppBar(.
Companion parts: none.

### COMPONENT TREE

`ConversationListScreen`
├── `_ConversationListPanel`
├── `_ConversationTile`
├── `_ConversationPlaceholder`
├── `_ConversationError`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `avatarUrl`, `content`, `conversation.title`, `fullName`, `messaging.title`, `title`.
Localized labels/helper/status strings found (8): `academic.groups`: 'Groups' / 'المجموعات'; `extracted.user`: 'User' / 'المستخدم'; `messaging.load_more`: 'Load more conversations' / 'تحميل محادثات أخرى'; `messaging.no_conversations`: 'Your conversations will appear here.' / 'ستظهر محادثاتك هنا.'; `messaging.refresh`: 'Refresh messages' / 'تحديث الرسائل'; `messaging.title`: 'Chats' / 'المحادثات'; `shared.error`: 'Error' / 'خطأ'; `shared.retry`: 'Retry' / 'أعد المحاولة'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `conversationRepositoryProvider`, `conversationsProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/theme/app_colors.dart`, `core/theme/app_spacing.dart`, `features/messaging/data/repositories/conversation_repository.dart`, `features/messaging/presentation/providers/conversation_provider.dart`, `features/messaging/presentation/screens/conversation_thread_screen.dart`, `features/shared/data/models/shared_records.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `shared.error`, `shared.retry`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: forums.access. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Colors.gold, Colors.navy, Colors.white; Theme.of reads 2; animations none detected; images NetworkImage.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: LayoutBuilder; runtime unknown.

### RTL / LTR

Localization keys: `academic.groups`, `extracted.user`, `messaging.load_more`, `messaging.no_conversations`, `messaging.refresh`, `messaging.title`, `shared.error`, `shared.retry`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 2; source color expressions: Colors.gold, Colors.navy, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, conversationRepositoryProvider, conversationsProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping MESSAGES. See evidence report.

## SCREEN: MESS-032

Current name: Conversation title: record title or participant
Arabic title: عنوان المحادثة: عنوان السجل أو المشارك
English title: Conversation title: record title or participant
Title key: `dynamic/hardcoded, see source evidence`
Class: `ConversationThreadScreen`
File: `lib/features/messaging/presentation/screens/conversation_thread_screen.dart`
Route: `/conversations/:conversationId`

DOMAIN: messaging
PURPOSE: Displays a conversation thread, loads earlier messages, composes/sends a message, and exposes message interaction.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: forums.access
ENTRY POINTS: `/conversations/:conversationId`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays a conversation thread, loads earlier messages, composes/sends a message, and exposes message interaction.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → Column → Row → RefreshIndicator → ListView.
App bar: AppBar(.
Companion parts: none.

### COMPONENT TREE

`ConversationThreadScreen`
├── `ConversationThreadView`
├── `_ConversationTitle`
├── `_MessageBubble`
├── `_MessageComposer`
├── `_MessageLoadError`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `conversation.title`, `fullName`, `last.createdAt`, `message`, `message.content`, `message.createdAt`, `this.message`, `title`.
Localized labels/helper/status strings found (11): `academic.groups`: 'Groups' / 'المجموعات'; `academic.send_message`: 'Send Message' / 'أرسل رسالة'; `extracted.user`: 'User' / 'المستخدم'; `messaging.load_older`: 'Load earlier messages' / 'تحميل رسائل أقدم'; `messaging.message_hint`: 'Write a message' / 'اكتب رسالة'; `messaging.no_messages`: 'No messages yet. Start the conversation.' / 'لا توجد رسائل بعد. ابدأ المحادثة.'; `messaging.refresh`: 'Refresh messages' / 'تحديث الرسائل'; `messaging.send_failed`: 'Your message could not be sent. Check your connection and try again.' / 'تعذر إرسال الرسالة. تحقق من الاتصال وحاول مجددًا.'; `messaging.unavailable`: 'This conversation is unavailable or you are no longer a member.' / 'هذه المحادثة غير متاحة أو لم تعد عضوًا فيها.'; `shared.error`: 'Error' / 'خطأ'; `shared.retry`: 'Retry' / 'أعد المحاولة'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `conversationProvider`, `conversationRepositoryProvider`, `conversationsProvider`, `messagesProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/app_colors.dart`, `core/theme/app_spacing.dart`, `features/messaging/data/repositories/conversation_repository.dart`, `features/messaging/presentation/providers/conversation_provider.dart`, `features/shared/data/models/shared_records.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `messaging.send_failed`, `messaging.unavailable`, `shared.error`, `shared.retry`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: forums.access. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Colors.navy, Colors.white; Theme.of reads 3; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.groups`, `academic.send_message`, `extracted.user`, `messaging.load_older`, `messaging.message_hint`, `messaging.no_messages`, `messaging.refresh`, `messaging.send_failed`, `messaging.unavailable`, `shared.error`, `shared.retry`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 3; source color expressions: Colors.navy, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, conversationProvider, conversationRepositoryProvider, conversationsProvider, messagesProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping MESSAGES. See evidence report.

## SCREEN: ONBO-033

Current name: Academic Staff
Arabic title: الهيئة التدريسية
English title: Academic Staff
Title key: `colleges.details.staff`
Class: `AcademicStaffScreen`
File: `lib/features/onboarding/presentation/screens/academic_staff_screen.dart`
Route: `/academic-staff`

DOMAIN: onboarding
PURPOSE: Lists academic staff for the selected college context.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/academic-staff`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lists academic staff for the selected college context.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Row → Column → showDialog.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`AcademicStaffScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `member.fullName`, `name`, `professor`, `title`.
Localized labels/helper/status strings found (2): `academic.error`: 'Error' / 'خطأ'; `colleges.details.staff`: 'Academic Staff' / 'الهيئة التدريسية'

### DATA SOURCES

Screen provider/controller references: `legacyCollegeStaffProvider`, `professorRepositoryProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/colleges/presentation/legacy_college_data.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.amber, Colors.black, Colors.blue, Colors.grey, Colors.orange, Colors.transparent, Colors.white; Theme.of reads 1; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `colleges.details.staff`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 1; source color expressions: Colors.amber, Colors.black, Colors.blue, Colors.grey, Colors.orange, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: legacyCollegeStaffProvider, professorRepositoryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: ONBO-034

Current name: College name: college.nameEn/nameAr
Arabic title: اسم الكلية: college.nameAr/nameEn
English title: College name: college.nameEn/nameAr
Title key: `dynamic/hardcoded, see source evidence`
Class: `CollegeDepartmentsScreen`
File: `lib/features/onboarding/presentation/screens/college_departments_screen.dart`
Route: `/college-departments`

DOMAIN: onboarding
PURPOSE: Lists departments belonging to the selected college and opens a department selection.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/college-departments`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lists departments belonging to the selected college and opens a department selection.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Column → Row → ListView.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`CollegeDepartmentsScreen`
├── `_DepartmentCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `college`, `content`, `department`, `name`, `this.college`, `this.department`, `this.name`.
Localized labels/helper/status strings found (1): `extracted.students`: 'Students' / 'الطلاب'

### DATA SOURCES

Screen provider/controller references: `institutionalRepositoryProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/institutional/data/models/institutional_models.dart`, `features/institutional/data/repositories/institutional_repository.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Colors.black, Colors.grey, Colors.white; Theme.of reads 8; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `extracted.students`; Arabic literals: YES; explicit Directionality/TextDirection: YES.

### LIGHT / DARK

Theme reads: 8; source color expressions: Colors.black, Colors.grey, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: institutionalRepositoryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: ONBO-035

Current name: College title: collegeData title callback
Arabic title: عنوان الكلية: دالة title في collegeData
English title: College title: collegeData title callback
Title key: `dynamic/hardcoded, see source evidence`
Class: `CollegeDetailsScreen`
File: `lib/features/onboarding/presentation/screens/college_details_screen.dart`
Route: `/college-details`

DOMAIN: onboarding
PURPOSE: Shows a selected college’s dean, department list, academic statistics, staff, and college description sections.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/college-details`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows a selected college’s dean, department list, academic statistics, staff, and college description sections.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Stack → Column → Row → ListView → GridView.
App bar: GlassSliverAppBar(.
Companion parts: `lib/features/onboarding/presentation/screens/college_details_sections.dart`, `lib/features/onboarding/presentation/screens/college_details_painter.dart`.

### COMPONENT TREE

`CollegeDetailsScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `college`, `content`, `dean.fullName`, `member.fullName`, `title`.
Localized labels/helper/status strings found (9): `academic.error`: 'Error' / 'خطأ'; `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'; `colleges.details.academic_statistics`: 'Academic Statistics' / 'الإحصائيات الأكاديمية'; `colleges.details.dean`: 'Dean of College' / 'عميد الكلية'; `colleges.details.dean_title`: 'The Dean' / 'العميد'; `colleges.details.departments`: 'Departments' / 'الأقسام العلمية'; `colleges.details.explore_majors`: 'Explore available majors' / 'استكشف التخصصات المتاحة'; `colleges.details.staff`: 'Academic Staff' / 'الهيئة التدريسية'; `colleges.details.view_all`: 'View All' / 'عرض الكل'

### DATA SOURCES

Screen provider/controller references: `legacyCollegeProvider`, `legacyCollegeStaffProvider`, `styleControllerProvider`.
Horus imports: `core/auth/roles.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/colleges/presentation/legacy_college_data.dart`, `features/profiles/data/models/directory_profile_model.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`, `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.blue, Colors.transparent, Colors.white; Theme.of reads 8; animations CustomPainter; images Image.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: grid widget; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `academic.no_data`, `colleges.details.academic_statistics`, `colleges.details.dean`, `colleges.details.dean_title`, `colleges.details.departments`, `colleges.details.explore_majors`, `colleges.details.staff`, `colleges.details.view_all`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 8; source color expressions: Colors.black, Colors.blue, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: legacyCollegeProvider, legacyCollegeStaffProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: ONBO-036

Current name: Our Faculties
Arabic title: كلياتنا
English title: Our Faculties
Title key: `onboarding.faculties_directory.title`
Class: `CollegesScreen`
File: `lib/features/onboarding/presentation/screens/colleges_screen.dart`
Route: `/colleges-selection`

DOMAIN: onboarding
PURPOSE: Displays the faculties directory and lets users enter a college portal.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/colleges-selection`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays the faculties directory and lets users enter a college portal.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → Column → Stack.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`CollegesScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `college`, `content`, `faculties_directory.title`, `title`.
Localized labels/helper/status strings found (2): `onboarding.faculties_directory.subtitle`: 'Discover Horus University portal.' / 'استكشف بوابة جامعة حورس الأكاديمية المتنوعة'; `onboarding.faculties_directory.title`: 'Our Faculties' / 'كلياتنا'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/constants/colleges_data.dart`, `core/i18n/strings.g.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Colors.black, Colors.grey, Colors.transparent, Colors.white; Theme.of reads 2; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: grid widget; runtime unknown.

### RTL / LTR

Localization keys: `onboarding.faculties_directory.subtitle`, `onboarding.faculties_directory.title`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 2; source color expressions: Colors.black, Colors.grey, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: ONBO-037

Current name: Department name from route model
Arabic title: اسم القسم من بيانات المسار
English title: Department name from route model
Title key: `dynamic/hardcoded, see source evidence`
Class: `DepartmentDetailScreen`
File: `lib/features/onboarding/presentation/screens/department_detail_screen.dart`
Route: `/department-detail`

DOMAIN: onboarding
PURPOSE: Shows a selected department’s head identity, staff/profile directory content, building and rating information where supplied.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/department-detail`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows a selected department’s head identity, staff/profile directory content, building and rating information where supplied.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Stack → Column → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`DepartmentDetailScreen`
├── `_HoDIdentityCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `createdAt`, `department`, `department.code`, `fullName`, `hod.avatarUrl`, `hod.fullName`, `name`, `this.department`, `title`.
Localized labels/helper/status strings found (1): `extracted.building`: 'Building' / 'مبنى'

### DATA SOURCES

Screen provider/controller references: `professorAverageRatingProvider`, `profileDirectoryProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/institutional/data/models/institutional_models.dart`, `features/profiles/data/models/directory_profile_model.dart`, `features/profiles/data/repositories/profile_directory_repository.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.amber, Colors.black, Colors.orangeAccent, Colors.transparent, Colors.white; Theme.of reads 0; animations CustomPainter; images NetworkImage.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `extracted.building`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Colors.amber, Colors.black, Colors.orangeAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: professorAverageRatingProvider, profileDirectoryProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: ONBO-038

Current name: Choose Your Language
Arabic title: اختر لغتك
English title: Choose Your Language
Title key: `onboarding.choose_language`
Class: `LanguageScreen`
File: `lib/features/onboarding/presentation/screens/language_screen.dart`
Route: `/language-selection`

DOMAIN: onboarding
PURPOSE: Lets the user choose the app language and continue through the onboarding settings flow.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/language-selection`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lets the user choose the app language and continue through the onboarding settings flow.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Stack → Column → GridView.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`LanguageScreen`
├── `_LanguageCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `message`, `this.title`, `title`, `widget.title`.
Localized labels/helper/status strings found (2): `onboarding.choose_language`: 'Choose Your Language' / 'اختر لغتك'; `onboarding.you_can_change_this_later_in_s`: 'You can change this later in Settings' / 'يمكنك تغيير هذا لاحقًا في الإعدادات'

### DATA SOURCES

Screen provider/controller references: none.
Horus imports: `core/i18n/strings.g.dart`, `features/shared/presentation/widgets/animated_mesh_background.dart`, `features/shared/presentation/widgets/glass_container.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Colors.black, Colors.white; Theme.of reads 3; animations AnimatedMeshBackground, AnimationController; images none detected.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: grid widget; runtime unknown.

### RTL / LTR

Localization keys: `onboarding.choose_language`, `onboarding.you_can_change_this_later_in_s`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 3; source color expressions: Colors.black, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: none. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: ONBO-039

Current name: Rate this Professional
Arabic title: Rate this Professional (hardcoded English)
English title: Rate this Professional
Title key: `hardcoded literal`
Class: `StaffRatingDetailScreen`
File: `lib/features/onboarding/presentation/screens/staff_rating_detail_screen.dart`
Route: `/staff-rating-detail`

DOMAIN: onboarding
PURPOSE: Shows a selected professional/staff profile and rating context; the source title is hardcoded in English.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: ratings.submit, grades.read
ENTRY POINTS: `/staff-rating-detail`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows a selected professional/staff profile and rating context; the source title is hardcoded in English.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Stack → Column → Row → Card.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`StaffRatingDetailScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `name`, `title`.
Localized labels/helper/status strings found (1): `academic.no_data`: 'No data available' / 'لا توجد بيانات متاحة'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.no_data`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: ratings.submit, grades.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.amber, Colors.black, Colors.blue, Colors.grey, Colors.orange, Colors.transparent, Colors.white; Theme.of reads 0; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.no_data`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Colors.amber, Colors.black, Colors.blue, Colors.grey, Colors.orange, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: ONBO-040

Current name: Choose Your App Style
Arabic title: اختر نمط التطبيق الخاص بك
English title: Choose Your App Style
Title key: `onboarding.choose_app_style`
Class: `StyleScreen`
File: `lib/features/onboarding/presentation/screens/style_screen.dart`
Route: `/ui-style-selection`

DOMAIN: onboarding
PURPOSE: Lets the user choose the Classic or Modern Glass app presentation style and persists the local style preference.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/ui-style-selection`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lets the user choose the Classic or Modern Glass app presentation style and persists the local style preference.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Stack → Column → Row.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`StyleScreen`
├── `_StyleCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `message`, `this.title`, `title`, `widget.title`.
Localized labels/helper/status strings found (8): `onboarding.almost_there_just_one_more_ste`: 'Almost there! Just one more step.' / 'تقريبا هناك! مجرد خطوة واحدة أخرى.'; `onboarding.choose_app_style`: 'Choose Your App Style' / 'اختر نمط التطبيق الخاص بك'; `onboarding.classic_solid`: 'Classic' / 'كلاسيكي'; `onboarding.high_performance_flat_solid_co`: 'High-performance flat solid colors' / 'ألوان صلبة مسطحة عالية الأداء'; `onboarding.modern_glass`: 'Modern Glass' / 'الزجاج الحديث'; `onboarding.premium_frosted_glass_blur_eff`: 'Premium frosted glass blur effect' / 'تأثير طمس زجاجي بلوري ممتاز'; `onboarding.recommended`: 'Recommended' / 'مُستَحسَن'; `onboarding.you_can_switch_styles_later_in`: 'You can switch styles later in Settings' / 'يمكنك تبديل الأنماط لاحقًا في الإعدادات'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/animated_mesh_background.dart`, `features/shared/presentation/widgets/glass_container.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Colors.amber, Colors.black, Colors.blueAccent, Colors.purpleAccent, Colors.white; Theme.of reads 3; animations AnimatedMeshBackground, AnimationController; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `onboarding.almost_there_just_one_more_ste`, `onboarding.choose_app_style`, `onboarding.classic_solid`, `onboarding.high_performance_flat_solid_co`, `onboarding.modern_glass`, `onboarding.premium_frosted_glass_blur_eff`, `onboarding.recommended`, `onboarding.you_can_switch_styles_later_in`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 3; source color expressions: Colors.amber, Colors.black, Colors.blueAccent, Colors.purpleAccent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: ONBO-041

Current name: Submit Rating
Arabic title: Submit Rating (hardcoded English)
English title: Submit Rating
Title key: `hardcoded literal`
Class: `SubmitRatingScreen`
File: `lib/features/onboarding/presentation/screens/submit_rating_screen.dart`
Route: `/submit-rating`

DOMAIN: onboarding
PURPOSE: Collects a staff rating submission; the source title is hardcoded in English.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: ratings.submit, grades.read
ENTRY POINTS: `/submit-rating`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Collects a staff rating submission; the source title is hardcoded in English.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`SubmitRatingScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `name`, `title`.
Localized labels/helper/status strings found (0): none via generated translation getter

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: ratings.submit, grades.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.amber, Colors.blue, Colors.grey, Colors.orange, Colors.transparent, Colors.white; Theme.of reads 0; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: none; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Colors.amber, Colors.blue, Colors.grey, Colors.orange, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: ONBO-042

Current name: Choose Your Theme
Arabic title: اختر الموضوع الخاص بك
English title: Choose Your Theme
Title key: `onboarding.choose_app_theme`
Class: `ThemeScreen`
File: `lib/features/onboarding/presentation/screens/theme_screen.dart`
Route: `/theme-selection`

DOMAIN: onboarding
PURPOSE: Lets the user choose light or dark theme and persists the local theme preference.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/theme-selection`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lets the user choose light or dark theme and persists the local theme preference.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Stack → Column → Row.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`ThemeScreen`
├── `_ThemeCard`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `message`, `this.title`, `title`, `widget.title`.
Localized labels/helper/status strings found (4): `onboarding.choose_app_theme`: 'Choose Your Theme' / 'اختر الموضوع الخاص بك'; `onboarding.dark_mode`: 'Dark Mode' / 'الوضع المظلم'; `onboarding.light_mode`: 'Light Mode' / 'وضع الضوء'; `onboarding.select_the_lighting_that_suits`: 'Select the lighting that suits you best' / 'اختر الإضاءة التي تناسبك'

### DATA SOURCES

Screen provider/controller references: `themeControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/theme/theme_provider.dart`, `features/shared/presentation/widgets/animated_mesh_background.dart`, `features/shared/presentation/widgets/glass_container.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Colors.black, Colors.white; Theme.of reads 3; animations AnimatedMeshBackground, AnimationController; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `onboarding.choose_app_theme`, `onboarding.dark_mode`, `onboarding.light_mode`, `onboarding.select_the_lighting_that_suits`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 3; source color expressions: Colors.black, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: themeControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: SETT-043

Current name: About App
Arabic title: حول التطبيق
English title: About App
Title key: `settings.about_app`
Class: `AboutScreen`
File: `lib/features/settings/presentation/screens/about_screen.dart`
Route: `/about`

DOMAIN: settings
PURPOSE: Shows Horus/about metadata including developer, backend, platform, and university information.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/about`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows Horus/about metadata including developer, backend, platform, and university information.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`AboutScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `title`.
Localized labels/helper/status strings found (7): `settings.about_app`: 'About App' / 'حول التطبيق'; `settings.backend`: 'Backend' / 'الخلفية'; `settings.developer`: 'Developer' / 'المطور'; `settings.horus_university`: 'Horus University - Egypt' / 'جامعة حورس – مصر'; `settings.hue_portal_is_a_comprehensive_`: 'Horus Portal is a comprehensive smart university management system.' / 'بوابة حورس هي نظام إدارة جامعي ذكي شامل.'; `settings.platform`: 'Platform' / 'منصة'; `settings.university`: 'Horus University' / 'جامعة حورس'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.transparent; Theme.of reads 7; animations none detected; images Image.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `settings.about_app`, `settings.backend`, `settings.developer`, `settings.horus_university`, `settings.hue_portal_is_a_comprehensive_`, `settings.platform`, `settings.university`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 7; source color expressions: Colors.transparent; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping PROFILE / MORE. See evidence report.

## SCREEN: SETT-044

Current name: Change Password
Arabic title: تغيير كلمة المرور
English title: Change Password
Title key: `settings.change_password`
Class: `ChangePasswordScreen`
File: `lib/features/settings/presentation/screens/change_password_screen.dart`
Route: `/change-password`

DOMAIN: settings
PURPOSE: Collects a new password and confirmation, validates them, and requests an authenticated password change.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: `/change-password`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Collects a new password and confirmation, validates them, and requests an authenticated password change.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`ChangePasswordScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `title`.
Localized labels/helper/status strings found (8): `settings.change_password`: 'Change Password' / 'تغيير كلمة المرور'; `settings.confirm_password`: 'Confirm Password' / 'تأكيد كلمة المرور'; `settings.enter_your_new_password`: 'Enter your new password below' / 'أدخل كلمة المرور الجديدة أدناه'; `settings.new_password`: 'New Password' / 'كلمة المرور الجديدة'; `settings.password_changed_successfully`: 'Password changed successfully' / 'تم تغيير كلمة المرور بنجاح'; `settings.password_must_be_at_least_6_ch`: 'Password must be at least 6 characters' / 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل'; `settings.passwords_do_not_match`: 'Passwords do not match' / 'كلمات المرور غير متطابقة'; `settings.please_fill_all_fields`: 'Please fill all fields' / 'يرجى ملء جميع الحقول'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `styleControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/error/app_error_mapper.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `settings.password_changed_successfully`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.self_edit. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.green, Colors.red, Colors.transparent, Colors.white; Theme.of reads 5; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `settings.change_password`, `settings.confirm_password`, `settings.enter_your_new_password`, `settings.new_password`, `settings.password_changed_successfully`, `settings.password_must_be_at_least_6_ch`, `settings.passwords_do_not_match`, `settings.please_fill_all_fields`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 5; source color expressions: Colors.green, Colors.red, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping PROFILE / MORE. See evidence report.

## SCREEN: SETT-045

Current name: Privacy Policy
Arabic title: سياسة الخصوصية
English title: Privacy Policy
Title key: `settings.privacy_policy`
Class: `PrivacyPolicyScreen`
File: `lib/features/settings/presentation/screens/privacy_policy_screen.dart`
Route: `/privacy-policy`

DOMAIN: settings
PURPOSE: Displays the privacy policy and its last-updated date.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/privacy-policy`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays the privacy policy and its last-updated date.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`PrivacyPolicyScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `email`, `name`, `phone`, `title`.
Localized labels/helper/status strings found (2): `settings.last_updated_february_2026`: 'Last updated: February 2026' / 'آخر تحديث: فبراير 2026'; `settings.privacy_policy`: 'Privacy Policy' / 'سياسة الخصوصية'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.transparent; Theme.of reads 5; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `settings.last_updated_february_2026`, `settings.privacy_policy`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 5; source color expressions: Colors.transparent; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping PROFILE / MORE. See evidence report.

## SCREEN: SETT-046

Current name: Profile
Arabic title: الملف الشخصي
English title: Profile
Title key: `settings.edit_profile`
Class: `ProfileScreen`
File: `lib/features/settings/presentation/screens/profile_screen.dart`
Route: `/profile`

DOMAIN: settings
PURPOSE: Displays and edits the signed-in user profile, including avatar and personal/account fields.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: `/profile`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays and edits the signed-in user profile, including avatar and personal/account fields.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: showModalBottomSheet → Column → Row → CustomScrollView → SliverAppBar → Stack → Form.
App bar: SliverAppBar(.
Companion parts: `lib/features/settings/presentation/screens/profile_editing_sections.dart`, `lib/features/settings/presentation/screens/profile_display_sections.dart`, `lib/features/settings/presentation/screens/profile_fields.dart`.

### COMPONENT TREE

`ProfileScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `LucideIcons.phone`, `TextInputType.phone`, `avatarUrl`, `content`, `email`, `extracted.email`, `fullName`, `phone`, `title`.
Localized labels/helper/status strings found (19): `extracted.about_me`: 'About Me' / 'نبذة شخصية'; `extracted.account_info`: 'Account Info' / 'معلومات الحساب'; `extracted.account_status`: 'Account Status' / 'حالة الحساب'; `extracted.active`: 'Active' / 'نشط'; `extracted.change_profile_photo`: 'Change Profile Photo' / 'تغيير الصورة الشخصية'; `extracted.choose_from_gallery`: 'Choose from Gallery' / 'اختيار من المعرض'; `extracted.email`: 'Email' / 'البريد الإلكتروني'; `extracted.full_name`: 'Full Name' / 'الاسم الكامل'; `extracted.national_id`: 'National ID' / 'رقم الهوية'; `extracted.personal_info`: 'Personal Info' / 'المعلومات الشخصية'; `extracted.phone_number`: 'Phone Number' / 'رقم الجوال'; `extracted.remove_photo`: 'Remove Photo' / 'حذف الصورة'; `extracted.required`: 'Required' / 'مطلوب'; `extracted.role`: 'Role' / 'الدور'; `extracted.save`: 'Save' / 'حفظ'; `extracted.save_changes`: 'Save Changes' / 'حفظ التغييرات'; `extracted.take_photo`: 'Take Photo' / 'التقاط صورة'; `extracted.user`: 'User' / 'المستخدم'; `extracted.write_something_about_yourself`: 'Write something about yourself...' / 'اكتب نبذة عن نفسك...'

### DATA SOURCES

Screen provider/controller references: `ImageProvider`, `authControllerProvider`, `avatarProvider`, `styleControllerProvider`, `supabaseClientProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/config/supabase_client.dart`, `core/error/app_error_mapper.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `extracted.active`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.self_edit. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar SliverAppBar(; literal colors Color(0xFF0D1B2A), Color(0xFF10B981), Color(0xFF12122A), Color(0xFF1A0533), Color(0xFF1E1E3A), Color(0xFF6366F1), Colors.amberAccent, Colors.black, Colors.blueAccent, Colors.greenAccent, Colors.pinkAccent, Colors.red, Colors.redAccent, Colors.tealAccent, Colors.transparent, Colors.white; Theme.of reads 28; animations AnimatedBuilder, AnimationController; images ImageProvider, NetworkImage.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `extracted.about_me`, `extracted.account_info`, `extracted.account_status`, `extracted.active`, `extracted.change_profile_photo`, `extracted.choose_from_gallery`, `extracted.email`, `extracted.full_name`, `extracted.national_id`, `extracted.personal_info`, `extracted.phone_number`, `extracted.remove_photo`, `extracted.required`, `extracted.role`, `extracted.save`, `extracted.save_changes`, `extracted.take_photo`, `extracted.user`, `extracted.write_something_about_yourself`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 28; source color expressions: Color(0xFF0D1B2A), Color(0xFF10B981), Color(0xFF12122A), Color(0xFF1A0533), Color(0xFF1E1E3A), Color(0xFF6366F1), Colors.amberAccent, Colors.black, Colors.blueAccent, Colors.greenAccent, Colors.pinkAccent, Colors.red, Colors.redAccent, Colors.tealAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: ImageProvider, authControllerProvider, avatarProvider, styleControllerProvider, supabaseClientProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping PROFILE / MORE. See evidence report.

## SCREEN: SETT-047

Current name: Settings
Arabic title: الإعدادات
English title: Settings
Title key: `settings.title`
Class: `SettingsScreen`
File: `lib/features/settings/presentation/screens/settings_screen.dart`
Route: `/settings`

DOMAIN: settings
PURPOSE: Groups account, appearance, language, notifications, battery/performance, help/support, and logout settings.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: `/settings`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Groups account, appearance, language, notifications, battery/performance, help/support, and logout settings.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → SliverAppBar → Stack → SingleChildScrollView → Column → Row → showModalBottomSheet.
App bar: SliverAppBar(.
Companion parts: `lib/features/settings/presentation/screens/settings_screen_sections.dart`, `lib/features/settings/presentation/screens/settings_screen_items.dart`, `lib/features/settings/presentation/screens/settings_screen_dialogs.dart`, `lib/features/settings/presentation/screens/settings_screen_preferences.dart`, `lib/features/settings/presentation/screens/settings_screen_painter.dart`.

### COMPONENT TREE

`SettingsScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `LucideIcons.phone`, `avatarUrl`, `code`, `content`, `email`, `fullName`, `message`, `title`.
Localized labels/helper/status strings found (52): `extracted.about`: 'About' / 'حول التطبيق'; `extracted.about_app`: 'About App' / 'حول التطبيق'; `extracted.account`: 'Account' / 'بيانات الحساب'; `extracted.app_language`: 'App Language' / 'لغة التطبيق'; `extracted.app_notifications`: 'App Notifications' / 'إشعارات التطبيق'; `extracted.appearance`: 'Appearance' / 'المظهر'; `extracted.battery_saver_mode`: 'Battery Saver Mode' / 'وضع توفير البطارية'; `extracted.call_hotline`: 'Call Hotline' / 'خط الدعم الساخن'; `extracted.chat_with_us_on_whatsapp`: 'Chat with us on WhatsApp' / 'تواصل معنا عبر واتساب'; `extracted.current_classic_design`: 'Current: Classic Design' / 'الحالي: التصميم الكلاسيكي'; `extracted.current_glass_design`: 'Current: Glass Design' / 'الحالي: تصميم الزجاج'; `extracted.dark_mode`: 'Dark Mode' / 'الوضع المظلم'; `extracted.disable_complex_visual_effects`: 'Disable complex visual effects' / 'تعطيل التأثيرات البصرية لأداء أفضل'; `extracted.edit_profile`: 'Edit Profile' / 'تعديل الملف الشخصي'; `extracted.email_support`: 'Email Support' / 'البريد الإلكتروني'; `extracted.get_help_and_resolve_any_issues`: 'Get help and resolve any issues' / 'تواصل معنا لحل أي مشكلة'; `extracted.how_can_we_help_you`: 'How can we help you?' / 'كيف يمكننا مساعدتك؟'; `extracted.language_region`: 'Language & Region' / 'اللغة والمنطقة'; `extracted.log_out`: 'Log Out' / 'تسجيل الخروج'; `extracted.notification_center`: 'Notification Center' / 'مركز الإشعارات'; `extracted.notifications`: 'Notifications' / 'الإشعارات'; `extracted.notifications_are_active`: 'Notifications are active' / 'الإشعارات مفعّلة'; `extracted.notifications_are_off`: 'Notifications are off' / 'الإشعارات موقوفة'; `extracted.password_recovery`: 'Password Recovery' / 'استعادة كلمة المرور'; `extracted.privacy_policy`: 'Privacy Policy' / 'سياسة الخصوصية'; `extracted.rate_the_app`: 'Rate the App' / 'تقييم التطبيق'; `extracted.send_a_test_notification`: 'Send a test notification' / 'إرسال إشعار تجريبي'; `extracted.send_feedback`: 'Send Feedback' / 'إرسال ملاحظة'

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`, `lowPerformanceControllerProvider`, `styleControllerProvider`, `themeControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/locale_preferences.dart`, `core/i18n/strings.g.dart`, `core/theme/low_performance_provider.dart`, `core/theme/style_provider.dart`, `core/theme/theme_provider.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `extracted.notifications_are_active`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.self_edit. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar SliverAppBar(; literal colors Color(0xFF0D1B2A), Color(0xFF10B981), Color(0xFF12122A), Color(0xFF1A0533), Color(0xFF1E1E3A), Color(0xFF4F46E5), Color(0xFF6366F1), Color(0xFF7C3AED), Color(0xFF8B5CF6), Colors.amberAccent, Colors.black, Colors.blueAccent, Colors.cyanAccent, Colors.greenAccent, Colors.grey, Colors.orangeAccent, Colors.pinkAccent, Colors.redAccent, Colors.tealAccent, Colors.transparent, Colors.white; Theme.of reads 40; animations AnimatedBuilder, AnimationController, CustomPainter; images NetworkImage.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: MediaQuery; runtime unknown.

### RTL / LTR

Localization keys: `extracted.about`, `extracted.about_app`, `extracted.account`, `extracted.app_language`, `extracted.app_notifications`, `extracted.appearance`, `extracted.battery_saver_mode`, `extracted.call_hotline`, `extracted.chat_with_us_on_whatsapp`, `extracted.current_classic_design`, `extracted.current_glass_design`, `extracted.dark_mode`, `extracted.disable_complex_visual_effects`, `extracted.edit_profile`, `extracted.email_support`, `extracted.get_help_and_resolve_any_issues`, `extracted.how_can_we_help_you`, `extracted.kSwitch`, `extracted.language_region`, `extracted.log_out`, `extracted.notification_center`, `extracted.notifications`, `extracted.notifications_are_active`, `extracted.notifications_are_off`, `extracted.password_recovery`, `extracted.privacy_policy`, `extracted.rate_the_app`, `extracted.send_a_test_notification`, `extracted.send_feedback`, `extracted.send_password_recovery_link_to_your_emai`, `extracted.share_your_thoughts_to_help_improve_the`, `extracted.submit_feedback`, `extracted.support_center`, `extracted.support_feedback`, `extracted.terms_and_rules_for_data_usage`, `extracted.test_notification`, `extracted.test_notification_sent`, `extracted.thank_you_feedback_submitted`, `extracted.thank_you_for_your_support`, `extracted.toggle_between_dark_and_light_mode`, `extracted.ui_style`, `extracted.update_your_personal_info_and_photo`, `extracted.version_details_and_developer_info`, `extracted.view_all_your_notifications`, `extracted.write_your_feedback_here`, `extracted.your_opinion_helps_us_improve`, `extracted.your_support_matters`, `settings.deutsch`, `settings.dynamic_val`, `settings.messages.changing_language`, `settings.messages.rebuilding_design`, `settings.select_app_language`, `settings.user`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 40; source color expressions: Color(0xFF0D1B2A), Color(0xFF10B981), Color(0xFF12122A), Color(0xFF1A0533), Color(0xFF1E1E3A), Color(0xFF4F46E5), Color(0xFF6366F1), Color(0xFF7C3AED), Color(0xFF8B5CF6), Colors.amberAccent, Colors.black, Colors.blueAccent, Colors.cyanAccent, Colors.greenAccent, Colors.grey, Colors.orangeAccent, Colors.pinkAccent, Colors.redAccent, Colors.tealAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider, lowPerformanceControllerProvider, styleControllerProvider, themeControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping PROFILE / MORE. See evidence report.

## SCREEN: SHAR-048

Current name: Forums
Arabic title: المنتديات
English title: Forums
Title key: `shared.forums`
Class: `ForumsScreen`
File: `lib/features/shared/presentation/screens/forums_screen.dart`
Route: `/forums`

DOMAIN: shared
PURPOSE: Lists available forums and their member/thread summary information.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: forums.access
ENTRY POINTS: `/forums`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lists available forums and their member/thread summary information.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`ForumsScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `item.name`, `name`, `title`.
Localized labels/helper/status strings found (4): `shared.error`: 'Error' / 'خطأ'; `shared.forums`: 'Forums' / 'المنتديات'; `shared.members`: 'Members' / 'أعضاء'; `shared.threads`: 'Threads' / 'المواضيع'

### DATA SOURCES

Screen provider/controller references: `forumsProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/data/shared_data_providers.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `shared.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: forums.access. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.transparent, Colors.white; Theme.of reads 7; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `shared.error`, `shared.forums`, `shared.members`, `shared.threads`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 7; source color expressions: Colors.black, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: forumsProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: SHAR-049

Current name: Notifications
Arabic title: إشعارات
English title: Notifications
Title key: `shared.notifications`
Class: `NotificationsScreen`
File: `lib/features/shared/presentation/screens/notifications_screen.dart`
Route: `/notifications`

DOMAIN: shared
PURPOSE: Lists notifications and exposes notification read actions.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: notifications.read
ENTRY POINTS: `/notifications`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lists notifications and exposes notification read actions.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row → Card.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`NotificationsScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `note.message`, `note.title`, `title`.
Localized labels/helper/status strings found (3): `academic.error`: 'Error' / 'خطأ'; `shared.no_notifications_yet`: 'No Notifications Yet' / 'لا توجد إخطارات حتى الآن'; `shared.notifications`: 'Notifications' / 'إشعارات'

### DATA SOURCES

Screen provider/controller references: `notificationControllerProvider`, `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/data/notification_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `academic.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: notifications.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.blue, Colors.green, Colors.grey, Colors.orange, Colors.red, Colors.transparent, Colors.white; Theme.of reads 3; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `academic.error`, `shared.no_notifications_yet`, `shared.notifications`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 3; source color expressions: Colors.blue, Colors.green, Colors.grey, Colors.orange, Colors.red, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: notificationControllerProvider, styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: SHAR-050

Current name: Runtime title argument
Arabic title: عنوان يمرر وقت التشغيل
English title: Runtime title argument
Title key: `shared.coming_soon`
Class: `PlaceholderScreen`
File: `lib/features/shared/presentation/screens/placeholder_screen.dart`
Route: `—`

DOMAIN: shared
PURPOSE: Generic feature placeholder that displays the supplied title and a localized “coming soon” message; no route declaration references it.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `—`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Generic feature placeholder that displays the supplied title and a localized “coming soon” message; no route declaration references it.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → Column.
App bar: AppBar(.
Companion parts: none.

### COMPONENT TREE

`PlaceholderScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `this.title`, `title`.
Localized labels/helper/status strings found (2): `shared.coming_soon`: 'Coming Soon' / 'قريباً'; `shared.this_feature_is_under_developm`: 'This feature is under development' / 'هذه الميزة قيد التطوير'

### DATA SOURCES

Screen provider/controller references: none.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Colors.transparent; Theme.of reads 3; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `shared.coming_soon`, `shared.this_feature_is_under_developm`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 3; source color expressions: Colors.transparent; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: none. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: SHAR-051

Current name: Security
Arabic title: حماية
English title: Security
Title key: `shared.security`
Class: `SecurityScreen`
File: `lib/features/shared/presentation/screens/security_screen.dart`
Route: `/biometrics`

DOMAIN: shared
PURPOSE: Shows security-related options for biometric login, two-factor information, password change, and active-device/session management.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: `/biometrics`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows security-related options for biometric login, two-factor information, password change, and active-device/session management.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`SecurityScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `title`.
Localized labels/helper/status strings found (11): `shared.authentication`: 'Authentication' / 'المصادقة'; `shared.biometric_login`: 'Biometric Login' / 'تسجيل الدخول البيومتري'; `shared.change_password`: 'Change Password' / 'تغيير كلمة المرور'; `shared.device_management`: 'Device Management' / 'إدارة الجهاز'; `shared.manage_logged_in_devices`: 'Manage logged-in devices' / 'إدارة الأجهزة التي تم تسجيل الدخول إليها'; `shared.protect_account_with_2fa`: 'Protect account with 2FA' / 'حماية الحساب باستخدام 2FA'; `shared.security`: 'Security' / 'حماية'; `shared.twofactor_auth`: 'Two-Factor Authentication' / 'المصادقة الثنائية'; `shared.update_your_login_credentials`: 'Update your login credentials' / 'قم بتحديث بيانات اعتماد تسجيل الدخول الخاصة بك'; `shared.use_fingerprint_or_face_id`: 'Use fingerprint or Face ID' / 'استخدام بصمة الإصبع أو Face ID'; `shared.view_active_sessions`: 'View Active Sessions' / 'عرض الجلسات النشطة'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `shared.view_active_sessions`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.self_edit. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.transparent, Colors.white; Theme.of reads 9; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `shared.authentication`, `shared.biometric_login`, `shared.change_password`, `shared.device_management`, `shared.manage_logged_in_devices`, `shared.protect_account_with_2fa`, `shared.security`, `shared.twofactor_auth`, `shared.update_your_login_credentials`, `shared.use_fingerprint_or_face_id`, `shared.view_active_sessions`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 9; source color expressions: Colors.black, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: SHAR-052

Current name: Active Sessions
Arabic title: الجلسات النشطة
English title: Active Sessions
Title key: `shared.active_sessions`
Class: `SessionsScreen`
File: `lib/features/shared/presentation/screens/sessions_screen.dart`
Route: `/sessions`

DOMAIN: shared
PURPOSE: Lists the user’s active sessions/devices and allows session revocation.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.self_edit
ENTRY POINTS: `/sessions`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Lists the user’s active sessions/devices and allows session revocation.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Row → Column.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`SessionsScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `title`.
Localized labels/helper/status strings found (4): `shared.active_sessions`: 'Active Sessions' / 'الجلسات النشطة'; `shared.device`: 'Device' / 'جهاز'; `shared.error`: 'Error' / 'خطأ'; `shared.logout`: 'Log Out' / 'تسجيل الخروج'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`, `userSessionsProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/data/shared_data_providers.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `shared.active_sessions`, `shared.error`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.self_edit. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.red, Colors.transparent, Colors.white; Theme.of reads 6; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `shared.active_sessions`, `shared.device`, `shared.error`, `shared.logout`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 6; source color expressions: Colors.black, Colors.red, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider, userSessionsProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: SHAR-053

Current name: Support
Arabic title: يدعم
English title: Support
Title key: `shared.support`
Class: `SupportScreen`
File: `lib/features/shared/presentation/screens/support_screen.dart`
Route: `/support`

DOMAIN: shared
PURPOSE: Shows support contact channels including hotline, email, library, financial aid, and student affairs.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: support.submit
ENTRY POINTS: `/support`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows support contact channels including hotline, email, library, financial aid, and student affairs.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`SupportScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `LucideIcons.phone`, `content`, `title`.
Localized labels/helper/status strings found (7): `shared.call_hotline`: 'Call Hotline' / 'اتصل بالخط الساخن'; `shared.contact_us`: 'Contact Us' / 'اتصل بنا'; `shared.email_support`: 'Email Support' / 'دعم البريد الإلكتروني'; `shared.financial_aid`: 'Financial Aid' / 'المساعدات المالية'; `shared.library`: 'Library' / 'مكتبة'; `shared.student_affairs`: 'Student Affairs' / 'شؤون الطلاب'; `shared.support`: 'Support' / 'يدعم'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: support.submit. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.transparent, Colors.white; Theme.of reads 7; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: grid widget; runtime unknown.

### RTL / LTR

Localization keys: `shared.call_hotline`, `shared.contact_us`, `shared.email_support`, `shared.financial_aid`, `shared.library`, `shared.student_affairs`, `shared.support`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 7; source color expressions: Colors.black, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: SHAR-054

Current name: Please Wait...
Arabic title: انتظر من فضلك...
English title: Please Wait...
Title key: `shared.please_wait`
Class: `TransitionScreen`
File: `lib/features/shared/presentation/screens/transition_screen.dart`
Route: `/transition`

DOMAIN: shared
PURPOSE: Displays a branded transition/wait state while routing onward.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/transition`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays a branded transition/wait state while routing onward.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Stack → Column.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`TransitionScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `message`, `oldWidget.message`, `this.message`, `widget.message`.
Localized labels/helper/status strings found (1): `shared.please_wait`: 'Please Wait...' / 'انتظر من فضلك...'

### DATA SOURCES

Screen provider/controller references: none.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `features/shared/presentation/widgets/animated_mesh_background.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Colors.white; Theme.of reads 2; animations AnimatedMeshBackground; images Image.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `shared.please_wait`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 2; source color expressions: Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: none. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: SHAR-055

Current name: Tutorials
Arabic title: دروس
English title: Tutorials
Title key: `shared.tutorials`
Class: `TutorialsScreen`
File: `lib/features/shared/presentation/screens/tutorials_screen.dart`
Route: `/tutorials`

DOMAIN: shared
PURPOSE: Displays tutorial content/entry points.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: profiles.read
ENTRY POINTS: `/tutorials`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays tutorial content/entry points.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: CustomScrollView → GlassSliverAppBar → Column → Row.
App bar: GlassSliverAppBar(.
Companion parts: none.

### COMPONENT TREE

`TutorialsScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `content`, `title`.
Localized labels/helper/status strings found (1): `shared.tutorials`: 'Tutorials' / 'دروس'

### DATA SOURCES

Screen provider/controller references: `styleControllerProvider`.
Horus imports: `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `core/theme/style_provider.dart`, `features/shared/presentation/widgets/glass_app_bar.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: profiles.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar GlassSliverAppBar(; literal colors Colors.black, Colors.blue, Colors.transparent, Colors.white; Theme.of reads 5; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

MOBILE_ONLY_SOURCE; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `shared.tutorials`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 5; source color expressions: Colors.black, Colors.blue, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: styleControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SHARED. See evidence report.

## SCREEN: SPLA-056

Current name: HORUS
Arabic title: HORUS (brand mark, no Arabic title)
English title: HORUS
Title key: `hardcoded brand text`
Class: `SplashScreen`
File: `lib/features/splash/presentation/screens/splash_screen.dart`
Route: `/splash`

DOMAIN: splash
PURPOSE: Shows the animated launch splash and delegates authenticated destination selection to auth/router state.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/splash`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Shows the animated launch splash and delegates authenticated destination selection to auth/router state.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Stack → Column.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`SplashScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: no common model field identifier detected.
Localized labels/helper/status strings found (0): none via generated translation getter

### DATA SOURCES

Screen provider/controller references: `authControllerProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/router/route_guard.dart`, `features/shared/presentation/widgets/animated_mesh_background.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Colors.black, Colors.white; Theme.of reads 4; animations AnimatedMeshBackground; images Image.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: none; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 4; source color expressions: Colors.black, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: authControllerProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping SYSTEM. See evidence report.

## SCREEN: STUD-057

Current name: Smart Digital ID
Arabic title: الهوية الرقمية الذكية
English title: Smart Digital ID
Title key: `students.smart_digital_id`
Class: `DigitalIDScreen`
File: `lib/features/students/presentation/screens/digital_id_screen.dart`
Route: `/digital-id`

DOMAIN: students
PURPOSE: Displays the student’s digital identity card, status/identity fields and access-log concepts, with share/copy/download interactions.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: courses.enroll
ENTRY POINTS: `/digital-id`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Displays the student’s digital identity card, status/identity fields and access-log concepts, with share/copy/download interactions.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: AppBar → SingleChildScrollView → Column → ListView → Row → GridView → showModalBottomSheet → Stack.
App bar: AppBar(.
Companion parts: `lib/features/students/presentation/screens/digital_id_screen_sections.dart`, `lib/features/students/presentation/screens/digital_id_card_interaction.dart`, `lib/features/students/presentation/screens/digital_id_card_front.dart`, `lib/features/students/presentation/screens/digital_id_card_patterns.dart`, `lib/features/students/presentation/screens/digital_id_card_back.dart`.

### COMPONENT TREE

`DigitalIDScreen`
├── `_Interactive3DCard`
├── `_FrontCard`
├── `_OrganicPattern`
├── `_BackCard`
├── `_ShareOption`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `college`, `department`, `fullName`, `gpa`, `name`, `studentId`, `students.gpa`, `students.status`, `title`.
Localized labels/helper/status strings found (18): `students.access_logs`: 'Access Logs' / 'سجلات الوصول'; `students.active`: 'Active' / 'نشيط'; `students.copy`: 'Copy' / 'ينسخ'; `students.download`: 'Download' / 'تحميل'; `students.gpa`: 'GPA' / 'المعدل التراكمي'; `students.horus_university_1`: 'Horus University' / 'جامعة حورس'; `students.id_no`: 'ID No.' / 'رقم الهوية'; `students.id_unavailable`: 'Digital ID details are not available for this account.' / 'بيانات الهوية الرقمية غير متاحة لهذا الحساب.'; `students.identity_active_secure`: 'Identity Active & Secure' / 'الهوية نشطة وآمنة'; `students.level`: 'Level' / 'مستوى'; `students.nfc_pass`: 'NFC Pass' / 'ممر NFC'; `students.offline_copy`: 'Offline Copy' / 'نسخة دون اتصال'; `students.scan_for_secure_access`: 'Scan for Secure Access' / 'المسح للوصول الآمن'; `students.send`: 'Send' / 'يرسل'; `students.settings`: 'Settings' / 'إعدادات'; `students.share_identity`: 'Share Identity' / 'مشاركة الهوية'; `students.smart_digital_id`: 'Smart Digital ID' / 'الهوية الرقمية الذكية'; `students.status`: 'Status' / 'حالة'

### DATA SOURCES

Screen provider/controller references: `academicSummaryProvider`, `authControllerProvider`, `legacyCollegeDepartmentsProvider`, `legacyCollegeProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `core/router/back_navigation.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/colleges/presentation/legacy_college_data.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`, `features/students/data/digital_id_theme_repository.dart`, `features/students/domain/models/digital_id_theme.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: `students.active`, `students.id_unavailable`, `students.identity_active_secure`. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: courses.enroll. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar AppBar(; literal colors Color(0xFF0F172A), Colors.black, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.purpleAccent, Colors.tealAccent, Colors.transparent, Colors.white; Theme.of reads 0; animations AnimatedBuilder, AnimatedContainer, AnimatedSwitcher, AnimationController, CustomPainter; images none detected.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: MediaQuery, LayoutBuilder, grid widget; runtime unknown.

### RTL / LTR

Localization keys: `students.access_logs`, `students.active`, `students.copy`, `students.download`, `students.gpa`, `students.horus_university_1`, `students.id_no`, `students.id_unavailable`, `students.identity_active_secure`, `students.level`, `students.nfc_pass`, `students.offline_copy`, `students.scan_for_secure_access`, `students.send`, `students.settings`, `students.share_identity`, `students.smart_digital_id`, `students.status`; Arabic literals: YES; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 0; source color expressions: Color(0xFF0F172A), Colors.black, Colors.blueAccent, Colors.greenAccent, Colors.orangeAccent, Colors.purpleAccent, Colors.tealAccent, Colors.transparent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: academicSummaryProvider, authControllerProvider, legacyCollegeDepartmentsProvider, legacyCollegeProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping PROFILE / MORE. See evidence report.

## SCREEN: STUD-058

Current name: Student Dashboard
Arabic title: لوحة تحكم الطالب
English title: Student Dashboard
Title key: `students.dashboard_title`
Class: `DashboardScreen`
File: `lib/features/students/presentation/screens/student_dashboard_screen.dart`
Route: `/dashboard`

DOMAIN: students
PURPOSE: Aggregates student academic summary and shortcut groups for grades/transcript, courses, attendance, schedules, registration/finance, digital ID, and student services.
PRIMARY USER: Authenticated Horus user with the route capability; screen-local domain roles are not additionally inferred.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: grades.manage, grades.read, students.progress.read
ENTRY POINTS: `/dashboard`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Aggregates student academic summary and shortcut groups for grades/transcript, courses, attendance, schedules, registration/finance, digital ID, and student services.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: SingleChildScrollView → Column → GridView → ListView → Row → Stack.
App bar: none recognized.
Companion parts: `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart`, `lib/features/students/presentation/screens/student_dashboard_id_section.dart`, `lib/features/students/presentation/screens/student_dashboard_list_sections.dart`, `lib/features/students/presentation/screens/student_dashboard_action_sections.dart`.

### COMPONENT TREE

`DashboardScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: `attendance`, `college`, `content`, `fullName`, `gpa`, `message`, `name`, `studentId`, `students.attendance`, `title`.
Localized labels/helper/status strings found (21): `students.academic`: 'Academic' / 'أكاديمي'; `students.action_plan`: 'Degree Plan' / 'خطة الدرجة'; `students.attendance`: 'Attendance' / 'حضور'; `students.courses`: 'Courses' / 'الدورات'; `students.daily_schedule`: 'Daily Schedule' / 'الجدول اليومي'; `students.digital_id`: 'Digital ID' / 'الهوية الرقمية'; `students.enrollment_finance`: 'Enrollment & Finance' / 'التسجيل والتمويل'; `students.exam_schedule`: 'Exam Schedule' / 'جدول الامتحانات'; `students.forums`: 'Forums' / 'المنتديات'; `students.horus_university`: 'Horus University' / 'جامعة حورس'; `students.invoices`: 'Invoices' / 'الفواتير'; `students.notifications`: 'Notifications' / 'إشعارات'; `students.payment`: 'Payment' / 'قسط'; `students.registration`: 'Registration' / 'تسجيل'; `students.security`: 'Security' / 'حماية'; `students.student`: 'Student' / 'طالب'; `students.subject_results`: 'Subject Results' / 'نتائج الموضوع'; `students.support`: 'Support' / 'يدعم'; `students.transcript`: 'Transcript' / 'نص'; `students.tutorials`: 'Tutorials' / 'دروس'; `students.utilities`: 'Utilities' / 'المرافق'

### DATA SOURCES

Screen provider/controller references: `academicSummaryProvider`, `authControllerProvider`, `legacyCollegeProvider`.
Horus imports: `core/auth/auth_provider.dart`, `core/i18n/strings.g.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/colleges/presentation/legacy_college_data.dart`, `features/shared/presentation/widgets/dashboard_action_widgets.dart`, `features/shared/presentation/widgets/glass_container.dart`, `features/shared/presentation/widgets/glass_scaffold.dart`, `features/students/data/digital_id_theme_repository.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: grades.manage, grades.read, students.progress.read. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Color(0xFF0F172A), Colors.amberAccent, Colors.black, Colors.blueAccent, Colors.blueGrey, Colors.cyanAccent, Colors.deepOrangeAccent, Colors.deepPurpleAccent, Colors.greenAccent, Colors.grey, Colors.indigoAccent, Colors.orangeAccent, Colors.pinkAccent, Colors.purpleAccent, Colors.redAccent, Colors.tealAccent, Colors.white; Theme.of reads 4; animations none detected; images none detected.

### RESPONSIVE BEHAVIOR

RESPONSIVE_SOURCE_PRESENT; evidence: grid widget; runtime unknown.

### RTL / LTR

Localization keys: `students.academic`, `students.action_plan`, `students.attendance`, `students.courses`, `students.daily_schedule`, `students.digital_id`, `students.enrollment_finance`, `students.exam_schedule`, `students.forums`, `students.horus_university`, `students.invoices`, `students.notifications`, `students.payment`, `students.registration`, `students.security`, `students.student`, `students.subject_results`, `students.support`, `students.transcript`, `students.tutorials`, `students.utilities`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 4; source color expressions: Color(0xFF0F172A), Colors.amberAccent, Colors.black, Colors.blueAccent, Colors.blueGrey, Colors.cyanAccent, Colors.deepOrangeAccent, Colors.deepPurpleAccent, Colors.greenAccent, Colors.grey, Colors.indigoAccent, Colors.orangeAccent, Colors.pinkAccent, Colors.purpleAccent, Colors.redAccent, Colors.tealAccent, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: academicSummaryProvider, authControllerProvider, legacyCollegeProvider. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping PROFILE / MORE. See evidence report.

## SCREEN: WELC-059

Current name: Welcome to the Smart University
Arabic title: مرحبا بكم في الجامعة الذكية
English title: Welcome to the Smart University
Title key: `welcome.welcome_to_the_smart_universit`
Class: `WelcomeScreen`
File: `lib/features/welcome/presentation/screens/welcome_screen.dart`
Route: `/; /welcome`

DOMAIN: welcome
PURPOSE: Introduces Horus and offers get-started, existing-account sign-in, and student-portal entry actions.
PRIMARY USER: Unauthenticated visitor/account holder, as supported by the route guard.
SUPPORTED ROLES: Route admission uses any-of capability semantics. Current local role grants and route admission appear in the role matrix; backend grants/data scope remain separate.
REQUIRED PERMISSIONS: none declared
ENTRY POINTS: `/; /welcome`; source navigation callsites are recorded in routes.json; initial routing is implemented in `lib/core/router/route_guard.dart`.
EXIT / NEXT DESTINATIONS: see literal UI route producers and argument requirements in `UI_A0_ROUTE_SCREEN_MATRIX.md` and `docs/evidence/ui_a0/routes.json`.

### USER GOAL

Introduces Horus and offers get-started, existing-account sign-in, and student-portal entry actions.

### VISIBLE STRUCTURE

Major source-ordered layout constructors: Stack → Column → Row.
App bar: none recognized.
Companion parts: none.

### COMPONENT TREE

`WelcomeScreen`
└── inline Flutter layout in listed screen/part sources.

### DATA DISPLAYED

Source-observed model/property fields: no common model field identifier detected.
Localized labels/helper/status strings found (4): `welcome.get_started`: 'Get Started' / 'ابدأ الآن'; `welcome.i_already_have_an_account`: 'I already have an account' / 'لدي حساب بالفعل'; `welcome.student_portal`: 'Horus Portal' / 'بوابة حورس'; `welcome.welcome_to_the_smart_universit`: 'Welcome to the Smart University' / 'مرحبا بكم في الجامعة الذكية'

### DATA SOURCES

Screen provider/controller references: none.
Horus imports: `core/i18n/strings.g.dart`, `features/shared/presentation/widgets/animated_mesh_background.dart`.
Transitive operation/table trace: `UI_A0_SCREEN_DATA_MATRIX.md`; any unresolved provider→repository or repository→backend edge stays UNKNOWN.

### REALTIME

- No screen-scoped DB stream found. Global authorization refresh Realtime applies to authenticated state and is separately recorded in the data matrix.

### USER ACTIONS

See the per-callback action IDs and classifications in `UI_A0_SCREEN_ACTION_MATRIX.md` and `docs/evidence/ui_a0/actions.json`. Raw callback count is separate from meaningful actions.

### NO-OP / FAKE ACTION CHECK

All ten empty callbacks are individually identified by ID, line and control in action evidence. Fake/static data findings are in the data matrix.

### FORMS

Explicit input and validation behavior is documented where located; missing form/backend traces remain UNKNOWN in action/data evidence.

### SCREEN STATES

Source state keys: no recognized state token. Runtime state coverage is unverified.

### BUSINESS RULES

UI and server-authoritative rules are recorded only when explicit in screen, repository, RPC, or policy source; otherwise UNKNOWN.

### SECURITY

Route guard capability set: public/no capability declaration. Backend authorization/data scope are separately evidenced in the role and data matrices.

### CURRENT UI DESIGN

App bar none; literal colors Colors.black, Colors.white; Theme.of reads 3; animations AnimatedMeshBackground; images Image.

### RESPONSIVE BEHAVIOR

FIXED_LAYOUT; evidence: no recognized adaptive helper/breakpoint; runtime unknown.

### RTL / LTR

Localization keys: `welcome.get_started`, `welcome.i_already_have_an_account`, `welcome.student_portal`, `welcome.welcome_to_the_smart_universit`; Arabic literals: NO; explicit Directionality/TextDirection: NO.

### LIGHT / DARK

Theme reads: 3; source color expressions: Colors.black, Colors.white; runtime behavior unknown.

### ACCESSIBILITY

Runtime semantics, scaling, keyboard/focus, and touch targets: UNKNOWN.

### DEPENDENCIES

Providers/controllers: none. Navigation dependencies appear in route evidence.

### CURRENT PROBLEMS

FUNCTIONAL: see action classifications. UX/VISUAL/RESPONSIVE/ACCESSIBILITY: source evidence only. SECURITY/DATA: see matrices. NAVIGATION: route matrix. CODE_STRUCTURE: descriptive audit only.

### TEST COVERAGE

Exact test match and evidence level: `UI_A0_TEST_COVERAGE.md`; repository tests are not screen E2E.

### DESIGN SYSTEM COMPLIANCE

See compliance report. DESIGN_SYSTEM_SOURCE_CONFLICT: tracked `docs/DESIGN_SYSTEM.md` is deleted in pre-existing working tree; the read-only root `DESIGN_SYSTEM.md` copy was used. Neither copy was modified.

### CLASSIFICATION / MIGRATION MAPPING

IMPROVE; future mapping AUTH. See evidence report.
