# ARCH-7 Final Screen Migration Status

All original UI-A0C screen IDs are reconciled. Product-root and detail routes remain where still useful; this ledger describes architecture ownership, not a claim that every retained legacy detail page has been visually rewritten. Exact fields are in docs/evidence/arch7/final_screen_status.json.

| Screen ID | Current class | Route | Final domain | Final state | Replacement / route behavior |
|---|---|---|---|---|---|
| ACAD-001 | AcademicProgressScreen | /progress | UNIVERSITY | MIGRATED | University > Academic > Progress — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-002 | ActionPlanScreen | /action-plan | UNIVERSITY | MIGRATED | University > Academic records > Degree plan — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-003 | AttendanceScreen | /attendance | COURSES | MIGRATED | Course Workspace > Attendance; global attendance only when scope is not course-bound — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-004 | CoursesScreen | /courses | COURSES | MIGRATED | Courses > My courses / Catalog — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-005 | DailyScheduleScreen | /schedule | UNIVERSITY | MIGRATED | University > Academic > Timetable — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-006 | ExamScheduleScreen | /exam-schedule | UNIVERSITY | MIGRATED | University > Academic > Exam schedule — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-007 | GradesScreen | /grades | UNIVERSITY | MIGRATED | University > Academic records > Results, linked with Transcript — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-008 | ManageGroupsScreen | /manage-groups | COURSES | MIGRATED | Course Workspace > People > Groups — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-009 | ManageTasScreen | /manage-tas | COURSES | MIGRATED | Course Workspace > People > Teaching team — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-010 | ProfessorChatScreen | /professor-chat | MESSAGES | MERGED | Shared Messages conversation thread. — Compatibility adapter retained for old Professor Chat payload contract. |
| ACAD-011 | ProfessorDashboardScreen | /professor-dashboard | COURSES | LEGACY_REMOVED | Courses root plus University Operations and shared Messages — REDIRECT_ONLY_TO_COURSES |
| ACAD-012 | ProfessorProfileScreen | /professor-profile | PROFILE_MORE | MIGRATED | Profile / More > Directory profile (also linked from course People) — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-013 | ScheduleBuilderScreen | /schedule-builder | UNIVERSITY | MIGRATED | University > Operations > Schedule builder — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-014 | SpecializationProjectsScreen | /specialization-projects | UNIVERSITY | MIGRATED | University > Academic > Specialization projects — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-015 | SubjectResultsScreen | /subject-result | UNIVERSITY | MIGRATED | University > Academic records > Results > Subject analysis — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ACAD-016 | TranscriptScreen | /transcript | UNIVERSITY | MIGRATED | University > Academic records > Transcript — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| AUTH-017 | AccessPendingScreen | /access-pending | AUTH | MIGRATED | Auth > Access pending — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| AUTH-018 | ForgotPasswordScreen | /forgot-password | AUTH | MIGRATED | Auth > Forgot password / recovery — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| AUTH-019 | GuestRegistrationScreen | /guest-registration | AUTH | MIGRATED | Auth > Guest registration, linked from Welcome — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| AUTH-020 | LoginScreen | /login | AUTH | MIGRATED | Auth > Login — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| COLL-021 | CollegePortalScreen | /college-portal | UNIVERSITY | MIGRATED | University > Directory > College > detail — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ENRO-022 | AdvisorApprovalScreen | /advisor-approval | UNIVERSITY | MIGRATED | University > Operations > Registration review — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ENRO-023 | DeanAdvisorAssignmentScreen | /dean-assignment | UNIVERSITY | MIGRATED | University > Operations > Advising > Assignments — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ENRO-024 | InvoicesScreen | /invoices | UNIVERSITY | MIGRATED | University > Finance > Invoices — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ENRO-025 | PaymentScreen | /payment | UNIVERSITY | MIGRATED | University > Finance > invoice payment flow — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ENRO-026 | RegistrationScreen | /registration | UNIVERSITY | MIGRATED | University > Academic > Registration — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| FEED-027 | CreatePostScreen | /create-post | FEED | MIGRATED | Feed > Create post; contextual course announcement composer — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| FEED-028 | FeedScreen | /feed | FEED | MIGRATED | Feed > Global university feed — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| HOME-029 | ControlDashboardScreen | /control | SHARED | LEGACY_REMOVED | University root and Courses root — REDIRECT_ONLY_TO_UNIVERSITY |
| HOME-030 | HomeScreen | /home | SHARED | LEGACY_REMOVED | Feed primary destination — REDIRECT_ONLY_TO_FEED |
| MESS-031 | ConversationListScreen | /conversations | MESSAGES | MIGRATED | Messages > conversation list — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| MESS-032 | ConversationThreadScreen | /conversations/:conversationId | MESSAGES | MIGRATED | Messages > conversation detail — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ONBO-033 | AcademicStaffScreen | /academic-staff | UNIVERSITY | MIGRATED | University > Directory > College > staff — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ONBO-034 | CollegeDepartmentsScreen | /college-departments | UNIVERSITY | MIGRATED | University > Directory > College > departments — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ONBO-035 | CollegeDetailsScreen | /college-details | UNIVERSITY | COMPATIBILITY_ONLY | University > Directory; stable-ID consolidation remains future route work. — Existing payload-dependent directory route remains. |
| ONBO-036 | CollegesScreen | /colleges-selection | UNIVERSITY | MIGRATED | University > Directory > Colleges — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ONBO-037 | DepartmentDetailScreen | /department-detail | UNIVERSITY | MIGRATED | University > Directory > Department detail — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ONBO-038 | LanguageScreen | /language-selection | PROFILE_MORE | MIGRATED | Profile / More > Settings > Language — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ONBO-039 | StaffRatingDetailScreen | /staff-rating-detail | UNIVERSITY | MIGRATED | University > Directory > Staff profile > ratings — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ONBO-040 | StyleScreen | /ui-style-selection | PROFILE_MORE | MIGRATED | Profile / More > Settings > Appearance — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ONBO-041 | SubmitRatingScreen | /submit-rating | UNIVERSITY | MIGRATED | Staff profile > Submit rating sheet/form — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| ONBO-042 | ThemeScreen | /theme-selection | PROFILE_MORE | MIGRATED | Profile / More > Settings > Appearance > Theme — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SETT-043 | AboutScreen | /about | PROFILE_MORE | MIGRATED | Profile / More > Help > About — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SETT-044 | ChangePasswordScreen | /change-password | PROFILE_MORE | MIGRATED | Profile / More > Security > Change password — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SETT-045 | PrivacyPolicyScreen | /privacy-policy | PROFILE_MORE | MIGRATED | Profile / More > Privacy — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SETT-046 | ProfileScreen | /profile | PROFILE_MORE | MIGRATED | Profile / More > Profile — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SETT-047 | SettingsScreen | /settings | PROFILE_MORE | MIGRATED | Profile / More > Settings — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SHAR-048 | ForumsScreen | /forums | MESSAGES | COMPATIBILITY_ONLY | Messages > Forums compatibility surface; product semantics unresolved. — Read-only existing forum list remains; old no-op detail callback is documented. |
| SHAR-049 | NotificationsScreen | /notifications | PROFILE_MORE | MIGRATED | Profile / More > Notifications; global unread entry in shell — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SHAR-050 | PlaceholderScreen | — | SYSTEM | PRODUCT_DECISION | None; no feature behavior or route existed. — No route declaration; generic placeholder source removed. |
| SHAR-051 | SecurityScreen | /biometrics | PROFILE_MORE | MIGRATED | Profile / More > Security — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SHAR-052 | SessionsScreen | /sessions | PROFILE_MORE | MIGRATED | Profile / More > Security > Sessions — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SHAR-053 | SupportScreen | /support | PROFILE_MORE | MIGRATED | Profile / More > Help > Support — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SHAR-054 | TransitionScreen | /transition | SYSTEM | MIGRATED | System route transition/loading state, not a primary destination — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SHAR-055 | TutorialsScreen | /tutorials | PROFILE_MORE | MIGRATED | Profile / More > Help > Tutorials — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| SPLA-056 | SplashScreen | /splash | AUTH | MIGRATED | Auth > Splash / startup resolver — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| STUD-057 | DigitalIDScreen | /digital-id | PROFILE_MORE | MIGRATED | Profile / More > Digital ID — Existing route, permission, payload, and current data behavior retained in the owning domain. |
| STUD-058 | DashboardScreen | /dashboard | SHARED | LEGACY_REMOVED | University root (capability-by-capability actions also live across canonical domains) — REDIRECT_ONLY_TO_UNIVERSITY |
| WELC-059 | WelcomeScreen | /; /welcome | AUTH | MIGRATED | Auth > Welcome — Existing route, permission, payload, and current data behavior retained in the owning domain. |

## Retirement reconciliation

| UI-A1 decision | Current outcome |
|---|---|
| ACAD-007 GradesScreen → MERGE_INTO_SCREEN | Existing University academic-record route retained as compatibility detail; no transcript/GPA semantics changed. |
| ACAD-010 ProfessorChatScreen → MERGE_INTO_SCREEN | Thin compatibility route feeds the shared Messages thread; no second composer. |
| ACAD-011 ProfessorDashboardScreen → LEGACY_REPLACED | Source and parts removed; URL redirects to Courses. |
| HOME-029 ControlDashboardScreen → LEGACY_REPLACED | Source removed; URL redirects to University. |
| HOME-030 HomeScreen → LEGACY_REPLACED | Widget removed; /home redirects to Feed. |
| ONBO-035 CollegeDetailsScreen → MERGE_INTO_SCREEN | Payload-dependent detail retained to protect existing producers and recovery behavior. |
| SHAR-048 ForumsScreen → MERGE_INTO_SCREEN | Read-only real-data compatibility screen retained while thread/conversation semantics remain unresolved. |
| SHAR-050 PlaceholderScreen → REMOVE_AFTER_PARITY | Unrouted, generic placeholder class removed; no product behavior removed. |
| STUD-058 DashboardScreen → LEGACY_REPLACED | Source and parts removed; URL redirects to University. |

No renamed route was required. Four compatibility paths remain as redirects; there are no active dashboard widgets or builders.
