# W03 source ownership and verification map

This is source/evidence mapping, not a second task register. The canonical Markdown tracker owns status. Directory/import facts do not establish feature completion. Every file still requires the applicable semantic contracts and verification.

## Composition and shared ownership

- `lib/main.dart`: Supabase initialization, TranslationProvider and the single production ProviderScope.
- `lib/core/app/horus_app.dart`: MaterialApp.router, active locale/theme and global presentation composition.
- `lib/core/config/supabase_client.dart`: the single canonical Supabase client provider. Actual source search finds the SDK singleton only here.
- `lib/core/auth/auth_provider.dart`: shared session/profile/permission state and lifecycle; existing profile and permission snapshots are retained.
- `lib/core/router/`: GoRouter route composition and guards. It necessarily imports feature entry screens; coarse directory cycles through composition are not proof of file-level import cycles.
- `lib/core/navigation/`: shell/destination/domain route map.
- `lib/core/theme/` and `lib/core/i18n/`: canonical theme resources and generated translation access; Slang sources remain assets/translations in every enabled locale.
- `lib/shared/`: reusable layout/widgets/utilities; feature-specific domain ownership must not migrate here merely because code is similar.
- `supabase/functions/chat-media/`: handler, content verification and private attachment processing seams; `password-recovery/`: recovery endpoint. No hosted state is inferred.
- `supabase/migrations/` and `supabase/tests/`: schema history and isolated SQL assertions. Applied history is inspection-only; no historical migration rewrite is authorized.
- Native platform roots and CI/tooling: build/runtime integration ownership; generated registrants and third-party wrappers are excluded from source refactoring.

## Actual feature directories

### academic

Course, attendance, grades, exam/timetable and academic staff interfaces; academic repositories own their data adapters.

57 non-generated Dart source files. Existing focused test files: 27. Run existing `flutter test --no-pub test/features/academic` when affected; this map does not claim that command ran.

Repository adapters: `lib/features/academic/data/repositories/academic_repository.dart`, `lib/features/academic/data/repositories/course_file_repository.dart`, `lib/features/academic/data/repositories/professor_repository.dart`, `lib/features/academic/data/repositories/s2_grading_repository.dart`, `lib/features/academic/data/repositories/staff_attendance_repository.dart`

State/composition entries: `lib/features/academic/presentation/providers/academic_summary_provider.dart`, `lib/features/academic/presentation/providers/action_plan_provider.dart`, `lib/features/academic/presentation/providers/course_catalog_provider.dart`, `lib/features/academic/presentation/providers/course_workspace_provider.dart`, `lib/features/academic/presentation/providers/department_projects_provider.dart`, `lib/features/academic/presentation/providers/exam_schedule_provider.dart`, `lib/features/academic/presentation/providers/professor_provider.dart`, `lib/features/academic/presentation/providers/s2_grading_provider.dart`, `lib/features/academic/presentation/providers/semester_provider.dart`, `lib/features/academic/presentation/providers/staff_attendance_provider.dart`, `lib/features/academic/presentation/providers/student_attendance_provider.dart`, `lib/features/academic/presentation/providers/student_grades_provider.dart`, `lib/features/academic/presentation/providers/student_schedule_provider.dart`

Representative presentation entry points: `lib/features/academic/presentation/screens/academic_progress_screen.dart`, `lib/features/academic/presentation/screens/action_plan_screen.dart`, `lib/features/academic/presentation/screens/attendance_reference_screen.dart`, `lib/features/academic/presentation/screens/attendance_screen.dart`

### auth

Sign-in/registration/recovery/account UI. Shared session/role state is owned by core/auth, not duplicated here.

5 non-generated Dart source files. Existing focused test files: 5. Run existing `flutter test --no-pub test/features/auth` when affected; this map does not claim that command ran.

Repository adapters: `lib/features/auth/data/password_recovery_repository.dart`

State/composition entries: none in this directory; ownership stays at the shared composition/caller seam.

Representative presentation entry points: `lib/features/auth/presentation/screens/access_pending_screen.dart`, `lib/features/auth/presentation/screens/forgot_password_screen.dart`, `lib/features/auth/presentation/screens/guest_registration_screen.dart`, `lib/features/auth/presentation/screens/login_screen.dart`

### colleges

Academic catalog, college/department/program presentation and catalog adapters; colleges.dart exposes the catalog entry contract.

13 non-generated Dart source files. Existing focused test files: 0. No feature-specific directory suite; inspect shared route/flow coverage before adding meaningful tests.

Repository adapters: none in this directory; ownership stays at the shared composition/caller seam.

State/composition entries: `lib/features/colleges/presentation/providers/academic_catalog_provider.dart`

Representative presentation entry points: `lib/features/colleges/presentation/catalog/academic_catalog_screens.dart`, `lib/features/colleges/presentation/screens/college_portal_screen.dart`

### enrollment

Registration, capacity, group/section choices, timetable preview and requests through enrollment repositories.

20 non-generated Dart source files. Existing focused test files: 8. Run existing `flutter test --no-pub test/features/enrollment` when affected; this map does not claim that command ran.

Repository adapters: `lib/features/enrollment/data/repositories/advisor_repository.dart`, `lib/features/enrollment/data/repositories/enrollment_repository.dart`, `lib/features/enrollment/data/repositories/registration_repository.dart`

State/composition entries: `lib/features/enrollment/presentation/providers/advisor_provider.dart`, `lib/features/enrollment/presentation/providers/invoice_provider.dart`

Representative presentation entry points: `lib/features/enrollment/presentation/screens/advisor_approval_screen.dart`, `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart`, `lib/features/enrollment/presentation/screens/invoices_screen.dart`, `lib/features/enrollment/presentation/screens/payment_screen.dart`

### feed

Posts/composer, reactions, comments and feed media presentation backed by post repositories.

21 non-generated Dart source files. Existing focused test files: 13. Run existing `flutter test --no-pub test/features/feed` when affected; this map does not claim that command ran.

Repository adapters: `lib/features/feed/data/repositories/post_repository.dart`

State/composition entries: `lib/features/feed/presentation/providers/feed_provider.dart`

Representative presentation entry points: `lib/features/feed/presentation/screens/create_post_screen.dart`, `lib/features/feed/presentation/screens/feed_screen.dart`, `lib/features/feed/presentation/widgets/full_screen_gallery.dart`

### institutional

Institutional announcements and institutional data contracts/repository; public institutional.dart is used by academic adapters.

5 non-generated Dart source files. Existing focused test files: 0. No feature-specific directory suite; inspect shared route/flow coverage before adding meaningful tests.

Repository adapters: `lib/features/institutional/data/repositories/institutional_repository.dart`

State/composition entries: `lib/features/institutional/presentation/providers/institutional_provider.dart`

Representative presentation entry points: none in this directory; ownership stays at the shared composition/caller seam.

### messaging

Conversations, media, presence, outbox, privacy and device-lock presentation/data seams. Route/inbox mutual imports require correction.

74 non-generated Dart source files. Existing focused test files: 31. Run existing `flutter test --no-pub test/features/messaging` when affected; this map does not claim that command ran.

Repository adapters: `lib/features/messaging/data/repositories/chat_media_repository.dart`, `lib/features/messaging/data/repositories/chat_presence_repository.dart`, `lib/features/messaging/data/repositories/conversation_repository.dart`

State/composition entries: `lib/features/messaging/presentation/providers/chat_audio_kind_provider.dart`, `lib/features/messaging/presentation/providers/chat_media_provider.dart`, `lib/features/messaging/presentation/providers/chat_outbox_provider.dart`, `lib/features/messaging/presentation/providers/chat_playback_provider.dart`, `lib/features/messaging/presentation/providers/chat_presence_provider.dart`, `lib/features/messaging/presentation/providers/chat_privacy_provider.dart`, `lib/features/messaging/presentation/providers/chat_private_read_provider.dart`, `lib/features/messaging/presentation/providers/chat_voice_provider.dart`, `lib/features/messaging/presentation/providers/college_people_provider.dart`, `lib/features/messaging/presentation/providers/conversation_provider.dart`

Representative presentation entry points: `lib/features/messaging/presentation/screens/conversation_list_screen.dart`, `lib/features/messaging/presentation/screens/conversation_thread_screen.dart`

### navigation

Destination registry/dashboard navigation; UI visibility is separate from backend authorization.

1 non-generated Dart source files. Existing focused test files: 0. No feature-specific directory suite; inspect shared route/flow coverage before adding meaningful tests.

Repository adapters: none in this directory; ownership stays at the shared composition/caller seam.

State/composition entries: none in this directory; ownership stays at the shared composition/caller seam.

Representative presentation entry points: `lib/features/navigation/presentation/screens/domain_landing_screen.dart`

### onboarding

Initial academic/profile selection and rating route presentation; not a second authentication or authorization system.

13 non-generated Dart source files. Existing focused test files: 0. No feature-specific directory suite; inspect shared route/flow coverage before adding meaningful tests.

Repository adapters: `lib/features/onboarding/data/repositories/onboarding_repository.dart`

State/composition entries: none in this directory; ownership stays at the shared composition/caller seam.

Representative presentation entry points: `lib/features/onboarding/presentation/screens/academic_staff_screen.dart`, `lib/features/onboarding/presentation/screens/college_departments_screen.dart`, `lib/features/onboarding/presentation/screens/college_details_screen.dart`, `lib/features/onboarding/presentation/screens/colleges_screen.dart`

### profiles

Profile data and directory queries/filter contracts; identity state remains core-owned.

7 non-generated Dart source files. Existing focused test files: 3. Run existing `flutter test --no-pub test/features/profiles` when affected; this map does not claim that command ran.

Repository adapters: `lib/features/profiles/data/repositories/profile_directory_repository.dart`, `lib/features/profiles/data/repositories/profile_repository.dart`

State/composition entries: `lib/features/profiles/presentation/providers/profile_directory_provider.dart`

Representative presentation entry points: none in this directory; ownership stays at the shared composition/caller seam.

### settings

Account, language/theme and settings presentation using existing shared state/services.

13 non-generated Dart source files. Existing focused test files: 7. Run existing `flutter test --no-pub test/features/settings` when affected; this map does not claim that command ran.

Repository adapters: none in this directory; ownership stays at the shared composition/caller seam.

State/composition entries: none in this directory; ownership stays at the shared composition/caller seam.

Representative presentation entry points: `lib/features/settings/presentation/screens/about_screen.dart`, `lib/features/settings/presentation/screens/change_password_screen.dart`, `lib/features/settings/presentation/screens/privacy_policy_screen.dart`, `lib/features/settings/presentation/screens/profile_screen.dart`

### shared

Legacy shared files, notifications, announcements/forums and session/message DTOs. Mixed feature ownership requires scoped boundary review.

20 non-generated Dart source files. Existing focused test files: 5. Run existing `flutter test --no-pub test/features/shared` when affected; this map does not claim that command ran.

Repository adapters: `lib/features/shared/data/repositories/shared_repository.dart`

State/composition entries: `lib/features/shared/presentation/providers/notification_provider.dart`, `lib/features/shared/presentation/providers/shared_data_providers.dart`

Representative presentation entry points: `lib/features/shared/presentation/screens/forums_screen.dart`, `lib/features/shared/presentation/screens/notifications_screen.dart`, `lib/features/shared/presentation/screens/security_screen.dart`, `lib/features/shared/presentation/screens/sessions_screen.dart`

### splash

Startup transition presentation; session state remains core-owned.

1 non-generated Dart source files. Existing focused test files: 0. No feature-specific directory suite; inspect shared route/flow coverage before adding meaningful tests.

Repository adapters: none in this directory; ownership stays at the shared composition/caller seam.

State/composition entries: none in this directory; ownership stays at the shared composition/caller seam.

Representative presentation entry points: `lib/features/splash/presentation/screens/splash_screen.dart`

### students

Student-facing data, group and digital-ID presentation/adapters; identity display overrides are not authoritative backend records.

9 non-generated Dart source files. Existing focused test files: 0. No feature-specific directory suite; inspect shared route/flow coverage before adding meaningful tests.

Repository adapters: none in this directory; ownership stays at the shared composition/caller seam.

State/composition entries: none in this directory; ownership stays at the shared composition/caller seam.

Representative presentation entry points: `lib/features/students/presentation/screens/digital_id_screen.dart`, `lib/features/students/presentation/screens/digital_id_screen_sections.dart`

### university

University/catalog/workspace presentation; existing colleges public catalog contract is reused.

2 non-generated Dart source files. Existing focused test files: 10. Run existing `flutter test --no-pub test/features/university` when affected; this map does not claim that command ran.

Repository adapters: none in this directory; ownership stays at the shared composition/caller seam.

State/composition entries: none in this directory; ownership stays at the shared composition/caller seam.

Representative presentation entry points: `lib/features/university/presentation/screens/university_home_screen.dart`

### welcome

Role-aware home/workspace presentation; authorization remains backend enforced.

1 non-generated Dart source files. Existing focused test files: 0. No feature-specific directory suite; inspect shared route/flow coverage before adding meaningful tests.

Repository adapters: none in this directory; ownership stays at the shared composition/caller seam.

State/composition entries: none in this directory; ownership stays at the shared composition/caller seam.

Representative presentation entry points: `lib/features/welcome/presentation/screens/welcome_screen.dart`

## Inspected concrete findings

- Production SDK singleton and ProviderScope: one canonical location each, no duplicate production ProviderContainer found. This is bounded composition evidence, not whole-program DI certification.
- No direct Supabase SDK table/RPC calls were found in feature presentation source after inspecting actual call shapes; generic Map.from/Path.from are not counted as backend calls.
- RegistrationScreen._refreshTimetableAndWindow receives raw list-of-map timetable rows from RegistrationRepository.fetchSelectedTimetable, then interprets nested course/professor/TA JSON in _timetableCard. This is a confirmed typed-boundary correction target.
- ScheduleBuilder._load stores untyped manager course/group results in widget state and later interprets preview JSON. Preserve its verified account-isolation key while moving application-data ownership and DTO mapping under the existing providers/repository seam.
- Digital-ID display overrides use a Map as a presentation input; do not automatically classify every map as raw backend leakage without following its source.
- shared_records.dart physically owns messaging and account-session records alongside other shared file/announcement/forum records. This is a confirmed mixed ownership review target; do not duplicate existing serialization while separating owners.
- File-level import/export graph: exactly one SCC (inbox and thread screen). The inbox uses the shared thread view; the route wrapper uses the inbox. There is no demonstrated runtime recursion, but presentation ownership must become one-way.
- Source searches find no Color(0x...) or Color.fromARGB/fromRGBO definitions in features/shared UI. Similar-looking shared surfaces are not automatically duplicate contracts. Token/translation semantics still require later source review.

## Verification gates

1. Source corrections: compare against preserved dirty bytes; run focused tests at the changed seam and retain all existing assertions.
2. All Dart changes: formatter, flutter analyze, custom_lint, architecture checks; configured generators only when their inputs changed.
3. State/privacy corrections: identity/scope transitions, delayed completion, cancellation, allowed and denied states.
4. Backend/schema changes, when eligible: existing isolated SQL/Auth/API/RLS/Storage/Realtime gates, never hosted data mutation.
5. Every module: separate SRP/OCP/LSP/ISP/DIP findings and evidence; no whole principle is closed by an import graph or a passing suite.

The current 290-test messaging/auth/router pass covers the bounded device-lock correction, not every module listed above. Previous 953-test evidence remains the prior full baseline until another complete run.
