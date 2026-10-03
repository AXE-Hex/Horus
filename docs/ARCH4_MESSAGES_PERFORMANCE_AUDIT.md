# ARCH-4 Messages Performance Audit

- Conversation reads use a 30-row page and message reads use a 50-row page, preserving repository order and cursor constraints.
- Conversation list and message history use lazy `ListView.builder`; incremental message rows are ID-deduplicated against the first page.
- Responsive list/detail is constrained by the current width; message bubbles cap at 560 px. There is no per-message glass blur or decorative entrance animation.
- Composer state is local to the detail widget. Its send button uses a `ValueListenableBuilder`, and submitting disables duplicate sends/read-only edits for the request duration; list/message data refreshes through providers after success.
- Feature Realtime is absent, so a message event cannot rebuild all rows. The client does not currently show `media_url`; no message image decode cost was introduced.
- Current limitation: conversation list's load-more control is explicit rather than auto-loading; messages expose an explicit older-page control after a full 50-message initial result. ARCH-4 preserves these contracts rather than introducing a new paging interaction.
- Widget tests cover compact (390 px), medium (768 px), and expanded (1440 px) layouts without framework exceptions. Performance timings and device scroll behavior were not runtime-certified.
