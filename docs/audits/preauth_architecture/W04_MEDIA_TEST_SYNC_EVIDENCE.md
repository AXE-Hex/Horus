# W04 native image-edit regression synchronization — 2026-11-04

The full suite passed 989 tests and failed one desktop image-editor regression at its post-mirror `pumpAndSettle`. The harness allowed a fixed 300 ms real-time window for native codec work, then settled only fake time while the operation could still own a loading indicator. This is not evidence of broken deployed playback or a production backend failure.

The test now yields the real event loop and pumps bounded frames until the actual Undo action becomes enabled, with a ten-second real-time deadline. It explicitly requires an undoable edit and no progress indicator before retaining the original canvas, edited-file, upload, cleanup, RTL/responsive and security assertions. No timeout budget or existing acceptance assertion was relaxed. No application source changed.

`flutter test --no-pub --reporter expanded test/features/messaging/chat_media_preview_reference_test.dart`: **4 passed**, exit 0; `/tmp/horus-v4-w04-media-preview-sync.log`. Full-suite clean rerun remains required; a focused success is not promoted to full verification. Original file retained in private `v4-staged/media-preview-sync-before-2026-11-04.tar.gz`.

Diagnosing-bugs informed the captured red failure and fake/real event-loop distinction; test-guard informed observable completion rather than an internal callback mock, and retention of all original assertions. No dependency, hosted change, commit or deployment.

Fingerprint:

- `test/features/messaging/chat_media_preview_reference_test.dart`: `ff7a595d7a67f754e0c3d7ef189ca3285f197c86cb6306ffeda76f207d84ba78`
