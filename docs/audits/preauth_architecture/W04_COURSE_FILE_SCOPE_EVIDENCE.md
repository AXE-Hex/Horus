# W04 course-file action scope — 2026-11-04

## Reproduced defect

The real course-file repository reauthorized metadata and requested a short-lived signed URL. If the same user changed colleges while signing was pending, the widget checked only user ID and still handed the previous-scope URL to the native launcher. The red test observed this external-launch request (`/tmp/horus-v4-w04-course-file-scope-red.log`). This is a client action-lifecycle defect, not proof that hosted RLS permitted a forbidden request.

## Correction

Reuse the canonical authenticated UI-scope revision, retaining its subscription during the pending action. Capture course/file IDs and require current readiness, scope revision and matching widget identity before launching or displaying an error. Unready identity disables the existing menu. Existing open/download controls, repository metadata checks, Storage signing, routes and backend policies remain unchanged.

Previously issued signed URLs are not revoked by this client correction, and already-dispatched server/native requests cannot be recalled. Existing server authorization remains authoritative; no new backend or signing policy was introduced.

## Verification

- A current-scope positive control requests one native launch.
- College change while signing requests no launch.
- Same-frame college round trip requests no launch, proving retained revision history is used.
- `flutter test --no-pub --reporter expanded test/features/academic/course_file_actions_scope_test.dart test/features/academic/course_file_repository_test.dart test/features/academic/course_workspace_screen_test.dart`: **24 passed**, exit 0 (`/tmp/horus-v4-w04-course-file-scope-green.log`).
- Analysis initially reported two missing-brace style diagnostics in the new fixture. Braces corrected without changing assertions; final analysis no issues, exit 0. Custom lint clean.
- `flutter build web --no-pub`: **PASS**, exit 0, built `build/web` in 85.2 seconds (`/tmp/horus-v4-w04-web-build.log`). Build only; no deployment or runtime/physical-device claim.
- Native launcher and HTTP are controlled external boundaries. Actual OS app opening, live backend access and hosted policy changes were not performed.

## Preservation / skills

Pre-edit dirty source archived privately as `v4-staged/course-file-scope-before-2026-11-04.tar.gz`. Existing colors, translations, layout and all unrelated user changes preserved. Codebase-design informed reuse of the existing scope owner; clean-code-guard checked focused action ownership and unchanged repository behavior; test-guard and Flutter widget-test workflow informed paired positive/negative controls and real repository/state use with HTTP/native-only substitution.

## Source fingerprints

- `lib/features/academic/presentation/widgets/course_file_actions.dart`: `b18ed3e69e083b9a553cc042848f99ac06b471c562ae4b8d6b622584c7343bad`
- `test/features/academic/course_file_actions_scope_test.dart`: `524b15c9ee63c5197ebf8b11897793699b40868263548117d730d153517fdbe9`
