# W04 grade command scope isolation — 2026-11-04

## Reproduction and implementation

A real widget/repository test held the `save_s2_grade_mark_batch` HTTP response, changed the same user's college scope, and released the response. Before the correction the client then called `submit_s2_grading_context` for the previous context. Evidence: `/tmp/horus-v4-w04-grade-scope-red.log`. The earlier sign-out-only probe passed because the parent removed the screen; it did not establish same-user scope safety.

The registration presentation-scope seam now has two real consumers, so its implementation moved to the canonical core/auth owner as `authenticated_ui_scope_provider.dart`. No duplicate provider or alternate state manager was introduced. Registration imports the canonical owner. Its earlier report's feature-local provider path is historical; the moved source is now canonical.

The grade screen keys its existing editor by scope revision and course ID. Changed scopes discard private controllers and draft entries; identity loading hides retained same-scope state. Every existing save, submit, absence, component editing/deletion and TA grant flow checks scope before applying asynchronous effects or starting follow-up mutations. A positive control confirms that normal save followed by submit still runs. Existing repository/RPC contracts, permissions and backend policies were not changed. An already dispatched write cannot be recalled; database authorization remains the trusted boundary.

## Verification

- Red HTTP-boundary regression observed both save and obsolete submit; repaired case observes save only and no obsolete success toast.
- Positive current-scope control observes both operations and success feedback. New-scope input restores the authoritative fixture mark rather than the old draft.
- `flutter test --no-pub --reporter expanded test/features/academic test/features/enrollment test/core/auth test/core/router`: **278 passed**, exit 0 (`/tmp/horus-v4-w04-academic-auth-regressions.log`).
- Initial focused grade and registration run: **12 passed**, exit 0.
- Analysis and custom lint: no issues, exit 0. Relevant source/test files formatted.
- Existing responsive, RTL and dark-theme grade tests retained and passed. This does not establish a real backend write, physical-device, production or whole-application completion claim.

## Architecture / independent SOLID observations

Bounded review only: SRP separates cache identity from editor rendering and backend authorization; OCP preserves existing repository contracts and RPC variants; LSP preserves public screen constructor behavior and existing Notifier lifecycle; ISP adds no unused broad interface; DIP uses the existing Riverpod-injected auth/repositories. These observations do not close any repository-wide SOLID contract. Widget-owned grade mutation orchestration and dynamic translation access remain candidates for scheduled implementation waves.

## Preservation / skills

Exact pre-edit grade files are archived privately in `v4-staged/grade-lifecycle-before-2026-11-04.tar.gz`. Existing unrelated changes remain intact. Codebase-design informed reuse after the second actual consumer appeared. Clean-code-guard removed duplicate guards and preserved existing implementations. Test-guard informed HTTP-boundary substitution, real state objects, and paired positive/negative controls. Flutter widget-test workflow informed input, dialog, scope transition and rendered-state assertions. No new skills or dependencies installed.

## Source fingerprints

- `lib/core/auth/authenticated_ui_scope_provider.dart`: `049a5a4faf408d3d15617eb3107483ce7422fa37790062b4b21374061f8a0362`
- `lib/features/academic/presentation/screens/course_grades_screen.dart`: `a9ac6fba88df36b5d0ffdb0eb87dc53f1d6c36535722cf7b4f73238c60defeb8`
- `test/features/academic/s2_grades_workspace_test.dart`: `f0e6dfe83745fbc12f06fc85f87c4bfa03e29070e7b28bddef56f426619b2b04`
- `lib/features/enrollment/presentation/screens/registration_screen.dart`: `49a997513f4b46ee3a4498234122a460c4a10d0b063b667eab75f4d3e0f7f9da`
