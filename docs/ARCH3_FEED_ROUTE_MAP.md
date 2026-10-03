# ARCH-3 Feed Route Map

| Route | Screen ID / class | Primary shell domain | Entry and behavior | Permission | Migration status |
|---|---|---|---|---|---|
| `/feed` | FEED-028 / `FeedScreen` | Feed | Primary shell route and current Feed root; existing path retained; no payload required | `profiles.read`, `forums.access` | MIGRATED |
| `/create-post` | FEED-027 / `CreatePostScreen` | Feed | Feed composer entry and compatibility route; optional `state.extra` post type still has builder fallback | `posts.create` | MIGRATED |

Feed detail/media/comment workflows remain current nested widget/sheet flows as UI-A1 mapped them; ARCH-3 does not invent additional detail paths. Both routes remain permission guarded by the existing router. Deep-link host/runtime certification was not performed in this phase.
