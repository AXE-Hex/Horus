# UI-A0 Route ↔ Screen Matrix

All route declarations are flat GoRouter entries in `lib/core/router/routes/*.dart`; `app_router.dart` applies `redirectForAuthState`. Deep-linkability reflects required `state.extra`, not successful authentication or data availability.

| Route | Screen ID | Screen class | File | Parent shell | Authenticated? | Permission | Supported roles | Reachable from UI? | Deep-linkable? | Extra/state requirements | Missing-state handling | Status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `/grades` | ACAD-007 | `GradesScreen` | `lib/core/router/routes/academic_routes.dart:23` | none | YES | grades.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/transcript` | ACAD-016 | `TranscriptScreen` | `lib/core/router/routes/academic_routes.dart:24` | none | YES | grades.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/progress` | ACAD-001 | `AcademicProgressScreen` | `lib/core/router/routes/academic_routes.dart:28` | none | YES | grades.read, students.progress.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/subject-result` | ACAD-015 | `SubjectResultsScreen` | `lib/core/router/routes/academic_routes.dart:32` | none | YES | grades.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/specialization-projects` | ACAD-014 | `SpecializationProjectsScreen` | `lib/core/router/routes/academic_routes.dart:36` | none | YES | courses.enroll, courses.manage | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/action-plan` | ACAD-002 | `ActionPlanScreen` | `lib/core/router/routes/academic_routes.dart:40` | none | YES | grades.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/schedule` | ACAD-005 | `DailyScheduleScreen` | `lib/core/router/routes/academic_routes.dart:44` | none | YES | schedule.read, schedules.manage | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/schedule-builder` | ACAD-013 | `ScheduleBuilderScreen` | `lib/core/router/routes/academic_routes.dart:48` | none | YES | schedules.manage | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/exam-schedule` | ACAD-006 | `ExamScheduleScreen` | `lib/core/router/routes/academic_routes.dart:52` | none | YES | schedule.read, schedules.manage | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/attendance` | ACAD-003 | `AttendanceScreen` | `lib/core/router/routes/academic_routes.dart:56` | none | YES | attendance.read, attendance.manage | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/courses` | ACAD-004 | `CoursesScreen` | `lib/core/router/routes/academic_routes.dart:60` | none | YES | courses.enroll, courses.manage | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/professor-profile` | ACAD-012 | `ProfessorProfileScreen` | `lib/core/router/routes/academic_routes.dart:61` | none | YES | grades.manage, courses.manage | UNKNOWN; capability-gated | YES | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/professor-dashboard` | ACAD-011 | `ProfessorDashboardScreen` | `lib/core/router/routes/academic_routes.dart:71` | none | YES | grades.manage, courses.manage | UNKNOWN; capability-gated | YES | YES | state.extra optional/fallback | optional/default in builder | UNKNOWN |
| `/manage-tas` | ACAD-009 | `ManageTasScreen` | `lib/core/router/routes/academic_routes.dart:78` | none | YES | teaching_assistants.manage | UNKNOWN; capability-gated | UNKNOWN | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/manage-groups` | ACAD-008 | `ManageGroupsScreen` | `lib/core/router/routes/academic_routes.dart:88` | none | YES | groups.manage | UNKNOWN; capability-gated | YES | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/professor-chat` | ACAD-010 | `ProfessorChatScreen` | `lib/core/router/routes/academic_routes.dart:98` | none | YES | forums.access | UNKNOWN; capability-gated | UNKNOWN | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/login` | AUTH-020 | `LoginScreen` | `lib/core/router/routes/auth_routes.dart:8` | none | NO | public/auth-state exception | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/forgot-password` | AUTH-018 | `ForgotPasswordScreen` | `lib/core/router/routes/auth_routes.dart:9` | none | NO | none | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/guest-registration` | AUTH-019 | `GuestRegistrationScreen` | `lib/core/router/routes/auth_routes.dart:13` | none | NO | none | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/access-pending` | AUTH-017 | `AccessPendingScreen` | `lib/core/router/routes/auth_routes.dart:17` | none | YES | public/auth-state exception | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/registration` | ENRO-026 | `RegistrationScreen` | `lib/core/router/routes/enrollment_routes.dart:10` | none | YES | courses.enroll, registration.manage | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/payment` | ENRO-025 | `PaymentScreen` | `lib/core/router/routes/enrollment_routes.dart:14` | none | YES | finance.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/invoices` | ENRO-024 | `InvoicesScreen` | `lib/core/router/routes/enrollment_routes.dart:15` | none | YES | finance.read | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/advisor-approval` | ENRO-022 | `AdvisorApprovalScreen` | `lib/core/router/routes/enrollment_routes.dart:19` | none | YES | registration.review, students.advise | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/dean-assignment` | ENRO-023 | `DeanAdvisorAssignmentScreen` | `lib/core/router/routes/enrollment_routes.dart:23` | none | YES | students.assign_advisor | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/create-post` | FEED-027 | `CreatePostScreen` | `lib/core/router/routes/feed_routes.dart:9` | none | YES | posts.create | UNKNOWN; capability-gated | YES | YES | state.extra optional/fallback | optional/default in builder | UNKNOWN |
| `/feed` | FEED-028 | `FeedScreen` | `lib/core/router/routes/feed_routes.dart:18` | none | YES | profiles.read, forums.access | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/control` | HOME-029 | `ControlDashboardScreen` | `lib/core/router/routes/home_routes.dart:12` | none | YES | schedules.manage, courses.manage, registration.manage, registration.review, students.advise, students.assign_advisor | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/dashboard` | STUD-058 | `DashboardScreen` | `lib/core/router/routes/home_routes.dart:16` | none | YES | grades.read, grades.manage, students.progress.read | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/home` | HOME-030 | `HomeScreen` | `lib/core/router/routes/home_routes.dart:20` | none | YES | profiles.read | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/digital-id` | STUD-057 | `DigitalIDScreen` | `lib/core/router/routes/home_routes.dart:21` | none | YES | courses.enroll | UNKNOWN; capability-gated | UNKNOWN | YES | state.extra optional/fallback | optional/default in builder | UNKNOWN |
| `/college-portal` | COLL-021 | `CollegePortalScreen` | `lib/core/router/routes/home_routes.dart:28` | none | YES | profiles.read | UNKNOWN; capability-gated | YES | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/language-selection` | ONBO-038 | `LanguageScreen` | `lib/core/router/routes/onboarding_routes.dart:21` | none | NO | none | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/ui-style-selection` | ONBO-040 | `StyleScreen` | `lib/core/router/routes/onboarding_routes.dart:25` | none | NO | none | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/theme-selection` | ONBO-042 | `ThemeScreen` | `lib/core/router/routes/onboarding_routes.dart:29` | none | NO | none | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/splash` | SPLA-056 | `SplashScreen` | `lib/core/router/routes/onboarding_routes.dart:33` | none | NO | public/auth-state exception | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/colleges-selection` | ONBO-036 | `CollegesScreen` | `lib/core/router/routes/onboarding_routes.dart:34` | none | YES | profiles.read | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/` | WELC-059 | `WelcomeScreen` | `lib/core/router/routes/onboarding_routes.dart:38` | none | NO | public/auth-state exception | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/welcome` | WELC-059 | `WelcomeScreen` | `lib/core/router/routes/onboarding_routes.dart:39` | none | NO | public/auth-state exception | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/transition` | SHAR-054 | `TransitionScreen` | `lib/core/router/routes/onboarding_routes.dart:40` | none | NO | none | UNKNOWN; capability-gated | YES | YES | state.extra optional/fallback | optional/default in builder | UNKNOWN |
| `/staff-rating-detail` | ONBO-039 | `StaffRatingDetailScreen` | `lib/core/router/routes/onboarding_routes.dart:59` | none | YES | ratings.submit, grades.read | UNKNOWN; capability-gated | YES | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/submit-rating` | ONBO-041 | `SubmitRatingScreen` | `lib/core/router/routes/onboarding_routes.dart:70` | none | YES | ratings.submit, grades.read | UNKNOWN; capability-gated | YES | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/department-detail` | ONBO-037 | `DepartmentDetailScreen` | `lib/core/router/routes/onboarding_routes.dart:81` | none | YES | profiles.read | UNKNOWN; capability-gated | YES | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/academic-staff` | ONBO-033 | `AcademicStaffScreen` | `lib/core/router/routes/onboarding_routes.dart:93` | none | YES | profiles.read | UNKNOWN; capability-gated | YES | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/college-details` | ONBO-035 | `CollegeDetailsScreen` | `lib/core/router/routes/onboarding_routes.dart:104` | none | YES | profiles.read | UNKNOWN; capability-gated | UNKNOWN | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/college-departments` | ONBO-034 | `CollegeDepartmentsScreen` | `lib/core/router/routes/onboarding_routes.dart:115` | none | YES | profiles.read | UNKNOWN; capability-gated | UNKNOWN | YES | state.extra required | RouteArgumentRecoveryScreen | UNKNOWN |
| `/settings` | SETT-047 | `SettingsScreen` | `lib/core/router/routes/settings_routes.dart:10` | none | YES | profiles.self_edit | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/profile` | SETT-046 | `ProfileScreen` | `lib/core/router/routes/settings_routes.dart:14` | none | YES | profiles.self_edit | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/change-password` | SETT-044 | `ChangePasswordScreen` | `lib/core/router/routes/settings_routes.dart:15` | none | YES | profiles.self_edit | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/about` | SETT-043 | `AboutScreen` | `lib/core/router/routes/settings_routes.dart:19` | none | YES | profiles.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/privacy-policy` | SETT-045 | `PrivacyPolicyScreen` | `lib/core/router/routes/settings_routes.dart:20` | none | YES | profiles.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/biometrics` | SHAR-051 | `SecurityScreen` | `lib/core/router/routes/shared_routes.dart:12` | none | YES | profiles.self_edit | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/sessions` | SHAR-052 | `SessionsScreen` | `lib/core/router/routes/shared_routes.dart:16` | none | YES | profiles.self_edit | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/notifications` | SHAR-049 | `NotificationsScreen` | `lib/core/router/routes/shared_routes.dart:20` | none | YES | notifications.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/forums` | SHAR-048 | `ForumsScreen` | `lib/core/router/routes/shared_routes.dart:24` | none | YES | forums.access | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/conversations` | MESS-031 | `ConversationListScreen` | `lib/core/router/routes/shared_routes.dart:25` | none | YES | forums.access | UNKNOWN; capability-gated | YES | YES | none | N/A | UNKNOWN |
| `/conversations/:conversationId` | MESS-032 | `ConversationThreadScreen` | `lib/core/router/routes/shared_routes.dart:29` | none | YES | forums.access | UNKNOWN; capability-gated | UNKNOWN | YES | pathParameters | N/A | UNKNOWN |
| `/support` | SHAR-053 | `SupportScreen` | `lib/core/router/routes/shared_routes.dart:35` | none | YES | support.submit | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |
| `/tutorials` | SHAR-055 | `TutorialsScreen` | `lib/core/router/routes/shared_routes.dart:36` | none | YES | profiles.read | UNKNOWN; capability-gated | UNKNOWN | YES | none | N/A | UNKNOWN |

## Findings

- 59 route declarations across eight route modules; `/` and `/welcome` are aliases to `WelcomeScreen`.
- 59 screen files; `PlaceholderScreen` has no route and is a reusable UI component rather than a user destination.
- Routes requiring object payloads include management/staff/college detail destinations. Exact fallback behavior is implemented in route builders using `RouteArgumentRecoveryScreen`; route JSON flags routeExtra calls, which can include optional extras.
- Route guard has flat path capability map plus parameterized conversation matching; routes absent from capability map deny by default for authenticated access.
- No nested shell route in current router.
