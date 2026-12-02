# W04 registration preview ordering — 2026-11-04

A real registration screen/repository test selected one course, held its status RPC, selected a second course, received the newer status, and released the old response. The old status then replaced the selected-credit limit for the current selection. The red test failed after the obsolete response was released (`/tmp/horus-v4-w04-registration-preview-red.log`). Both payloads conform to the existing server contract; the fixture does not represent official academic policy or a hosted write.

The existing refresh method now captures group/section/course IDs once and uses a local request revision for completion ownership. Both chained queries, final UI updates and failure effects require the current revision and authenticated UI scope. This prevents mixed selections and obsolete success/error effects. No scheduling records, policy, route, backend, UI design or repository contract changed.

Verification: **31 passed**, exit 0 via `flutter test --no-pub --reporter expanded test/features/enrollment test/features/academic/schedule_builder_identity_test.dart` (`/tmp/horus-v4-w04-registration-preview-green.log`). Delayed-success and delayed-forbidden variants retain the newer credit limit and show no obsolete policy error. Analysis/custom lint clean. Existing selection/review/card presentation remains byte-preserved relative to the original scope snapshot.

The previous complete source snapshot passed **961 Flutter tests** before this request-guard correction. That full result is not promoted to the new source snapshot; current-source focused results are stated separately. Widget-owned authoritative server state and pending-preview submission readiness remain scheduled under ARCH-MODULE-SCHEDULE-STATE-001. This correction does not close W04 or certify complete Riverpod ownership.

Exact pre-edit current source/test archived privately as `v4-staged/registration-preview-before-2026-11-04.tar.gz`. Codebase-design and clean-code-guard informed the bounded completion ownership seam and captured selection; test-guard and Flutter widget-test workflow informed real state/repository use, controlled HTTP completion and distinct obsolete-success/error behavior. No dependencies, hosted changes, commits or publication.

Source fingerprints:

- `lib/features/enrollment/presentation/screens/registration_screen.dart`: `07130c8f78fb6fd5acff544757b5378f4489b38c9115b41c531961f431cb993f`
- `test/features/enrollment/registration_identity_test.dart`: `f0a97abca27cbbe2fd82b5d34e9442d06b2cac05d755507999e7bade1e790dc5`
