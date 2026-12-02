# W04 academic staff loading-route ownership — 2026-11-04

## Reproduction

A staff lookup opened a loading dialog, then unconditionally popped the root navigator after its HTTP response. If the user had already dismissed that dialog with Back, the callback instead popped the underlying staff page. Missing-record and denied-response variants both reproduced this; non-cancelled controls passed. The first test setup referenced a missing feature test directory, which was created. An initial route assertion incorrectly inspected URL reflection for an imperative push; it was corrected to the current screen's GoRouterState without changing the required `/staff` destination. Setup/initial logs are retained separately; the corrected red run had two passing controls and two genuine failures.

## Correction

The existing handler now captures its own DialogRoute and navigator, observes route dismissal, and closes only that owned route. An obsolete or disposed view cannot navigate or surface late errors. If another route is above the loading dialog, cleanup removes only the captured loading route. Normal dismissal animation and inherited themes are preserved. Lookup errors become the existing localized error state; navigation is outside the lookup exception boundary. Existing profile IDs, destination, query parameters, extra payload, backend calls and layout remain intact.

The already-returned ProfessorProfile type is re-exported through the academic public API for the explicit local result, preserving type identity without duplicating models or adding backend abstractions. No roles, permissions, RLS, database, API implementation or product feature changed.

## Verification

- `flutter test --no-pub --reporter expanded test/features/onboarding/academic_staff_navigation_lifecycle_test.dart test/features/academic/professor_repository_compatibility_test.dart test/core/router`: **79 passed**, exit 0 (`/tmp/horus-v4-w04-staff-dialog-green.log`).
- Final inherited-theme preservation subset: **4 passed**, exit 0 (`/tmp/horus-v4-w04-staff-dialog-theme.log`).
- Analysis/custom lint: no issues. The app screen, GoRouter and command repository are real; only the rendered directory snapshot and HTTP boundary are fixtures. No live Auth/RLS verification or successful complete profile-detail backend workflow is claimed.
- The earlier full-suite snapshot passed **968 tests before the newer TA confirmation and staff-dialog changes**. It is not promoted to current-source full verification.

## Preservation / skills

Original source archived privately in `v4-staged/staff-dialog-before-2026-11-04.tar.gz`; dirty public barrel preserved in `v4-staged/staff-dialog-public-contract-before-2026-11-04.tar.gz`. Codebase-design and clean-code-guard informed explicit route ownership, separate cleanup/query functions, and a named public result type instead of a duplicate model. Test-guard and Flutter widget-test workflow informed actual Back/lookup sequencing and paired cancellation/error controls. Existing repository navigation instructions were consulted. No new skills, dependencies, hosted changes, commits, pushes or deployments.

Source fingerprints:

- `lib/features/onboarding/presentation/screens/academic_staff_screen.dart`: `07e72b57c4d4dbe072c5981ef7f6e3218c09a2ef243be30ebbbd9660d9c8c446`
- `lib/features/academic/academic.dart`: `d17adeae2b736919eb87312652b34dc2c98db31511c63439638d05de6741ce4d`
- `test/features/onboarding/academic_staff_navigation_lifecycle_test.dart`: `d0f760b3c1c027c0a0768cc19c6812196525c2877109a5381f2a7ed9cc61c1c0`
