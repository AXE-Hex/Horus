# UI-A1 Design System Requirements Input

This is an architecture-derived requirements brief for future DS1, not a design system. It defines component/layout capabilities and states only; no colors, type scale, spacing tokens, or visual style are selected here.

## Application shell and navigation

- Five-domain shell: Feed, Messages, Courses, University, Profile / More.
- Phone bottom navigation (maximum five items), adaptive tablet Navigation Rail, desktop persistent sidebar.
- Branch navigation stacks, selected destination state restoration, app back behavior, deep-link parent resolution.
- Master/detail pattern for conversations, course lists/workspaces and institutional directory where viewport permits.

## Shared foundations

- App bar variants with back, title, contextual actions and RTL-correct directional affordances.
- Identity/avatar/profile summary; stable role-aware identity presentation without role-specific shell.
- Permission-aware action visibility/disabled explanation while retaining backend-authoritative security.
- Search/filter controls, notification/unread indicators, files/media picker and upload/download progress.
- Loading, empty, error, offline, unauthorized, locked, pending, completed and retry patterns.
- Accessible form fields, validation/error summary, confirmation dialogs and destructive-action confirmation.
- Arabic/English localization, direction-aware layout, mixed-script identifiers, dynamic text scaling, keyboard/focus order and semantic labels.
- Light/dark themes and logo variant handling to be resolved under DS1 after conflict resolution.

## Domain components

- **Feed:** feed item/post, announcement marker, author/audience, media/link preview, reaction/comment/action row, post composer, comments/replies.
- **Messages:** conversation list row, unread indicator, thread header, message bubble, attachment/media card, composer, send state and pagination.
- **Courses:** course summary/list item, workspace tab bar, course people/roster, section/group selector, attendance record/session, grade component, material/file item, course post.
- **University:** service group/entry, academic record/semester item, registration course/section choice, schedule/timetable grid, exam slot, invoice/status and scoped operations queue.
- **Profile / More:** identity field/avatar, Digital ID information, settings section, security/session row and support/help entry.

## Responsive layouts

- Shared breakpoints and shell constraints; responsive list/grid density; no fixed-width assumptions for phone.
- Optional secondary/detail pane only at sufficient width; preserve a navigable single-column fallback.
- Course timetable and registration preview need compact and expanded representations.
- RTL-aware navigation rail/sidebar, back/forward behavior, horizontal workspace tabs and mixed English course codes.

## DS1 validation inputs

Use A0C design-system conflict and duplication report, responsive source evidence, localization audit and runtime limitation. Verify with actual device/desktop captures in the later runtime phase. This brief does not assert current compliance or runtime correctness.
