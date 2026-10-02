# UI-A0 Screen Detail Catalog

Static source audit; unknowns are explicit. Historical references in `COMPLETION_MASTER_AUDIT.md` and `ROLE_COMPLETION_MATRIX.md` are dated 2026-10-01 and are not current live verification.

## SCREEN: ACAD-001

Current name: Academic Progress
Class: `AcademicProgressScreen`
File: `lib/features/academic/presentation/screens/academic_progress_screen.dart`
Route: `/progress`

DOMAIN: academic

PURPOSE: Provide the academic progress workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `grades.read, students.progress.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `grades.read, students.progress.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the academic progress workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`AcademicProgressScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/academic_progress_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `AcademicProgressScreen` → `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `grades.read, students.progress.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-002

Current name: Action Plan
Class: `ActionPlanScreen`
File: `lib/features/academic/presentation/screens/action_plan_screen.dart`
Route: `/action-plan`

DOMAIN: academic

PURPOSE: Provide the action plan workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `grades.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `grades.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the action plan workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ActionPlanScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/action_plan_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ActionPlanScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/academic_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `grades.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-003

Current name: Attendance
Class: `AttendanceScreen`
File: `lib/features/academic/presentation/screens/attendance_screen.dart`
Route: `/attendance`

DOMAIN: academic

PURPOSE: Provide the attendance workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `attendance.manage, attendance.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `attendance.manage, attendance.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the attendance workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`AttendanceScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/attendance_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `AttendanceScreen` → `core/theme/style_provider.dart`, `features/academic/presentation/providers/student_attendance_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `attendance.manage, attendance.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-004

Current name: Courses
Class: `CoursesScreen`
File: `lib/features/academic/presentation/screens/courses_screen.dart`
Route: `/courses`

DOMAIN: academic

PURPOSE: Provide the courses workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `courses.enroll, courses.manage`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `courses.enroll, courses.manage`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the courses workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`CoursesScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/courses_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `CoursesScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`, `features/academic/presentation/providers/course_catalog_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `courses.enroll, courses.manage`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-005

Current name: Daily Schedule
Class: `DailyScheduleScreen`
File: `lib/features/academic/presentation/screens/daily_schedule_screen.dart`
Route: `/schedule`

DOMAIN: academic

PURPOSE: Provide the daily schedule workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `schedules.manage, schedule.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `schedules.manage, schedule.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the daily schedule workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`DailyScheduleScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/daily_schedule_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `DailyScheduleScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `schedules.manage, schedule.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-006

Current name: Exam Schedule
Class: `ExamScheduleScreen`
File: `lib/features/academic/presentation/screens/exam_schedule_screen.dart`
Route: `/exam-schedule`

DOMAIN: academic

PURPOSE: Provide the exam schedule workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `schedules.manage, schedule.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `schedules.manage, schedule.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the exam schedule workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ExamScheduleScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/exam_schedule_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ExamScheduleScreen` → `core/theme/style_provider.dart`, `features/academic/data/repositories/academic_repository.dart`, `features/academic/presentation/providers/semester_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `schedules.manage, schedule.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-007

Current name: Grades
Class: `GradesScreen`
File: `lib/features/academic/presentation/screens/grades_screen.dart`
Route: `/grades`

DOMAIN: academic

PURPOSE: Provide the grades workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `grades.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `grades.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the grades workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`GradesScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/grades_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `GradesScreen` → `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/academic/presentation/providers/student_grades_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `grades.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-008

Current name: Manage Groups
Class: `ManageGroupsScreen`
File: `lib/features/academic/presentation/screens/manage_groups_screen.dart`
Route: `/manage-groups`

DOMAIN: academic

PURPOSE: Provide the manage groups workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `groups.manage`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `groups.manage`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the manage groups workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ManageGroupsScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/manage_groups_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ManageGroupsScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

5 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `groups.manage`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-009

Current name: Manage T As
Class: `ManageTasScreen`
File: `lib/features/academic/presentation/screens/manage_tas_screen.dart`
Route: `/manage-tas`

DOMAIN: academic

PURPOSE: Provide the manage t as workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `teaching_assistants.manage`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `teaching_assistants.manage`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the manage t as workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ManageTasScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/manage_tas_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ManageTasScreen` → `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

6 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `teaching_assistants.manage`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-010

Current name: Professor Chat
Class: `ProfessorChatScreen`
File: `lib/features/academic/presentation/screens/professor_chat_screen.dart`
Route: `/professor-chat`

DOMAIN: academic

PURPOSE: Provide the professor chat workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `forums.access`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `forums.access`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the professor chat workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ProfessorChatScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/professor_chat_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ProfessorChatScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`, `features/messaging/data/repositories/conversation_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

5 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
Empty callbacks: `lib/features/academic/presentation/screens/professor_chat_screen.dart:187`

### NO-OP / FAKE ACTION CHECK

NO_OP callback evidence: `lib/features/academic/presentation/screens/professor_chat_screen.dart:187`.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `forums.access`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: NO_OP callback present.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-011

Current name: Professor Dashboard
Class: `ProfessorDashboardScreen`
File: `lib/features/academic/presentation/screens/professor_dashboard_screen.dart`
Route: `/professor-dashboard`

DOMAIN: academic

PURPOSE: Provide the professor dashboard workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `courses.manage, grades.manage`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `courses.manage, grades.manage`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the professor dashboard workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ProfessorDashboardScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/professor_dashboard_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ProfessorDashboardScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/enrollment/presentation/providers/advisor_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
Empty callbacks: `lib/features/academic/presentation/screens/professor_dashboard_screen.dart:58`

### NO-OP / FAKE ACTION CHECK

NO_OP callback evidence: `lib/features/academic/presentation/screens/professor_dashboard_screen.dart:58`.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `courses.manage, grades.manage`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: NO_OP callback present.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-012

Current name: Professor Profile
Class: `ProfessorProfileScreen`
File: `lib/features/academic/presentation/screens/professor_profile_screen.dart`
Route: `/professor-profile`

DOMAIN: academic

PURPOSE: Provide the professor profile workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `courses.manage, grades.manage`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `courses.manage, grades.manage`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the professor profile workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ProfessorProfileScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/professor_profile_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ProfessorProfileScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

0 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `courses.manage, grades.manage`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-013

Current name: Schedule Builder
Class: `ScheduleBuilderScreen`
File: `lib/features/academic/presentation/screens/schedule_builder_screen.dart`
Route: `/schedule-builder`

DOMAIN: academic

PURPOSE: Configure schedule groups/sections and time slots, check conflicts and persist schedule changes.

PRIMARY USER: UNKNOWN from class alone; client route capability is `schedules.manage`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `schedules.manage`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Configure schedule groups/sections and time slots, check conflicts and persist schedule changes.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ScheduleBuilderScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/schedule_builder_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ScheduleBuilderScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`, `features/academic/presentation/providers/semester_provider.dart`, `features/enrollment/data/repositories/registration_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

20 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `schedules.manage`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-014

Current name: Specialization Projects
Class: `SpecializationProjectsScreen`
File: `lib/features/academic/presentation/screens/specialization_projects_screen.dart`
Route: `/specialization-projects`

DOMAIN: academic

PURPOSE: Provide the specialization projects workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `courses.enroll, courses.manage`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `courses.enroll, courses.manage`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the specialization projects workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`SpecializationProjectsScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/specialization_projects_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `SpecializationProjectsScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`, `features/academic/data/repositories/academic_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
Empty callbacks: `lib/features/academic/presentation/screens/specialization_projects_screen.dart:227`

### NO-OP / FAKE ACTION CHECK

NO_OP callback evidence: `lib/features/academic/presentation/screens/specialization_projects_screen.dart:227`.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `courses.enroll, courses.manage`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: NO_OP callback present.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-015

Current name: Subject Results
Class: `SubjectResultsScreen`
File: `lib/features/academic/presentation/screens/subject_results_screen.dart`
Route: `/subject-result`

DOMAIN: academic

PURPOSE: Provide the subject results workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `grades.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `grades.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the subject results workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`SubjectResultsScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/subject_results_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `SubjectResultsScreen` → `core/theme/style_provider.dart`, `features/academic/presentation/providers/student_grades_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `grades.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: ACAD-016

Current name: Transcript
Class: `TranscriptScreen`
File: `lib/features/academic/presentation/screens/transcript_screen.dart`
Route: `/transcript`

DOMAIN: academic

PURPOSE: Provide the transcript workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `grades.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `grades.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the transcript workflow in the academic feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`TranscriptScreen`
└── screen-owned sections in `lib/features/academic/presentation/screens/transcript_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `TranscriptScreen` → `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/academic/presentation/providers/student_grades_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `grades.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: COURSES.

## SCREEN: AUTH-017

Current name: Access Pending
Class: `AccessPendingScreen`
File: `lib/features/auth/presentation/screens/access_pending_screen.dart`
Route: `/access-pending`

DOMAIN: auth

PURPOSE: Provide the access pending workflow in the auth feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `UNKNOWN`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `UNKNOWN`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the access pending workflow in the auth feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`AccessPendingScreen`
└── screen-owned sections in `lib/features/auth/presentation/screens/access_pending_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `AccessPendingScreen` → `core/auth/auth_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `UNKNOWN`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: AUTH.

## SCREEN: AUTH-018

Current name: Forgot Password
Class: `ForgotPasswordScreen`
File: `lib/features/auth/presentation/screens/forgot_password_screen.dart`
Route: `/forgot-password`

DOMAIN: auth

PURPOSE: Request an account password recovery.

PRIMARY USER: UNKNOWN from class alone; client route capability is `PUBLIC`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `PUBLIC`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Request an account password recovery.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ForgotPasswordScreen`
└── screen-owned sections in `lib/features/auth/presentation/screens/forgot_password_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ForgotPasswordScreen` → `core/auth/auth_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

6 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `PUBLIC`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: AUTH.

## SCREEN: AUTH-019

Current name: Guest Registration
Class: `GuestRegistrationScreen`
File: `lib/features/auth/presentation/screens/guest_registration_screen.dart`
Route: `/guest-registration`

DOMAIN: auth

PURPOSE: Create a guest account and hand off to the authenticated access state.

PRIMARY USER: UNKNOWN from class alone; client route capability is `PUBLIC`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `PUBLIC`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Create a guest account and hand off to the authenticated access state.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`GuestRegistrationScreen`
└── screen-owned sections in `lib/features/auth/presentation/screens/guest_registration_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `GuestRegistrationScreen` → `core/auth/auth_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `PUBLIC`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: AUTH.

## SCREEN: AUTH-020

Current name: Login
Class: `LoginScreen`
File: `lib/features/auth/presentation/screens/login_screen.dart`
Route: `/login`

DOMAIN: auth

PURPOSE: Authenticate with Horus using the sign-in form.

PRIMARY USER: UNKNOWN from class alone; client route capability is `PUBLIC`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `PUBLIC`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Authenticate with Horus using the sign-in form.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`LoginScreen`
└── screen-owned sections in `lib/features/auth/presentation/screens/login_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `LoginScreen` → `core/auth/auth_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

4 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `PUBLIC`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: AUTH.

## SCREEN: COLL-021

Current name: College Portal
Class: `CollegePortalScreen`
File: `lib/features/colleges/presentation/screens/college_portal_screen.dart`
Route: `/college-portal`

DOMAIN: colleges

PURPOSE: Provide the college portal workflow in the colleges feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the college portal workflow in the colleges feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`CollegePortalScreen`
└── screen-owned sections in `lib/features/colleges/presentation/screens/college_portal_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `CollegePortalScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

0 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: UNIVERSITY.

## SCREEN: ENRO-022

Current name: Advisor Approval
Class: `AdvisorApprovalScreen`
File: `lib/features/enrollment/presentation/screens/advisor_approval_screen.dart`
Route: `/advisor-approval`

DOMAIN: enrollment

PURPOSE: Provide the advisor approval workflow in the enrollment feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `students.advise, registration.review`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `students.advise, registration.review`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the advisor approval workflow in the enrollment feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`AdvisorApprovalScreen`
└── screen-owned sections in `lib/features/enrollment/presentation/screens/advisor_approval_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `AdvisorApprovalScreen` → `core/theme/style_provider.dart`, `features/enrollment/presentation/providers/advisor_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `students.advise, registration.review`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: UNIVERSITY.

## SCREEN: ENRO-023

Current name: Dean Advisor Assignment
Class: `DeanAdvisorAssignmentScreen`
File: `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart`
Route: `/dean-assignment`

DOMAIN: enrollment

PURPOSE: Provide the dean advisor assignment workflow in the enrollment feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `students.assign_advisor`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `students.assign_advisor`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the dean advisor assignment workflow in the enrollment feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`DeanAdvisorAssignmentScreen`
└── screen-owned sections in `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `DeanAdvisorAssignmentScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`, `features/enrollment/data/repositories/advisor_repository.dart`, `features/enrollment/presentation/providers/advisor_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `students.assign_advisor`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: UNIVERSITY.

## SCREEN: ENRO-024

Current name: Invoices
Class: `InvoicesScreen`
File: `lib/features/enrollment/presentation/screens/invoices_screen.dart`
Route: `/invoices`

DOMAIN: enrollment

PURPOSE: Provide the invoices workflow in the enrollment feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `finance.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `finance.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the invoices workflow in the enrollment feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`InvoicesScreen`
└── screen-owned sections in `lib/features/enrollment/presentation/screens/invoices_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `InvoicesScreen` → `core/theme/style_provider.dart`, `features/enrollment/presentation/providers/invoice_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

0 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `finance.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: UNIVERSITY.

## SCREEN: ENRO-025

Current name: Payment
Class: `PaymentScreen`
File: `lib/features/enrollment/presentation/screens/payment_screen.dart`
Route: `/payment`

DOMAIN: enrollment

PURPOSE: Present invoice/payment guidance and navigate to invoices; no payment transaction path was confirmed.

PRIMARY USER: UNKNOWN from class alone; client route capability is `finance.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `finance.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Present invoice/payment guidance and navigate to invoices; no payment transaction path was confirmed.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`PaymentScreen`
└── screen-owned sections in `lib/features/enrollment/presentation/screens/payment_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `PaymentScreen` → `core/theme/style_provider.dart`, `features/enrollment/presentation/providers/invoice_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `finance.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: UNIVERSITY.

## SCREEN: ENRO-026

Current name: Registration
Class: `RegistrationScreen`
File: `lib/features/enrollment/presentation/screens/registration_screen.dart`
Route: `/registration`

DOMAIN: enrollment

PURPOSE: Review registration availability, choose a group/section, inspect capacity/timetable and submit registration.

PRIMARY USER: UNKNOWN from class alone; client route capability is `courses.enroll, registration.manage`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `courses.enroll, registration.manage`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Review registration availability, choose a group/section, inspect capacity/timetable and submit registration.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`RegistrationScreen`
└── screen-owned sections in `lib/features/enrollment/presentation/screens/registration_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `RegistrationScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`, `features/academic/presentation/providers/semester_provider.dart`, `features/enrollment/data/repositories/registration_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

- Registration screen consumes capacity stream from `registration_repository.dart` (`watchSectionAvailability`, `.stream(primaryKey: [section_id])`); error is logged and UI refresh fallback is source-specific.

### USER ACTIONS

8 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `courses.enroll, registration.manage`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: UNIVERSITY.

## SCREEN: FEED-027

Current name: Create Post
Class: `CreatePostScreen`
File: `lib/features/feed/presentation/screens/create_post_screen.dart`
Route: `/create-post`

DOMAIN: feed

PURPOSE: Compose and submit a feed post with supported content/media.

PRIMARY USER: UNKNOWN from class alone; client route capability is `posts.create`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `posts.create`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Compose and submit a feed post with supported content/media.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`CreatePostScreen`
└── screen-owned sections in `lib/features/feed/presentation/screens/create_post_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `CreatePostScreen` → `core/auth/auth_provider.dart`, `features/feed/data/repositories/post_repository.dart`, `features/feed/presentation/providers/feed_provider.dart`, `features/institutional/data/repositories/institutional_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `posts.create`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: FEED.

## SCREEN: FEED-028

Current name: Feed
Class: `FeedScreen`
File: `lib/features/feed/presentation/screens/feed_screen.dart`
Route: `/feed`

DOMAIN: feed

PURPOSE: Browse the social feed and open post creation and post-level interactions.

PRIMARY USER: UNKNOWN from class alone; client route capability is `forums.access, profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `forums.access, profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Browse the social feed and open post creation and post-level interactions.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`FeedScreen`
└── screen-owned sections in `lib/features/feed/presentation/screens/feed_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `FeedScreen` → `core/auth/auth_provider.dart`, `features/feed/data/repositories/post_repository.dart`, `features/feed/presentation/providers/feed_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

7 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
Empty callbacks: `lib/features/feed/presentation/screens/feed_screen.dart:203`, `lib/features/feed/presentation/screens/feed_screen.dart:213`

### NO-OP / FAKE ACTION CHECK

NO_OP callback evidence: `lib/features/feed/presentation/screens/feed_screen.dart:203`, `lib/features/feed/presentation/screens/feed_screen.dart:213`.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `forums.access, profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: NO_OP callback present.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: FEED.

## SCREEN: HOME-029

Current name: Control Dashboard
Class: `ControlDashboardScreen`
File: `lib/features/home/presentation/screens/control_dashboard_screen.dart`
Route: `/control`

DOMAIN: home

PURPOSE: Aggregate management shortcuts and control summaries.

PRIMARY USER: UNKNOWN from class alone; client route capability is `students.advise, registration.review, students.assign_advisor, courses.manage, registration.manage, schedules.manage`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `students.advise, registration.review, students.assign_advisor, courses.manage, registration.manage, schedules.manage`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Aggregate management shortcuts and control summaries.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ControlDashboardScreen`
└── screen-owned sections in `lib/features/home/presentation/screens/control_dashboard_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ControlDashboardScreen` → `core/auth/auth_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `students.advise, registration.review, students.assign_advisor, courses.manage, registration.manage, schedules.manage`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: HOME-030

Current name: Home
Class: `HomeScreen`
File: `lib/features/home/presentation/screens/home_screen.dart`
Route: `/home`

DOMAIN: home

PURPOSE: Present the signed-in home surface and role-filtered navigation shortcuts.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Present the signed-in home surface and role-filtered navigation shortcuts.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`HomeScreen`
└── screen-owned sections in `lib/features/home/presentation/screens/home_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `HomeScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

9 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: MESS-031

Current name: Conversation List
Class: `ConversationListScreen`
File: `lib/features/messaging/presentation/screens/conversation_list_screen.dart`
Route: `/conversations`

DOMAIN: messaging

PURPOSE: Browse conversations and open a conversation thread.

PRIMARY USER: UNKNOWN from class alone; client route capability is `forums.access`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `forums.access`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Browse conversations and open a conversation thread.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ConversationListScreen`
└── screen-owned sections in `lib/features/messaging/presentation/screens/conversation_list_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ConversationListScreen` → `core/auth/auth_provider.dart`, `features/messaging/data/repositories/conversation_repository.dart`, `features/messaging/presentation/providers/conversation_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

5 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `forums.access`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: MESSAGES.

## SCREEN: MESS-032

Current name: Conversation Thread
Class: `ConversationThreadScreen`
File: `lib/features/messaging/presentation/screens/conversation_thread_screen.dart`
Route: `/conversations/:conversationId`

DOMAIN: messaging

PURPOSE: Read a conversation and compose/send messages.

PRIMARY USER: UNKNOWN from class alone; client route capability is `forums.access`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `forums.access`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Read a conversation and compose/send messages.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ConversationThreadScreen`
└── screen-owned sections in `lib/features/messaging/presentation/screens/conversation_thread_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ConversationThreadScreen` → `core/auth/auth_provider.dart`, `features/messaging/data/repositories/conversation_repository.dart`, `features/messaging/presentation/providers/conversation_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

7 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `forums.access`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: MESSAGES.

## SCREEN: ONBO-033

Current name: Academic Staff
Class: `AcademicStaffScreen`
File: `lib/features/onboarding/presentation/screens/academic_staff_screen.dart`
Route: `/academic-staff`

DOMAIN: onboarding

PURPOSE: Provide the academic staff workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the academic staff workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`AcademicStaffScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/academic_staff_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `AcademicStaffScreen` → `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: ONBO-034

Current name: College Departments
Class: `CollegeDepartmentsScreen`
File: `lib/features/onboarding/presentation/screens/college_departments_screen.dart`
Route: `/college-departments`

DOMAIN: onboarding

PURPOSE: Provide the college departments workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the college departments workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`CollegeDepartmentsScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/college_departments_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `CollegeDepartmentsScreen` → `core/theme/style_provider.dart`, `features/institutional/data/repositories/institutional_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: ONBO-035

Current name: College Details
Class: `CollegeDetailsScreen`
File: `lib/features/onboarding/presentation/screens/college_details_screen.dart`
Route: `/college-details`

DOMAIN: onboarding

PURPOSE: Provide the college details workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the college details workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`CollegeDetailsScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/college_details_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `CollegeDetailsScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: ONBO-036

Current name: Colleges
Class: `CollegesScreen`
File: `lib/features/onboarding/presentation/screens/colleges_screen.dart`
Route: `/colleges-selection`

DOMAIN: onboarding

PURPOSE: Provide the colleges workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the colleges workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`CollegesScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/colleges_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `CollegesScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: ONBO-037

Current name: Department Detail
Class: `DepartmentDetailScreen`
File: `lib/features/onboarding/presentation/screens/department_detail_screen.dart`
Route: `/department-detail`

DOMAIN: onboarding

PURPOSE: Provide the department detail workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the department detail workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`DepartmentDetailScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/department_detail_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `DepartmentDetailScreen` → `core/theme/style_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/profiles/data/repositories/profile_directory_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: ONBO-038

Current name: Language
Class: `LanguageScreen`
File: `lib/features/onboarding/presentation/screens/language_screen.dart`
Route: `/language-selection`

DOMAIN: onboarding

PURPOSE: Provide the language workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `PUBLIC`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `PUBLIC`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the language workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`LanguageScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/language_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `LanguageScreen` → provider/controller UNKNOWN at screen import boundary. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

5 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `PUBLIC`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: ONBO-039

Current name: Staff Rating Detail
Class: `StaffRatingDetailScreen`
File: `lib/features/onboarding/presentation/screens/staff_rating_detail_screen.dart`
Route: `/staff-rating-detail`

DOMAIN: onboarding

PURPOSE: Provide the staff rating detail workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `ratings.submit, grades.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `ratings.submit, grades.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the staff rating detail workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`StaffRatingDetailScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/staff_rating_detail_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `StaffRatingDetailScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `ratings.submit, grades.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: ONBO-040

Current name: Style
Class: `StyleScreen`
File: `lib/features/onboarding/presentation/screens/style_screen.dart`
Route: `/ui-style-selection`

DOMAIN: onboarding

PURPOSE: Provide the style workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `PUBLIC`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `PUBLIC`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the style workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`StyleScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/style_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `StyleScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `PUBLIC`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: ONBO-041

Current name: Submit Rating
Class: `SubmitRatingScreen`
File: `lib/features/onboarding/presentation/screens/submit_rating_screen.dart`
Route: `/submit-rating`

DOMAIN: onboarding

PURPOSE: Provide the submit rating workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `ratings.submit, grades.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `ratings.submit, grades.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the submit rating workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`SubmitRatingScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/submit_rating_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `SubmitRatingScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `ratings.submit, grades.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: ONBO-042

Current name: Theme
Class: `ThemeScreen`
File: `lib/features/onboarding/presentation/screens/theme_screen.dart`
Route: `/theme-selection`

DOMAIN: onboarding

PURPOSE: Provide the theme workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `PUBLIC`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `PUBLIC`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the theme workflow in the onboarding feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ThemeScreen`
└── screen-owned sections in `lib/features/onboarding/presentation/screens/theme_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ThemeScreen` → `core/theme/theme_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `PUBLIC`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: SETT-043

Current name: About
Class: `AboutScreen`
File: `lib/features/settings/presentation/screens/about_screen.dart`
Route: `/about`

DOMAIN: settings

PURPOSE: Provide the about workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the about workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`AboutScreen`
└── screen-owned sections in `lib/features/settings/presentation/screens/about_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `AboutScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: PROFILE / MORE.

## SCREEN: SETT-044

Current name: Change Password
Class: `ChangePasswordScreen`
File: `lib/features/settings/presentation/screens/change_password_screen.dart`
Route: `/change-password`

DOMAIN: settings

PURPOSE: Provide the change password workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.self_edit`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.self_edit`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the change password workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ChangePasswordScreen`
└── screen-owned sections in `lib/features/settings/presentation/screens/change_password_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ChangePasswordScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

4 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.self_edit`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: PROFILE / MORE.

## SCREEN: SETT-045

Current name: Privacy Policy
Class: `PrivacyPolicyScreen`
File: `lib/features/settings/presentation/screens/privacy_policy_screen.dart`
Route: `/privacy-policy`

DOMAIN: settings

PURPOSE: Provide the privacy policy workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the privacy policy workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`PrivacyPolicyScreen`
└── screen-owned sections in `lib/features/settings/presentation/screens/privacy_policy_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `PrivacyPolicyScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: PROFILE / MORE.

## SCREEN: SETT-046

Current name: Profile
Class: `ProfileScreen`
File: `lib/features/settings/presentation/screens/profile_screen.dart`
Route: `/profile`

DOMAIN: settings

PURPOSE: Provide the profile workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.self_edit`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.self_edit`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the profile workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ProfileScreen`
└── screen-owned sections in `lib/features/settings/presentation/screens/profile_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ProfileScreen` → `core/auth/auth_provider.dart`, `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

0 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.self_edit`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: PROFILE / MORE.

## SCREEN: SETT-047

Current name: Settings
Class: `SettingsScreen`
File: `lib/features/settings/presentation/screens/settings_screen.dart`
Route: `/settings`

DOMAIN: settings

PURPOSE: Provide the settings workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.self_edit`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.self_edit`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the settings workflow in the settings feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`SettingsScreen`
└── screen-owned sections in `lib/features/settings/presentation/screens/settings_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `SettingsScreen` → `core/auth/auth_provider.dart`, `core/theme/low_performance_provider.dart`, `core/theme/style_provider.dart`, `core/theme/theme_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

0 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.self_edit`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: PROFILE / MORE.

## SCREEN: SHAR-048

Current name: Forums
Class: `ForumsScreen`
File: `lib/features/shared/presentation/screens/forums_screen.dart`
Route: `/forums`

DOMAIN: shared

PURPOSE: Provide the forums workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `forums.access`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `forums.access`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the forums workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`ForumsScreen`
└── screen-owned sections in `lib/features/shared/presentation/screens/forums_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `ForumsScreen` → `core/theme/style_provider.dart`, `features/shared/data/shared_data_providers.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
Empty callbacks: `lib/features/shared/presentation/screens/forums_screen.dart:90`

### NO-OP / FAKE ACTION CHECK

NO_OP callback evidence: `lib/features/shared/presentation/screens/forums_screen.dart:90`.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `forums.access`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: NO_OP callback present.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: SHAR-049

Current name: Notifications
Class: `NotificationsScreen`
File: `lib/features/shared/presentation/screens/notifications_screen.dart`
Route: `/notifications`

DOMAIN: shared

PURPOSE: Provide the notifications workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `notifications.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `notifications.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the notifications workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`NotificationsScreen`
└── screen-owned sections in `lib/features/shared/presentation/screens/notifications_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `NotificationsScreen` → `core/theme/style_provider.dart`, `features/shared/data/notification_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `notifications.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: SHAR-050

Current name: Placeholder
Class: `PlaceholderScreen`
File: `lib/features/shared/presentation/screens/placeholder_screen.dart`
Route: `—`

DOMAIN: shared

PURPOSE: Render a reusable static placeholder message; no route declaration uses it.

PRIMARY USER: UNKNOWN from class alone; client route capability is `UNKNOWN`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `UNKNOWN`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Render a reusable static placeholder message; no route declaration uses it.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`PlaceholderScreen`
└── screen-owned sections in `lib/features/shared/presentation/screens/placeholder_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `PlaceholderScreen` → provider/controller UNKNOWN at screen import boundary. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `UNKNOWN`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: SHAR-051

Current name: Security
Class: `SecurityScreen`
File: `lib/features/shared/presentation/screens/security_screen.dart`
Route: `/biometrics`

DOMAIN: shared

PURPOSE: Provide the security workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.self_edit`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.self_edit`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the security workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`SecurityScreen`
└── screen-owned sections in `lib/features/shared/presentation/screens/security_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `SecurityScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

3 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.self_edit`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: SHAR-052

Current name: Sessions
Class: `SessionsScreen`
File: `lib/features/shared/presentation/screens/sessions_screen.dart`
Route: `/sessions`

DOMAIN: shared

PURPOSE: Provide the sessions workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.self_edit`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.self_edit`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the sessions workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`SessionsScreen`
└── screen-owned sections in `lib/features/shared/presentation/screens/sessions_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `SessionsScreen` → `core/theme/style_provider.dart`, `features/shared/data/shared_data_providers.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.self_edit`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: SHAR-053

Current name: Support
Class: `SupportScreen`
File: `lib/features/shared/presentation/screens/support_screen.dart`
Route: `/support`

DOMAIN: shared

PURPOSE: Provide the support workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `support.submit`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `support.submit`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the support workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`SupportScreen`
└── screen-owned sections in `lib/features/shared/presentation/screens/support_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `SupportScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `support.submit`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: SHAR-054

Current name: Transition
Class: `TransitionScreen`
File: `lib/features/shared/presentation/screens/transition_screen.dart`
Route: `/transition`

DOMAIN: shared

PURPOSE: Provide the transition workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `PUBLIC`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `PUBLIC`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the transition workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`TransitionScreen`
└── screen-owned sections in `lib/features/shared/presentation/screens/transition_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `TransitionScreen` → provider/controller UNKNOWN at screen import boundary. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

0 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `PUBLIC`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: SHAR-055

Current name: Tutorials
Class: `TutorialsScreen`
File: `lib/features/shared/presentation/screens/tutorials_screen.dart`
Route: `/tutorials`

DOMAIN: shared

PURPOSE: Provide the tutorials workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

PRIMARY USER: UNKNOWN from class alone; client route capability is `profiles.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `profiles.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Provide the tutorials workflow in the shared feature; exact business purpose is described only where proven by the current screen and repository code.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`TutorialsScreen`
└── screen-owned sections in `lib/features/shared/presentation/screens/tutorials_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `TutorialsScreen` → `core/theme/style_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

1 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `profiles.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SHARED.

## SCREEN: SPLA-056

Current name: Splash
Class: `SplashScreen`
File: `lib/features/splash/presentation/screens/splash_screen.dart`
Route: `/splash`

DOMAIN: splash

PURPOSE: Wait for startup/auth state and route to the next application destination.

PRIMARY USER: UNKNOWN from class alone; client route capability is `PUBLIC`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `PUBLIC`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Wait for startup/auth state and route to the next application destination.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`SplashScreen`
└── screen-owned sections in `lib/features/splash/presentation/screens/splash_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `SplashScreen` → `core/auth/auth_provider.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

0 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `PUBLIC`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: SYSTEM.

## SCREEN: STUD-057

Current name: Digital  I D
Class: `DigitalIDScreen`
File: `lib/features/students/presentation/screens/digital_id_screen.dart`
Route: `/digital-id`

DOMAIN: students

PURPOSE: View and customize the student digital identity card and its sharing/security actions.

PRIMARY USER: UNKNOWN from class alone; client route capability is `courses.enroll`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `courses.enroll`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

View and customize the student digital identity card and its sharing/security actions.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`DigitalIDScreen`
└── screen-owned sections in `lib/features/students/presentation/screens/digital_id_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `DigitalIDScreen` → `core/auth/auth_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/students/data/digital_id_theme_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `courses.enroll`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: route depends on state.extra; cold link recovery may show RouteArgumentRecoveryScreen.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: PROFILE / MORE.

## SCREEN: STUD-058

Current name: Dashboard
Class: `DashboardScreen`
File: `lib/features/students/presentation/screens/student_dashboard_screen.dart`
Route: `/dashboard`

DOMAIN: students

PURPOSE: Present student academic summary and entry points to student services.

PRIMARY USER: UNKNOWN from class alone; client route capability is `grades.manage, grades.read, students.progress.read`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `grades.manage, grades.read, students.progress.read`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Present student academic summary and entry points to student services.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`DashboardScreen`
└── screen-owned sections in `lib/features/students/presentation/screens/student_dashboard_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `DashboardScreen` → `core/auth/auth_provider.dart`, `features/academic/data/repositories/professor_repository.dart`, `features/students/data/digital_id_theme_repository.dart`. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

0 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `grades.manage, grades.read, students.progress.read`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: PROFILE / MORE.

## SCREEN: WELC-059

Current name: Welcome
Class: `WelcomeScreen`
File: `lib/features/welcome/presentation/screens/welcome_screen.dart`
Route: `/; /welcome`

DOMAIN: welcome

PURPOSE: Present public entry options and language selection.

PRIMARY USER: UNKNOWN from class alone; client route capability is `UNKNOWN`.

SUPPORTED ROLES: UNKNOWN from route source; access is permission-based. Historical role grants: `docs/ROLE_COMPLETION_MATRIX.md`.

REQUIRED PERMISSIONS: `UNKNOWN`

ENTRY POINTS: Direct GoRouter path where present; source navigation references in `UI_A0_CURRENT_INFORMATION_ARCHITECTURE.md`.

EXIT / NEXT DESTINATIONS: source route callsites summarized in architecture map.

### USER GOAL

Present public entry options and language selection.

### VISIBLE STRUCTURE

Screen-owned widget tree in the cited source file; inspect its `build` method and imported section files. Arabic title is UNKNOWN unless localized key is explicit. Major top-to-bottom section names are not fabricated when source uses inline widgets.

### COMPONENT TREE

`WelcomeScreen`
└── screen-owned sections in `lib/features/welcome/presentation/screens/welcome_screen.dart`; exact private widget names are in source.

### DATA DISPLAYED

- Values are read from the source screen and any providers it watches; see exact references below.
- Direct tables/RPC literals: none in this widget file; follow provider/repository imports.

### DATA SOURCES

UI `WelcomeScreen` → provider/controller UNKNOWN at screen import boundary. Repository/table mapping must be followed in those files; no table guessed from feature name.

### REALTIME

No direct Realtime subscription in this screen file. Indirect provider/repository subscription UNKNOWN unless separately traced.

### USER ACTIONS

2 callback sites in this screen source; each source line is a row in `UI_A0_SCREEN_ACTION_MATRIX.md`. Handler/backend outcomes are UNKNOWN where callback dispatch is indirect.
No direct empty callback literal detected in scanned callback-property lines.

### NO-OP / FAKE ACTION CHECK

No direct empty callback-property literal detected. Static/mock data is separately flagged in the data report.

### FORMS

Fields/defaults/validation/backend/error behavior: inspect controller and validator definitions in the cited screen source; UNKNOWN when not explicit.

### SCREEN STATES

Loading/loaded/empty/error/disabled branches are source-specific and not exhaustively runtime verified. Offline/unauthorized/completed/cancelled states are UNKNOWN unless an explicit branch exists.

### BUSINESS RULES

UI rule and server rule are kept separate. Screen-specific rules are UNKNOWN unless stated in current widget/repository/migration code; database contracts are linked in the master report.

### SECURITY

- Route guard: `lib/core/router/route_guard.dart`, capability `UNKNOWN`.
- Route guard is client-side. RLS/RPC is authoritative; exact per-table scope UNKNOWN unless documented in source contract.

### CURRENT UI DESIGN

Describe current source, not an evaluation: screen-level tokens, colors, cards, typography and spacing are defined in its widget tree and shared theme imports. The root `DESIGN_SYSTEM.md` copy is read-only; tracked `docs/DESIGN_SYSTEM.md` is deleted in the pre-existing worktree.

### RESPONSIVE BEHAVIOR

- Compact: Flutter widget implementation present; runtime unknown.
- Medium/tablet: UNKNOWN without a screen breakpoint.
- Expanded/desktop: UNKNOWN without a screen breakpoint. Runtime not available (`adb` daemon denied).

### RTL / LTR

- Localization keys found in widget source only where directly referenced. Arabic/English behavior and mixed text are UNKNOWN where no explicit direction handling exists.

### LIGHT / DARK

- App light/dark themes exist in `lib/core/theme`; screen override/hardcoded color usage must be checked in widget source.

### ACCESSIBILITY

Semantics, target sizes, text scaling, keyboard/focus order and screen-reader output were not runtime-tested; UNKNOWN.

### DEPENDENCIES

- Components/providers: imports and watches in cited screen and its sibling presentation files.
- Other screens: navigation destinations in architecture map.

### CURRENT PROBLEMS

FUNCTIONAL: UNKNOWN from callback scan.
UX / VISUAL / RESPONSIVE / ACCESSIBILITY: UNKNOWN without per-screen runtime audit.
SECURITY / DATA: route capability recorded; server/table scoping UNKNOWN unless separately cited.
NAVIGATION: see route matrix.
CODE_STRUCTURE: source-backed tree only; no refactor judgement.

### TEST COVERAGE

Widget/unit/integration/database action coverage: see tests matrix; no tests were run during this phase.

### DESIGN-SYSTEM COMPLIANCE

PARTIAL: current root DS copy compared at high level; tracked docs path is pre-existing deletion. See compliance report.

### CLASSIFICATION / MIGRATION MAPPING
IMPROVE (provisional classification with evidence and grouping in classification report).
MIGRATION_MAPPING: AUTH.
