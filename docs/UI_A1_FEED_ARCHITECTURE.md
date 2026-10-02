# UI-A1 Feed Architecture

Feed is the university social layer, not an academic dashboard.

```text
Feed
├── Global university feed
│   ├── University/college/professor/student posts according to audience policy
│   ├── Announcements and events
│   ├── Text, link and media content
│   └── Post actions: reactions, comments, sharing/linking, contextual menu
├── Post detail / comments
└── Create post (shared composer)
    ├── Text body
    ├── Optional link and media
    ├── Audience/college scope
    └── Announcement controls when authorized
```

- FEED-028 is global feed; FEED-027 is the composer. Feed search/filter controls currently classified NO_OP remain in functional debt and must not be portrayed as implemented.
- **GLOBAL_UNIVERSITY_FEED** owns university-wide social distribution. College/professor/student posting eligibility and audience are permission/data-scope rules.
- **COURSE_POSTS** live in Course Workspace > Posts/Announcements. They may also appear in the global feed only as a linked/surfaced view when intended audience permits. The record, comments, moderation and original workflow must not be duplicated.
- Course announcements remain discoverable inside their course even if surfaced into Feed. Feed ranking/filtering must never replace academic notices users need to find.
- Existing post reactions/comments/media and action paths are retained according to A0C source classification; no new moderation or sharing behavior is assumed.
- HOME-030 create-post shortcuts and professor dashboard announcement affordances move to the shared composer/owning course. Broken/no-op affordances remain explicit implementation debt.
