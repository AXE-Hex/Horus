# W04 widget state/lifecycle review — partial

This is evidence, not a second task register. Canonical statuses remain solely in the planning Markdown. W04-001 is IN_PROGRESS. `W04_WIDGET_ASYNC_INVENTORY.json` retains historical lexical candidates and their original hashes; its freshness record identifies changed paths. Current structural snapshots are the separate AST/resolved inventories, including library parts omitted by a StatefulWidget-only search. Lexical scans are not whole-file semantic reviews.

| Inspected source area | Observation | Current evidence / remaining scope |
|---|---|---|
| Registration screen | Same-user college change retained old data; late reads continued in old context | Repaired and verified in W04_REGISTRATION_SCOPE_EVIDENCE.md. Same-scope selection-preview ordering and widget-owned server fields still require work. |
| Grade screen | Delayed save could submit its old context after college change | Repaired in W04_GRADE_SCOPE_EVIDENCE.md; controller cleanup early-exit repair in W04_GRADE_EDITOR_DISPOSAL_EVIDENCE.md. Three grade dialogs are scoped in W04_GRADE_MODAL_SCOPE_EVIDENCE.md; broader mutation orchestration remains open. |
| Composer screen | Widget-owned department responses could overwrite newer selection | Catalog ownership moved to Riverpod families; actual dropdown success/error variants verified. Existing submission/upload/discard code byte-preserved. |
| Core UI-scope provider | Multiple consumers share one canonical cache identity owner | Existing manual Riverpod owner; same-context refresh preserves draft, changed context/round trip increments revision. Not a backend grant source. |
| Core error mapper | Existing HTTP transport exception misclassified as unknown | Existing localized network category reused; diagnostic cause retained and private URL redacted. |
| Schedule Builder | Private editor keyed to identity; server fields still widget-owned | Earlier identity repair preserved. Course/group selection race and Riverpod ownership remain scheduled; no repeat implementation. |
| Course upload dialog/API | Private draft, duplicate taps, stale API continuations and unsafe ambiguous-error compensation reproduced and repaired | See W04_COURSE_UPLOAD_DRAFT_EVIDENCE.md, W04_UPLOAD_API_CONTINUATION_EVIDENCE.md and W04_UPLOAD_COMPENSATION_EVIDENCE.md. Broader mutation-state separation, native chooser/runtime and server cleanup remain open. |
| Staff attendance | Completion and open-selector scope defects repaired | See W04_ATTENDANCE_COMPLETION_EVIDENCE.md and W04_ATTENDANCE_SELECTOR_EVIDENCE.md. Existing assignment checks unchanged; broader mutation ownership remains open. |
| Course file actions | Captured canonical revision protects signed-URL launch | W04_COURSE_FILE_SCOPE_EVIDENCE.md covers scope changes/round trips; deployed signing/RLS is not certified. |
| Exam schedule / workspace today | Timer cleanup returned/cancelled; server records provider-owned | No repair established in inspected lifecycle sections. Whole-file accessibility/architecture review remains pending. |
| Chat report form | Auth-object identity broke drafts, refresh and valid completion; dropdown overflow corrected | W04_CHAT_REPORT_SCOPE_EVIDENCE.md verifies semantic scope, retry UUID and compact Arabic/dark/200% form. Delayed completion route ownership is separately under verification; backend/moderation unchanged. |
| College people picker / direct-message button | Immediate repeated activation issued two RPCs at each entry point | W04_DIRECT_MESSAGE_ACTIVATION_EVIDENCE.md verifies synchronous in-flight guards, current/denied/retried/account-switched paths and existing responsive/role UI. Real server idempotency not certified. |
| Chat search / forward picker / inbox pagination | Existing generation/identity checks protect late responses | Server-backed lists are still partly widget-owned and must be assessed at W06; no duplicate controller added. |
| Profile editing | Existing ownership checks before/after image and profile operations | Preserved; no new defect established in inspected sections. |
| Settings notification switch | Direct shared-preferences state; meaning and downstream use require confirmation | Do not invent per-account policy or implement unfinished notification features. |
| Legacy liquid-toast component | Delayed dismissal/animation lifecycle and incoming replacement need further investigation | No production change without confirmed defect and active usage. |

No entire file/module, technology group, architecture principle or SOLID child is certified by this review. Source queries are bounded inspection evidence; hosted state, device behavior and database authorization are outside these presentation corrections.

## Resolved analyzer pass

The installed analyzer 8.4.0 resolved all 357 non-generated library files with zero diagnostics on the last completed source snapshot. AST evidence includes 196 structure-bearing files and 25 widget/extension files containing 81 typed repository call sites. This corrects the narrower initial StatefulWidget-only scan: stateless/hook widgets and library parts are included. Top-level provider closures and non-repository external calls still require the complementary inventory and source review. A direct repository call is not automatically a violation; do not invent pass-through use-case layers for thin UI actions.

Reproducible temporary inspectors are preserved in the private v4-staged evidence directory. They use the existing package configuration, do not follow library symlinks, emit no literal/initializer values, and install nothing. Paths and source hashes are recorded per included file. Source-semantic and global compliance closure remain open.


## Further bounded call-site review

The media attachment export path reauthorizes download instead of trusting cached thumbnails, checks owner state before native export, and cancels on user change. Same-user grant/tenant changes during native persistence require policy/platform verification; no speculative retention rule was implemented. Search has generation/debounce guards; the forward picker clears/reloads on Auth-state changes. These bounded sections did not justify blanket identity refactoring or new layers. Broader server-state ownership remains scheduled. No whole-file signoff follows from these observations.
