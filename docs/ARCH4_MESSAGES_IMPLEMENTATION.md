# ARCH-4 Messages Domain Implementation

## Outcome

ARCH-4 migrates the shared conversation list and thread into the ARCH-1 Messages shell domain and routes the legacy Professor Chat surface through the same thread/composer implementation. The four UI-A1 surfaces considered are MESS-031, MESS-032, ACAD-010, and SHAR-048. The first three have working parity with documented unsupported features; Forums remains a real, read-only directory because its product meaning is unresolved. No messaging schema, route declaration, route permission, RLS rule, or production data was changed.

## Unified conversation flow

- `/conversations` remains the conversation-list root. Refresh invalidates its FutureProvider; load-more requests another bounded page from `ConversationRepository.getConversations` and deduplicates overlapping IDs.
- `/conversations/:conversationId` remains the detail route. It fetches the conversation by path ID, then loads 50 messages ordered newest-first (the reverse list presents the latest at the bottom). Older pages use the oldest loaded timestamp as a cursor.
- At compact width, a conversation is a full-screen route. At medium/expanded width, the route shows a conversation master list and selected detail. Both surfaces remain in the ARCH-1 shell; the route-domain map already selects Messages for all four relevant routes.
- Conversation list and thread use shared Horus loading, error, and empty states. Message bubbles distinguish sender by name and directional placement; color is not the only sender cue. Composer blocks empty/duplicate sends, preserves its draft on a failed insert, and displays a localized generic failure.
- Opening a thread attempts to update only the current member row's `last_read_at`. The list shows a boolean unread dot when `last_message_at` is later than that member timestamp; no numeric count is available or shown.

## Professor Chat compatibility

`/professor-chat` still accepts its existing `ProfessorProfile` `state.extra`. Its compatibility adapter asks the existing conversation repository for the signed-in user's first group containing that profile ID and renders `ConversationThreadScreen` with that existing record. The lookup uses the existing default first page of 30 conversations, so a matching older group may not be found; this limitation is preserved rather than introducing an unbounded scan. The shared thread header retains the legacy “TA Team Chat” title and actual member count from the conversation member records. The message list, bubble, composer, send method, and backend path are shared. If the extra is absent, the existing route argument recovery screen remains in effect. The legacy info control remains disabled and localized; no participant-details backend contract was invented.

## Forums boundary

`/forums` stays in the Messages domain for route compatibility and continues to list active `forums` records. The former hardcoded member/thread dashes were removed because no counts are sourced by the screen. The row's former no-op tap is no longer advertised as an action. UI-A1 leaves the choice between asynchronous forum threads and conversations unresolved, so the list remains read-only and its row-open capability remains documented debt; no forum is converted to a chat.

## Supported and unsupported capabilities

Existing direct and group records are listed and opened. Current UI does not create direct or group conversations, edit/delete messages, reply, attach/upload/open chat media, search, manage participants, show presence/typing, or render delivery/read receipts. `messages.media_url` and the `chat_media` storage policies exist in the repository/database history, but there is no corresponding Messages presentation upload/open flow. These remain unsupported, not newly implemented. The conversation schema/projection has no course association field and ARCH-4 adds no Course Workspace entry point; the existing path-ID thread can host a future context link, but course-linked conversations are only structurally compatible, not data-modeled or entry-point-ready.

Message bubbles show localized `DateFormat.Hm` time per message. There is no date-separator grouping, delivery indicator, retry row, or offline-specific state; send failures retain the draft and use a generic snackbar.

## Authorization and data paths

- Route admission continues to require `forums.access` for list, thread, professor-chat, and forum routes. UI visibility does not grant data access.
- Read paths remain `ConversationListScreen` / `professorTeamConversationProvider` → `ConversationRepository.getConversations` → SELECT `conversations` joined to `conversation_members` and `profiles`; thread route → `getConversation` → SELECT `conversations`; thread provider → `getMessages` → SELECT non-deleted `messages` joined to sender profiles.
- Send path remains `ConversationThreadView._send` → `ConversationRepository.sendMessage` → INSERT `messages` with current auth UID, conversation ID, trimmed content, then invalidate message/list providers.
- Read acknowledgement remains `_markRead` → `markConversationRead` → UPDATE `conversation_members.last_read_at` filtered by current auth UID and conversation ID.
- Forums path remains `forumsProvider` → `SharedRepository.getForums` → SELECT active rows from `forums`.
- Database evidence inspected: `supabase/migrations/20260928170000_rls_database_authorization.sql` defines member-scoped message read/insert and own-membership update policies; `supabase/migrations/20260929205234_complete_database_hardening.sql` replaces conversation/member read policies with authenticated active-member helpers and constrains creator-managed member insertion. `is_conversation_member` and `is_conversation_creator` are `SECURITY DEFINER`, caller-bound through `auth.uid()`, with execution restricted to authenticated users. The same RLS migration defines forum SELECT as authenticated, active rows plus `has_permission('forums.access')`. The client route guard is not treated as backend authorization.

## Preserved non-working actions

- ACAD-010-A002: disabled information affordance; participant detail is not implemented. Retained as `IMPLEMENT_LATER` debt.
- SHAR-048-A002: forum row detail has no route/action implementation. Row is read-only pending product semantics; retained as `IMPLEMENT_LATER` debt.

No empty callback remains in the migrated Professor Chat and Forums controls. The two capabilities have not been marked as working.

## Verification boundary

Widget tests verify responsive rendering, sender identification, prevention of empty sends, draft retention on failure, generic failure display, and trimmed send behavior. They do not certify live Supabase behavior or runtime end-to-end delivery. See the focused route, Realtime, performance, style-debt, and test reports.
