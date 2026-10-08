# ARCH-3 Feed Functional Parity

UI-A1 Feed scope is 2 screens and 34 meaningful action records. Existing working paths are migrated without changing their backend contracts.

| Screen | Actions | Status | Notes |
|---|---:|---|---|
| FEED-027 CreatePostScreen | 14 | MIGRATED | Draft, URL detection, media picking, audience/announcement gating, upload/create, progress/error, and back behavior retained. Existing route and optional payload fallback retained. |
| FEED-028 FeedScreen | 20 | MIGRATED_WITH_DOCUMENTED_DEBT | Feed list, refresh, author actions, likes, comments, media and pagination retained or completed on current repository query. Four unsupported controls are intentionally disabled. |

## Unsupported actions kept visible as unavailable

| Action | Decision | Current UI |
|---|---|---|
| FEED-028-A001 Search posts | `IMPLEMENT_LATER` | Disabled with localized unavailable tooltip. |
| FEED-028-A002 Filter posts | `IMPLEMENT_LATER` | Disabled with localized unavailable tooltip. |
| FEED-028-A011 Non-author options | `IMPLEMENT_LATER` | Disabled for non-author posts; author edit/delete remains separately available. |
| FEED-028-A015 Share post | `IMPLEMENT_LATER` | Disabled with localized unavailable tooltip. |

The other 30 action records remain migrated. The action catalog includes callback forwarding/local UI entries as separate source records; this status does not claim that each has a separate server operation. No runtime end-to-end claim is made. Machine-readable action evidence is in `docs/evidence/arch3/feed_migration.json`.
