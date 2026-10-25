# Glass 2026 implementation

Date: 2026-10-24 (Africa/Cairo)
Reference: user-approved `Horus-Glass-UX-2026.zip`
Scope: presentation and responsive navigation; highest impact LEVEL 2.

## Scope and boundaries

The change owns shared presentation plus Feed, Messages, Courses, University,
Profile/More and Auth presentation. Riverpod, GoRouter, the five-domain shell,
route capabilities, backend repositories, schema and S1/S2/S3 contracts retain
their existing ownership. The source branch contains pre-existing staged
identity-security work; it is preserved and not staged, committed or pushed by
this task.

The execution path remains screen -> existing provider/controller -> existing
repository -> backend. The schedule reads `studentScheduleProvider`; catalog
access still uses `workspaceCourseIds`; university entries still use
`canAccessRouteForState`; sign-in keeps the original AuthController call and
initial destination resolver. No HTML data fixture or role selector enters
production paths.

## Changes

- Refreshed shared color/surface/radius/shadow tokens and Material component
  themes; static ambient background; bounded frosted headers and navigation.
- Floating compact navigation, medium rail and rounded expanded sidebar.
- Adaptive course and college grids; institutional banner and actual artwork.
- Updated university and feed composition; glass conversation rows and headers.
- Rebuilt sign-in and welcome presentation; preserved validation, domain suffix,
  keyboard flow, authentication and recovery navigation.
- Weekly/daily schedule with actual course IDs, session type, instructor, TA,
  room and group metadata. No generated academic schedule or enrollment writes.
- Theme-aware text in legacy attendance, teaching, projects and result views.
- Digital ID page chrome follows the theme; existing artwork/flip/identity
  behavior is retained.
- New localized copy in Arabic, English, German and Chinese; generated catalogs
  refreshed with `dart run slang`.
- Corrected college artwork paths to assets actually present in the repository.

## Validation

- Baseline `flutter analyze --no-pub`: passed before the changes.
- Final `flutter analyze --no-pub`: passed with no issues.
- Final `dart run custom_lint`: passed with no issues.
- `flutter test --no-pub --reporter expanded`: 350 tests passed.
- The focused visual harness also passed 10 tests while exporting screenshots.
- `flutter build web --no-pub`: production entry point built successfully.
- `git diff --check`: passed after formatting.
- Core-auth/router/repository/Supabase working-tree diff: empty against the
  pre-existing staged baseline for those paths.

The original flat-background theme expectations were updated to assert the
new ambient background and translucent surface roles. The institutional
navigation test now waits for its target to scroll into view before tapping;
its access and destination assertions remain enabled. Schedule-conflict
validation, route guards, identity isolation and future S2 states all pass.

The broad test run exposed a global ListTile selected-color interaction with
existing conflict cards. The selected background now stays local to the
navigation surfaces; Material ink remains visible without bypassing Flutter's
assertions. Missing college artwork paths were corrected to existing assets.
The visual harness awaits deferred locale loading before rendering Arabic.

No Android/iOS/Windows/macOS/Linux build or physical-device verification was
run. These widget tests and the isolated visual fixture are not authenticated
backend E2E or a production deployment.

## Runtime evidence

An explicitly selected test-only web entry point renders actual Flutter
components using isolated fixtures. It does not initialize Supabase and is not
a production route. Widget tests cover six representative device widths plus
320px with 2x text, Arabic/English, light/dark, daily filtering, course opening
and disabling transparency effects. These are not authenticated backend E2E.

## Deliberate limits

The archive contains examples of future bulk roster membership, QR camera
attendance and mock role-based hubs. Those examples are not backend contracts.
This task does not create their tables, RPCs, authorization rules or production
data. Existing future/unavailable states remain truthful. No database migration,
remote data operation, payment transaction, new dependency, commit, push or
production deployment is performed.


## Code and test review

`clean-code-guard`: 5 fixed, 0 flagged for author.

- `horus_glass_surface.dart`: kept a Material ancestor inside the decorated
  surface so ListTile ink and selected states are visible.
- `horus_app.dart`: moved the visual-effects provider watch into widget build.
- `login_screen.dart`: replaced unavailable SDK tooltip getters with localized
  project-owned labels, preserving sign-in and recovery behavior.
- `college_catalog.dart`: replaced nonexistent photo paths with verified artwork.

- `courses_screen.dart`: let the Material chevron mirror itself once in RTL,
  avoiding the double reversal exposed during visual review.

`test-guard`: no remaining findings. Fixtures and optional image exports are
owned by tests, models are real typed instances, and tests check visible
filtering/navigation/overflow behavior rather than private helper calls.

HEAD before and after: `f11cb0e0eac6233d82038ad7133eeb464e03282c`.
Branch: `audit/phase2-identity-security`. No commit, staging, push or deployment.
