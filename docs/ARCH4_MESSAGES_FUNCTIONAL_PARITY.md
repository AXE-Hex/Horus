# ARCH-4 Messages Functional Parity

| UI-A1 screen | Existing capability | ARCH-4 outcome | Parity |
|---|---|---|---|
| MESS-031 | List signed-in user's direct/group conversations; preview latest text/time; boolean unread dot; refresh; load more; open a thread | Retained on `/conversations`; duplicate pages are filtered by conversation ID; shell selection stays Messages | MIGRATED |
| MESS-032 | Open member-authorized conversation; load latest messages; load older page; refresh/retry; send by keyboard/button; mark current membership read | Shared responsive thread and composer; bounded history, blank-send prevention, generic error with draft retained | MIGRATED |
| ACAD-010 | Open professor TA-team group, view/send shared conversation messages, show its member count, back, haptic, unavailable info affordance | Legacy route adapts its `ProfessorProfile` to the current user's matching group and displays the same thread implementation. Title and actual member count, back/send/haptic are preserved; info remains unavailable/disabled | MIGRATED_WITH_DOCUMENTED_DEBT |
| SHAR-048 | Read active forum names/descriptions; back; former row-open no-op; former fake count labels | Active forum list retained; fake count labels removed; no-op row is read-only. Forum thread ownership is unresolved | MIGRATED_WITH_DOCUMENTED_DEBT |

## Action reconciliation

All 19 existing UI-A1 action IDs are represented in `docs/evidence/arch4/messages_migration.json` and the updated UI-A1 action/parity evidence. The current source classifications reconcile to 6 backend paths, 6 local actions, 5 navigation actions, and 2 documented no-ops. This is source-path coverage; widget tests are not end-to-end delivery evidence.

## Capability boundaries

Current conversations can be direct or group records. The current conversation schema and UI projection have no course association; the path-ID route can host a future entry, but course-linked conversations are only structurally compatible and lack current data/entry-point support. Conversation creation, attachment UI, media rendering, participant management, presence, typing, reactions, reply, and receipt display remain unsupported by current presentation/repository call paths. The existing `chat_media` bucket policy does not by itself establish an implemented attachment flow. Forums remain a distinct read-only directory until a product decision maps them to threaded community content or to conversation links.
