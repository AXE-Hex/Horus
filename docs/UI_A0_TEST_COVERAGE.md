# UI-A0 Test Coverage Mapping

Static source-reference mapping only; no tests were run. Found 39 Flutter `*_test.dart` files under test/integration_test. SQL database test files are catalogued separately. A matched repository/provider test does not imply screen journey coverage.

| Screen ID | Class | Widget | Unit/model/provider/repository | Route | Database test | Integration/manual | Exact matching tests |
|---|---|---|---|---|---|---|---|
| ACAD-001 | `AcademicProgressScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| ACAD-002 | `ActionPlanScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| ACAD-003 | `AttendanceScreen` | NO | YES/PARTIAL | NO | NO | NO screen-level integration match | `test/core/data/typed_domain_records_test.dart` |
| ACAD-004 | `CoursesScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/shared/layout/horus_adaptive_scaffold_test.dart`, `test/features/academic/schedule_builder_layout_test.dart`, `test/features/auth/startup_identity_test.dart`, `test/features/home/schedule_builder_navigation_test.dart`, `test/features/shared/data/models/audit_typed_records_test.dart`, `test/features/enrollment/domain/registration_eligibility_test.dart`, `test/core/auth/authorization_test.dart`, `test/core/router/route_guard_test.dart`, `test/core/data/typed_domain_records_test.dart` |
| ACAD-005 | `DailyScheduleScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/academic/schedule_builder_layout_test.dart`, `test/features/home/schedule_builder_navigation_test.dart`, `test/features/enrollment/domain/registration_rules_test.dart`, `test/core/router/route_guard_test.dart`, `test/core/data/typed_domain_records_test.dart` |
| ACAD-006 | `ExamScheduleScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| ACAD-007 | `GradesScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/academic/academic_summary_test.dart`, `test/features/auth/startup_identity_test.dart`, `test/features/enrollment/domain/registration_eligibility_test.dart`, `test/core/auth/authorization_test.dart`, `test/core/router/route_guard_test.dart`, `test/core/data/typed_domain_records_test.dart` |
| ACAD-008 | `ManageGroupsScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ACAD-009 | `ManageTasScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_guard_test.dart`, `test/core/router/route_arguments_test.dart` |
| ACAD-010 | `ProfessorChatScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ACAD-011 | `ProfessorDashboardScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/auth/startup_identity_test.dart`, `test/core/router/route_guard_test.dart` |
| ACAD-012 | `ProfessorProfileScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ACAD-013 | `ScheduleBuilderScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/academic/schedule_builder_layout_test.dart`, `test/features/home/schedule_builder_navigation_test.dart`, `test/core/router/route_guard_test.dart` |
| ACAD-014 | `SpecializationProjectsScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| ACAD-015 | `SubjectResultsScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| ACAD-016 | `TranscriptScreen` | NO | YES/PARTIAL | NO | NO | NO screen-level integration match | `test/features/academic/academic_summary_test.dart` |
| AUTH-017 | `AccessPendingScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/auth/startup_identity_test.dart`, `test/core/router/route_guard_test.dart` |
| AUTH-018 | `ForgotPasswordScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_guard_test.dart` |
| AUTH-019 | `GuestRegistrationScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_guard_test.dart` |
| AUTH-020 | `LoginScreen` | YES | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/auth/login_screen_test.dart`, `test/features/auth/startup_identity_test.dart`, `test/core/auth/authorization_test.dart`, `test/core/router/route_guard_test.dart` |
| COLL-021 | `CollegePortalScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ENRO-022 | `AdvisorApprovalScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| ENRO-023 | `DeanAdvisorAssignmentScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| ENRO-024 | `InvoicesScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/enrollment/data/models/invoice_model_test.dart`, `test/core/router/route_guard_test.dart` |
| ENRO-025 | `PaymentScreen` | NO | YES/PARTIAL | NO | NO | NO screen-level integration match | `test/features/enrollment/data/models/invoice_model_test.dart` |
| ENRO-026 | `RegistrationScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | MANUAL existing evidence | `test/features/academic/schedule_builder_layout_test.dart`, `test/features/enrollment/domain/registration_eligibility_test.dart`, `test/features/enrollment/domain/registration_rules_test.dart`, `test/features/enrollment/data/models/registration_models_test.dart`, `test/features/enrollment/data/repositories/registration_repository_test.dart`, `test/features/enrollment/data/repositories/registration_capacity_test.dart`, `test/core/router/route_guard_test.dart`, `test/core/data/typed_domain_records_test.dart` |
| FEED-027 | `CreatePostScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| FEED-028 | `FeedScreen` | YES | YES/PARTIAL | NO | NO | NO screen-level integration match | `test/features/feed/feed_responsive_layout_test.dart`, `test/features/feed/presentation/media_grid_test.dart`, `test/features/feed/data/post_media_path_test.dart`, `test/core/data/db_row_model_test.dart` |
| HOME-029 | `ControlDashboardScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/auth/startup_identity_test.dart`, `test/features/home/schedule_builder_navigation_test.dart`, `test/features/feed/presentation/media_grid_test.dart` |
| HOME-030 | `HomeScreen` | YES | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/shared/layout/horus_adaptive_scaffold_test.dart`, `test/shared/widgets/app_button_test.dart`, `test/features/feed/feed_responsive_layout_test.dart`, `test/features/academic/schedule_builder_layout_test.dart`, `test/features/auth/login_screen_test.dart`, `test/features/auth/startup_identity_test.dart`, `test/features/messaging/conversation_responsive_layout_test.dart`, `test/features/settings/settings_responsive_layout_test.dart`, `test/features/home/schedule_builder_navigation_test.dart`, `test/features/feed/presentation/media_grid_test.dart`, `test/core/router/route_guard_test.dart`, `test/core/router/back_navigation_test.dart`, `test/core/router/route_arguments_test.dart`, `test/core/i18n/device_locale_test.dart`, `test/core/utils/responsive_helper_test.dart` |
| MESS-031 | `ConversationListScreen` | YES | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/features/messaging/conversation_responsive_layout_test.dart`, `test/core/router/route_guard_test.dart` |
| MESS-032 | `ConversationThreadScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| ONBO-033 | `AcademicStaffScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ONBO-034 | `CollegeDepartmentsScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ONBO-035 | `CollegeDetailsScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ONBO-036 | `CollegesScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| ONBO-037 | `DepartmentDetailScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ONBO-038 | `LanguageScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_guard_test.dart` |
| ONBO-039 | `StaffRatingDetailScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ONBO-040 | `StyleScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_guard_test.dart` |
| ONBO-041 | `SubmitRatingScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_arguments_test.dart` |
| ONBO-042 | `ThemeScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_guard_test.dart` |
| SETT-043 | `AboutScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| SETT-044 | `ChangePasswordScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| SETT-045 | `PrivacyPolicyScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| SETT-046 | `ProfileScreen` | YES | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/shared/layout/horus_adaptive_scaffold_test.dart`, `test/features/academic/professor_repository_compatibility_test.dart`, `test/features/academic/schedule_builder_layout_test.dart`, `test/features/auth/startup_identity_test.dart`, `test/features/messaging/conversation_responsive_layout_test.dart`, `test/features/home/schedule_builder_navigation_test.dart`, `test/features/shared/data/models/audit_typed_records_test.dart`, `test/features/profiles/data/directory_profile_model_test.dart`, `test/core/auth/authorization_test.dart`, `test/core/router/route_guard_test.dart`, `test/core/router/back_navigation_test.dart`, `test/core/router/route_arguments_test.dart`, `test/core/data/typed_domain_records_test.dart`, `test/core/data/db_row_model_test.dart`, `test/core/data/base_repository_test.dart` |
| SETT-047 | `SettingsScreen` | YES | NO | NO | NO | NO screen-level integration match | `test/features/settings/settings_responsive_layout_test.dart` |
| SHAR-048 | `ForumsScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/shared/layout/horus_adaptive_scaffold_test.dart`, `test/core/router/route_guard_test.dart` |
| SHAR-049 | `NotificationsScreen` | NO | YES/PARTIAL | NO | NO | NO screen-level integration match | `test/features/shared/data/models/audit_typed_records_test.dart` |
| SHAR-050 | `PlaceholderScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| SHAR-051 | `SecurityScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| SHAR-052 | `SessionsScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| SHAR-053 | `SupportScreen` | NO | YES/PARTIAL | NO | NO | NO screen-level integration match | `test/features/feed/presentation/media_grid_test.dart`, `test/core/i18n/device_locale_test.dart` |
| SHAR-054 | `TransitionScreen` | NO | NO | YES/PARTIAL | NO | NO screen-level integration match | `test/core/router/route_guard_test.dart` |
| SHAR-055 | `TutorialsScreen` | NO | NO | NO | NO | NO screen-level integration match | none |
| SPLA-056 | `SplashScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/auth/startup_identity_test.dart`, `test/core/router/route_guard_test.dart` |
| STUD-057 | `DigitalIDScreen` | NO | YES/PARTIAL | NO | NO | NO screen-level integration match | `test/features/auth/startup_identity_test.dart` |
| STUD-058 | `DashboardScreen` | NO | YES/PARTIAL | YES/PARTIAL | NO | NO screen-level integration match | `test/features/auth/startup_identity_test.dart`, `test/features/home/schedule_builder_navigation_test.dart`, `test/core/router/route_guard_test.dart` |
| WELC-059 | `WelcomeScreen` | NO | NO | NO | NO | NO screen-level integration match | none |

No tests were run for this audit. Related files are not counted as end-to-end screen verification unless the source explicitly exercises the screen/action. `integration_test/support/horus_harness.dart` is support code, not a test case.
