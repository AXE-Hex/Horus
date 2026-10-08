# UI-A1 Messages Architecture

Messages is the one Horus communication product. Conversation list and thread remain its primary surfaces; course, professor, TA, and group contexts are entry points or conversation metadata, not separate chat products.

```text
Messages
├── Conversation list
│   ├── Direct conversations
│   ├── Groups
│   ├── Course/class conversations
│   ├── Search and unread state
│   └── Load/refresh states
└── Conversation detail
    ├── Message history and pagination
    ├── Composer / send
    ├── Attachments and media
    ├── Message actions and contextual information
    └── Participant/conversation details
```

- MESS-031 is the conversation list; MESS-032 is the thread/detail.
- ACAD-010 ProfessorChat merges into Messages shared infrastructure. If the current TA team conversation belongs to a course/team, it is opened from Course Workspace > People/Teaching team but uses the same conversation ID and thread implementation.
- Dashboard “Messages” is a direct entry to Messages. Course workspaces may show conversation links, not embedded duplicate thread implementations.
- SHAR-048 Forums is not automatically a chat. Its member/thread summary and no-op row are preserved pending product semantics: if forum discussions are threaded asynchronous community posts, place them in University community or course Posts; if they are conversations, link to Messages. Do not create two overlapping communication products.
- Realtime is feature-data only when a message stream/channel updates the thread/list. Authorization refresh Realtime is global auth infrastructure and does not make every screen a live messaging screen.
- Future conversation routes use stable `conversationId`; course context is a query/provider filter or metadata and never the source of access authority.
