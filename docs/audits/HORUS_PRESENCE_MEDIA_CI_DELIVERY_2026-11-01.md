# HORUS presence, private media and CI delivery

## Status and scope

Local core presence/media implementation is verified; operational configuration and delivery are in progress on `feat/messaging-presence-media-ci`. No hosted Supabase changes or production deployment have been performed. The branch is pushed and [draft PR #25](https://github.com/AXE-Hex/Horus/pull/25) is open; remote verification is being corrected and observed. The canonical tracker remains `planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md`.

The original dirty checkout was preserved before implementation using a private tracked patch and source hashes. Delivery is being verified independently from a staged-source export so unrelated academic work does not become an implicit compilation dependency. Existing messaging/navigation work required by this feature is included as a dependency; unrelated catalog, timetable and task-package changes remain outside the delivery candidate. Previously unchanged Dart files received formatter-only corrections required by the CI formatting gate.

## Implemented contracts

### Presence and privacy

- Private database leases bind a connection to its real Auth session and profile. Multiple devices are aggregated server-side; leases expire after 75 seconds without a heartbeat. Foreground clients heartbeat every 20 seconds, become Away after five minutes without interaction, retry with bounded backoff, and release their connection on backgrounding. Session deletion cascades its leases.
- Online, Away, Offline and DND are server-filtered display states. Invisible is a private preference that masks availability and last-seen values. Preferences persist independently of devices, including online/last-seen visibility and optional timed or daily, timezone-aware DND.
- Presence uses protected, bounded polling of server aggregates rather than client-controlled raw Realtime Presence payloads. Raw preferences, leases and hidden activity tables have no client table grants and are absent from Realtime publications.
- Only current authorized conversation peers may discover another user's filtered availability. Nonmembers, external roles without an approved relationship, revoked sessions and spoofed actors remain denied.
- Invisible read/delivery acknowledgements are stored privately. Public receipt timestamps, member cutoffs and sender receipt signals do not expose that activity. Owner-only cutoffs maintain the new client's unread tracking. Explicitly sending a message or reaction still reveals that intentional action; Invisible is not anonymous messaging.
- DND remains distinct from Offline. It does not remove messages, mark them read or erase unread counts. The server provides a protected interruption decision and marks chat notifications silent without deleting notification rows. No operational chat push provider or background delivery worker is configured; push suppression and terminated-device delivery are not claimed as verified.

Sources: `lib/features/messaging/presentation/providers/chat_presence_provider.dart`, `chat_private_read_provider.dart`, the presence repository/models/widgets, and the versioned `messaging_private_presence`, `messaging_invisible_activity_boundary` and `messaging_invisible_read_cutoff_rpc` migrations.

### Private multimedia and outbox

- Authorized image, video, audio, voice and document selection, explicit preview/send, image gallery, playback controls, protected download and platform-aware export are implemented. Recorded voice supports permission handling, pause/resume, stop, preview and discard. Selected audio/video previews keep only one active selection buffer/player.
- Images selected through ImagePicker request bounded dimensions/quality. The server validates media containers and byte counts rather than trusting extensions. PNG CRC/chunk structure, JPEG frame dimensions and bounded container checks improve rejection of corrupt inputs. This is **not malware scanning**; document UI states that limitation.
- Private upload-only quarantine and verified buckets have scoped reservation paths. Authenticated TUS upload checkpoints are persisted before transfer continues. The actual 7 MiB test loses a real 6 MiB acknowledgement, recreates the client and resumes at the server offset before sending exactly once.
- Limits are 10 files per message, 25 MiB per file, 100 reservations and 250 MiB reserved per account per rolling day. Upload completion, verification and committed message delivery remain separate states. Stop-upload preserves reviewable intent; explicit removal clears the local intent. Server orphans are subject to cleanup/retention, not immediate arbitrary client deletion.
- Media sends reuse the existing operation ledger and server locks. Concurrent sends and lost acknowledgements return the same message. Account switching aborts transfers and prevents another account from accessing its pending entries. Missing browser sources after restart require original-file reselection and digest verification.
- Native draft/outbox metadata uses the existing secure-storage namespace. Native playback/recording files are app-private temporary files, not separately encrypted media archives. Browser blobs are temporary and account-scoped. Downloaded/exported copies cannot be revoked after leaving HORUS; consent text explains this.
- Downloads are authenticated Edge reads with live-session and membership checks, no-store/nosniff responses and no permanent public URLs. A new request is denied after membership/session revocation; already retrieved bytes cannot be recalled.
- Android document export and FileProvider sharing are implemented. Web downloads and capability-checked Web Share are implemented. iOS export remains explicitly unavailable; it is not represented as working.
- Cleanup claims expire abandoned uploads before byte removal and preserve report evidence/legal holds, including the approved 180-day closed-report retention. The service-only cleanup endpoint is implemented; no hosted cleanup schedule is configured.
- Existing text forwarding remains supported. New private attachments are blocked from the legacy caption-only forwarding path. Secure attachment-copy forwarding is still pending; no cross-conversation storage URL is reused.

Sources: `chat_media_repository.dart`, `chat_outbox_provider.dart`, `chat_pending_message.dart`, the media widgets/services, `ChatMediaExportBridge.kt`, `supabase/functions/chat-media/`, and the versioned attachment/cleanup/batch/session/forward-boundary migrations.

### Roles

Actual local Auth/API testing covers all 21 canonical roles. The 18 existing internal roles retain scoped discovery, conversations, presence and private media; direct/team/project content remains subject to actual membership. Guest, parent and recruiter remain denied internal messaging where no institutional relationship contract exists. No new Dean, administrator or universal messaging privilege was assigned. The full per-role outcomes are recorded in private local `media-role-results.json` evidence.

### Verified per-role capabilities

All rows below were exercised with real local Auth/API accounts plus Flutter authorization/route assertions. Browser interaction was exercised for representative student/professor fixtures, not separately for every title. "Allowed" means within the existing college/membership boundary; it never means access to unrelated conversations.

| Canonical role | Messaging route / discovery / own history / Realtime | Presence and private media | Policy boundary |
|---|---|---|---|
| `rector` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `dean` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `department_head` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `assistant_hod` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `academic_coordinator` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `professor` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `lecturer` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `teaching_assistant` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `registrar_officer` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `academic_advisor` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `librarian` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `freshman` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `regular_student` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `student` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `class_representative` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `alumni` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `dorm_supervisor` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `security_officer` | Verified scoped allowed | Verified scoped allowed | Active profile, current role, college scope and conversation membership |
| `guest` | Verified denied | Verified denied | Institutional relationship contract missing; no internal grant |
| `parent` | Verified denied | Verified denied | Institutional relationship contract missing; no internal grant |
| `recruiter` | Verified denied | Verified denied | Institutional relationship contract missing; no internal grant |

No university-wide, multi-college or external relationship privilege is inferred from a title. Broader institutional delegation needs its own verified authorization contract.

## CI and controlled delivery

- Pinned Flutter 3.47.6, Supabase CLI 2.121.0, Deno 2.9.6, Node 24.22.2, Java 17 and Ubuntu 24.04; external actions are SHA-pinned.
- Separate repository validation, full Flutter coverage, isolated backend/API/browser, Android, Web and security jobs feed a mandatory final gate. No mandatory failure is masked with continue-on-error.
- Workflow validation uses checksum-pinned official actionlint. Architecture checks reject competing state-management imports and oversized new non-generated production modules. Formatting, analysis, custom lint, generation drift and central resource checks remain enforced.
- SQL runs after fresh migration replay, with error-gated schema lint. Fixture accounts are entirely fictional, local-only, email-confirmed without invitations and stored in private runner files. Shared-fixture API suites run serially; concurrency is tested explicitly inside the appropriate scenarios.
- Browser verification owns and cleans up its own loopback server, browser process/profile and synthetic conversation. It tests real Flutter/Auth/API flows at 390/768/1672 px, image selection and voice/video paths. A virtual microphone does not establish physical microphone compatibility.
- OSV checks resolved public Pub versions; Trivy scans vulnerabilities, secrets and misconfiguration. The raw Trivy report is not uploaded or printed. Enabled dependency review remains conditional on repository capability; Dart CodeQL coverage is not invented.
- PRs, main/release pushes and manual runs receive checks. Duplicate alpha/security execution was removed without dropping required stages. Release-tag pushes verify only; publishing additionally needs explicit manual approval, repository opt-in, an eligible main-branch stable tag and configured production reviewers. No production workflow was dispatched.

The workflow token defaults were verified as read-only with automatic PR-review approval disabled. Branch protection returns a GitHub plan-required HTTP 403 despite repository admin permission. No GitHub Environments are configured. These platform prerequisites cannot be represented as successfully enforced branch/environment protection.

Historical failed check annotations explicitly reported account billing/spending limits and no executed job steps. More recent separate-branch checks succeeded. Those historical failures are not attributed to application code, and current remote results must be checked after delivery.

## Verification evidence

Private local evidence root: `/home/axe/Documents/Codex/2026-10-24/home-axe-documents-app-horus-env/outputs/horus-presence-media-delivery-2026-11-01/`.

| Check | Observed result | Evidence / qualification |
|---|---|---|
| Complete working-tree Flutter suite | 854 passed | `current-full-tests2.log`; later focused media changes need their own checks |
| Independent staged-source suite | 798 passed | `staged-full-tests2.log`; unrelated uncommitted academic tests are outside that candidate |
| Affected messaging/layout suite | 159 passed | `final-focused-tests.log`; subsequent preview-init change is checked separately |
| Actual local Auth/API suites | 28 passed | `final-auth-api-serial.log`, all 21 roles included; concurrency remains tested inside scenarios |
| Fresh migration replay | 49 migrations replayed; 906 SQL assertions / 24 suites passed | `fresh-replay-reset2.log`, `fresh-replay-sql2.log`; subsequent guard migrations require final replay |
| Focused presence/media SQL | 74 passed before the additional metadata-session denial | `final-presence-media-pgtap.log`; final staged replay includes that denial |
| Exact staged database inventory | 49 migrations; 898 assertions / 23 suites passed | `delivery-replay-reset.log`, `delivery-replay-sql.log`, error-gated lint clean. The unrelated uncommitted staff-scheduling suite/migrations remain local. |
| Final change-specific UI/controller checks | 19 passed; analysis and custom lint clean | `final-delta-tests.log`, `final-analysis.log`, `custom-lint-final.log` |
| Edge checks | 5 content tests + 1 real Auth/Storage/handler integration passed | `media-edge-tests3.log`; actual runtime also exercised by TUS/browser tests |
| Browser workflows | Text/receipts, image, virtual voice and playable video passed; zero runtime exceptions | `media-browser6.log`; 390/768/1672 px captures, not physical devices |
| Responsive composer | 4 layouts passed, including Arabic/English, themes and 200% scaling | `media-responsive-tests2.log` |
| Native build | Android debug APK compiled | `android-current.log`; no physical-device run |
| Web build | Compiled with isolated public client configuration | `current-web-build4.log` |
| Python policy tools | 7 tests passed | `ci-python-tests2.log` |
| Pub vulnerability audit | 235 hosted packages; no known advisories returned | `pub-advisories.log`; does not rule out undisclosed vulnerabilities |
| Trivy | No secrets or critical/high findings in scanned staged export | `trivy-safe-results.log`; final candidate scan still required |
| Analysis/resources/workflows | Clean analysis, custom lint, formatting and locale/resource parity; actionlint passed | `final-analysis.log`, `custom-lint-final.log`, `final-format2.log`, `resources-final2.log`, `actionlint-final2.log` |

A concurrent multi-suite API run failed because the privacy suite temporarily changed shared fixture preferences while a receipt assertion ran. Serial execution passed without changing any assertion. Earlier invalid synthetic PNG data was replaced with a generated CRC-valid fixture; corrupt-container rejection remains tested. No failing test was weakened or bypassed. The generation gate identified a stale Auth provider hash; actual generator output corrected it without ignoring generated-code drift.

## Remaining delivery and operational requirements

1. Finish final staged-candidate replay/static/focused checks, review the complete staged diff, commit logically, push the branch, create the PR and inspect real Actions results. No successful push/PR is claimed here yet.
2. Obtain explicit approval for any hosted migration/function deployment, with a compatibility/backup/recovery review. Existing Supabase gateway configuration remains unchanged. Automatic approval review rejected persisting disabled gateway JWT verification; the narrower existing local test override remains local-only. A hosted gateway decision requires separate review/approval.
3. Configure an actually supported protected-branch/environment plan and required reviewers before enabling protected production publication. No force push or bypass is permitted.
4. Supply/configure approved push delivery and hosted cleanup scheduling before operational delivery/retention claims. OpenAI transcription and GIPHY still require the previously approved credentials/privacy/licensing prerequisites before live calls.
5. Finish secure media-copy forwarding and optional media-processing/thumbnail capabilities without reusing private source URLs or claiming malware scanning. Verify iOS/native export and actual Android/iOS background/microphone behavior on supported devices.

Recovery is forward-compatible: default presence settings leave Invisible off; legacy text operations remain available when new capabilities are absent. Do not drop privacy tables or reveal previously hidden acknowledgements as a rollback shortcut. Pause new media controls/processing while retaining private objects and ledger history if an operational incident requires containment. Production recovery must be approved and preserve existing conversations, report holds and user data.

References: [OSV batch API](https://google.github.io/osv.dev/post-v1-querybatch/), [OSV ecosystem schema](https://ossf.github.io/osv-schema/). Implementation and verification claims above are based on the checked-out source and recorded local results, not these documentation pages.


## GitHub delivery checkpoint

Implementation commits `cfaab57` and `f914181`, followed by CI/evidence commit `1384788`, are on the pushed feature branch. PR #25 is open and mergeable; it remains a draft during verification. Initial remote run 41344443023 passed Web/Security and the backend SQL/Edge/21-role scenarios, but failed formatting and two fixture-cleanup assertions. The committed schedule-builder version is now formatted independently of unrelated local changes, and cleanup selects an allowlisted test database through `HORUS_LOCAL_DATABASE_CONTAINER`. The two affected real integration tests pass locally with their original assertions. Current remote results are authoritative in the PR checks; no merge, hosted migration or production release is claimed.
