# UI-A0 Screen Duplication Report

Source-pattern findings only; screens/components are not merged. Similar labels or shared repository source do not by themselves establish duplicate purpose.

## Similar-purpose screens / role variants

| Group | Screens/components | Shared purpose/behavior | Difference and migration dependency |
|---|---|---|---|
| Dashboard aggregates | STUD-058 DashboardScreen; HOME-029 ControlDashboardScreen; ACAD-011 ProfessorDashboardScreen | Role-oriented summaries and destination shortcuts | Distinct student, academic staff, and professor functions; dashboard migration ledger preserves every unique action/data field. |
| Academic result views | ACAD-007 GradesScreen; ACAD-015 SubjectResultsScreen; ACAD-016 TranscriptScreen; ACAD-001 AcademicProgressScreen | Student academic record/progress display | Current semester grade cards, analysis modes, transcript timeline and requirement progress are distinct outputs and need shared data contract review. |
| Schedule views | ACAD-005 DailyScheduleScreen; ACAD-006 ExamScheduleScreen; ACAD-013 ScheduleBuilderScreen | Schedule-related data and day/date selection | Student published schedule, exam calendar and administrative schedule authoring have different roles and mutations. |
| Institutional college views | COLL-021 CollegePortalScreen; ONBO-035 CollegeDetailsScreen; ONBO-034 CollegeDepartmentsScreen; ONBO-033 AcademicStaffScreen | College/departments/staff data | Legacy vs institutional repository/provider paths overlap; route payload models and display sections differ. |
| Profile identity views | SETT-046 ProfileScreen; ACAD-012 ProfessorProfileScreen; STUD-057 DigitalIDScreen; dashboard embedded ID card | Person identity values | Editable account profile, academic directory card, student credential and dashboard preview serve distinct tasks. |
| Conversations | ACAD-010 ProfessorChatScreen; MESS-032 ConversationThreadScreen | Message display/composer mechanics | TA team chat is a profile-specific entry to a conversation; general thread route uses conversation id and shared repository/model. |
| Invoice/payment | ENRO-024 InvoicesScreen; ENRO-025 PaymentScreen | Financial summary and payment entry | Invoice list actions include local filter/download affordance; payment screen currently displays methods without a processor submit flow. |

## Repeated component families (import/source evidence)

- Glass: `GlassContainer`, `GlassScaffold`, `GlassSliverAppBar` recur across academic, onboarding, profile, dashboard, and identity surfaces; shared implementations are in `lib/features/shared/presentation/widgets/` (plus `lib/shared/widgets/`).
- Back/app bars: standard `AppBar`, `GlassSliverAppBar`, `HorusGlassAppBar`, local custom app bars; variation includes custom directional back affordances and `context.backToHorus()`.
- Empty/loading/error: repeated `CircularProgressIndicator`, localized error and no-data branches, custom skeletons in invoice/feed/conversation families; implementation is not consolidated into one visible pattern.
- Cards/status: `AppCard`, `AppBadge`, `AppProgressBar`, `GlassContainer`, `_BentoCard`, `_InvoiceCard`, course/attendance/grade cards; many domain-specific visuals.
- Forms: email/password auth, guest registration, profile editing, rating, post composer, password change, registration selectors; varying validation and submission path.
- Tables/lists: course/exam/attendance/grades, messages, staff, invoices and sessions are list-based; control dashboard uses responsive Wrap cards.

## No-op and fake/static data findings

Ten no-op callback sites (all exact file/line/control details in action matrix): 4 Feed, 1 Forums, 2 Professor dashboard quick/management/announcement controls, 1 specialization-project action, 1 professor chat send-like affordance, and 1 post-card/context action. The Digital ID dashboard preview contains literal placeholder dashes for GPA/level/term/expiry; seeded random card circuitry/patterns are decorative deterministic graphics, not mock academic records. Static payment brand methods and privacy content are product static content, not backend fixtures. Search found no identified MOCK_RUNTIME_DATA screen dataset; mock runtime screen count: 0 identified; evidence is not proof against API-seeded fixtures outside UI source.
