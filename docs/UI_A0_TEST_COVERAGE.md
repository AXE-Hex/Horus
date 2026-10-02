# UI-A0 Test Coverage Mapping

Static file-reference mapping only; no tests run and test existence does not prove screen behavior.

| Screen group | Widget test | Unit/model/repository test | Route test | Integration/live DB test |
|---|---|---|---|---|
| Authentication: login, recovery, guest registration | PARTIAL (`test/features/auth/login_screen_test.dart`) | YES/PARTIAL (`test/core/auth/*`) | PARTIAL (`test/core/router/route_guard_test.dart`) | NO |
| Feed / post creation / media | PARTIAL (`test/features/feed/presentation/media_grid_test.dart`) | YES/PARTIAL (`test/features/feed/data/post_media_path_test.dart`) | PARTIAL | NO |
| Conversations/thread | PARTIAL (`test/features/messaging/conversation_responsive_layout_test.dart`) | PARTIAL (typed repository/model coverage) | PARTIAL | NO |
| Registration | PARTIAL (layout/runtime evidence in existing S1 documents) | YES (`test/features/enrollment/domain/*`, repository/model tests) | PARTIAL | NO automated integration suite found; S1 runtime evidence is manual/existing |
| Schedule builder | PARTIAL (`test/features/academic/schedule_builder_layout_test.dart`; navigation test) | PARTIAL (registration rules/repository contracts) | YES/PARTIAL (`schedule_builder_navigation_test.dart`) | NO automated integration suite |
| Academic records/grades/attendance/exams | PARTIAL (`academic_summary_test.dart`) | PARTIAL (`academic` repository/model tests) | PARTIAL | NO |
| Settings/profile | PARTIAL (`settings_responsive_layout_test.dart`) | PARTIAL (profile directory model) | PARTIAL | NO |
| Digital ID | NO direct screen widget test found | PARTIAL (theme repository/model) | PARTIAL | NO |
| Institutional/onboarding pages | NO direct screen widget test found | PARTIAL (institutional and profile model tests) | PARTIAL | NO |
| Support, forums, tutorials, sessions, notifications, payment/invoices | NO direct screen widget test found | PARTIAL / NO per individual contract | PARTIAL | NO |
| Dashboard destinations | NO dedicated widget journey tests found | PARTIAL via academic summary/repository tests | PARTIAL | NO |

Route/back-navigation tests and responsive tests cover shared behavior, not every role-to-screen action. There are 39 Flutter test files, 9 SQL test files under `supabase/tests`, and a support harness at `integration_test/support/horus_harness.dart`; no integration test file was found.
