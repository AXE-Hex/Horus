# W04 TA addition sheet ownership — 2026-11-04

A real-repository/HTTP regression reproduced stale TA creation when a pointer was pressed in the old academic context and released after college change or a same-frame context round trip. The initial run passed four controls and failed both obsolete-context cases. The existing shared UI-scope revision now owns the add sheet and command continuation. It closes only its own modal route on changed context, hides private choices while Auth refreshes, preserves the same-context sheet on refresh, and guards dispatch and completion. Existing payloads, backend/RLS, roles, routes and successful operations are preserved.

Verification: seven scope tests passed (`/tmp/horus-v4-w04-ta-add-final-seven.log`), then **14 combined new/legacy tests passed** (`/tmp/horus-v4-w04-ta-fixture-green.log`; `flutter test --no-pub --reporter expanded test/features/academic/staff_management_reference_test.dart test/features/academic/manage_tas_scope_test.dart`). Covers valid add/removal, college change, round trip and refresh with restored valid add. The refresh test waits one frame while a deliberate spinner is active rather than trying to settle an unending animation; its denial and recovery assertions are retained.

The full regression run exposed seven older staff fixture failures: their harness supplied no Auth identity and implicitly accessed the global uninitialized SDK after the new scope observation. Both harnesses now provide a real typed, ready professor profile and existing permission. All preexisting success/failure/cancellation/payload/layout assertions remain unchanged. Their pre-edit source is preserved in private `v4-staged/staff-fixture-before-2026-11-04.tar.gz`. The older local repository substitute is preserved for UI regressions only; new scope scenarios use the real repository with HTTP substitution. Neither is live database authorization evidence.

Analysis initially reported one missing-braces lint; corrected, final `flutter analyze --no-pub` reports zero issues. `dart run custom_lint` reports zero issues. `dart run tool/check_design_resources.dart` passes inline text/colors and enabled locale parity. The current full regression run is not yet a passing checkpoint; its initial seven fixture failures are recorded, not hidden. No new package, migration, hosted request, commit, release or deployment.

Original source/test backup: private `v4-staged/ta-add-sheet-before-2026-11-04.tar.gz`. Codebase-design and clean-code-guard informed reuse of the existing scope seam and owned route behavior; test-guard informed real identity models, paired allowed/denied external effects and preservation of existing assertions. APEX retrieval returned no results and reported a 200-file overlay limit; bounded live source inspection was used. Duplicate diagnosing-bugs recommendations were deduplicated; unrelated skill-creator was not loaded.

## Fingerprints

- `lib/features/academic/presentation/screens/manage_tas_screen.dart`: `91f002dca4f5e09086566f5f75cf079cd642993f62c8955385743856b083a904`

- `test/features/academic/manage_tas_scope_test.dart`: `eda80d7eb5a1c80f8074d6ea2913e06ead0e05695dc974159f75b93cb6954b52`

- `test/features/academic/staff_management_reference_test.dart`: `ce1b0c41ad01855b2dfbd21cc5db3c0dd30477a3cdfffd6c920b867ef08b35d8`
