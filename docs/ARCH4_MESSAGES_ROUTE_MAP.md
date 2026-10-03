# ARCH-4 Messages Route Map

| Current route | Screen | Shell domain | Entry / state | Permission | ARCH-4 behavior |
|---|---|---|---|---|---|
| `/conversations` | MESS-031 `ConversationListScreen` | Messages | Shell/root entry; no payload | `forums.access` | Path retained; refresh and bounded paging stay in the current list. |
| `/conversations/:conversationId` | MESS-032 `ConversationThreadScreen` | Messages | Path ID; list row is producer; screen fetches record by ID | `forums.access` plus backend membership RLS | Path retained; direct route loads under shell and keeps Messages selected. Missing/non-member record resolves to the localized unavailable state when RLS returns no row. |
| `/professor-chat` | ACAD-010 `ProfessorChatScreen` | Messages | Existing `ProfessorProfile` required in `state.extra`, produced by professor dashboard action | `forums.access` plus backend membership RLS | Legacy path and payload preserved. Adapter resolves existing matching TA group and renders shared thread. Missing payload still uses existing route recovery. |
| `/forums` | SHAR-048 `ForumsScreen` | Messages | Route has no payload; dashboard entry; reads active forum directory | `forums.access` plus backend forum read policy | Path retained as read-only compatibility listing; row detail remains deferred until forum semantics and route exist. |

ARCH-1's centralized route-to-domain mapping already covers these paths, including `/conversations/<id>`. No route declaration, guard, or shell branch needed changing in ARCH-4. Router tests cover the path-domain decision; `test/core/router/route_arguments_test.dart` covers Professor Chat's missing-extra recovery.
