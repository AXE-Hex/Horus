# ARCH-4 Messages Test Report

## Focused coverage

- Existing responsive Messages widget test renders the conversation root at 390, 768, and 1440 logical pixels.
- New thread tests cover Professor Chat's current group lookup and member count, incoming/own sender identification, LTR and mixed-language content, empty-send disablement, 44 px targets, successful keyboard send with trimmed input and draft clear, failed-send draft retention, generic error presentation without backend exception text, and Arabic RTL with dark theme and enlarged text. A Forums compatibility test verifies the real record fields are represented and the unresolved row is not tappable.
- Existing route tests cover nested conversation shell-domain mapping and Professor Chat missing-`state.extra` recovery. Existing app-shell tests cover primary domain state/selection behavior.
- A missing/unauthorized conversation fixture verifies the shared thread returns its localized unavailable state without exposing a backend exception; route guard tests verify `forums.access` admission.
- These are widget/router tests, not live Supabase or end-to-end delivery tests.

## Full regression and build

- Full Flutter suite: **180/180 PASS** (baseline 172; eight added test cases).
- Messaging-specific coverage: **11/11 PASS** across 390/768/1440 responsive cases, RTL/LTR, dark/light, text scaling, Professor Chat group lookup/member count, missing conversation, thread send states, and read-only Forums compatibility.
- `dart format --output=none --set-exit-if-changed .`: PASS, 299 files, no changes.
- `dart analyze`: PASS.
- `dart run custom_lint`: PASS.
- Android debug APK: PASS.
- Web build: PASS.
- Android release APK: PASS.
- Android App Bundle: PASS.
- Linux debug: PASS.
- Linux release: PASS.
- `git diff --check` and machine-readable JSON parsing: PASS.

ADB runtime is blocked: local ADB daemon startup failed because the environment denied binding its local socket. Widget/router tests do not certify runtime E2E delivery.
