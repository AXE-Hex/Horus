# ARCH-3 Feed Domain Implementation

## Scope and outcome

ARCH-3 migrated the two UI-A1 Feed destinations: `FeedScreen` (`/feed`, FEED-028) and `CreatePostScreen` (`/create-post`, FEED-027). Both remain under the ARCH-1 five-domain shell, with Feed selected for Feed routes and Feed retained as the signed-in default. Existing paths, route permissions, Supabase tables, RPC/storage contracts, and authorization semantics are preserved. No database, production, or S2/S3 work was performed.

The Feed remains a social content stream. Course posts and course announcements remain owned by Course Workspace; this migration does not introduce a duplicate storage model.

## Feed root

- Keeps the existing Riverpod `feedProvider` and `PostRepository` boundary. The initial query is bounded to 20 posts. Scrolling near the end requests another 20 using the existing ordered offset query. Repeated in-flight requests are suppressed and overlapping post IDs are deduplicated. When the composer prepends a newly created post, the next offset advances so paging accounts for the newly inserted row.
- Refresh reloads offset zero, resets pagination, and recalculates the end state. A failed incremental request preserves existing posts and exposes a retry control. Initial errors use the shared retry state; empty content uses the shared empty state.
- Uses lazy slivers and a 760 px reading width for posts, composer entry, skeletons, and pagination. Repeated post entrance animation and per-post blur were removed to avoid scroll-time cost.
- Existing optimistic likes retain rollback behavior. Post author edit/delete remain author-only flows with existing backend authorization.
- Search, filter, non-author options, and share are intentionally disabled and localized because UI-A1 marks those actions `IMPLEMENT_LATER`; they are recorded as existing debt, not functional parity.

## Composer, comments, and media

The existing composer still creates text/link/media/announcement posts through `PostRepository`; media continues to upload to the existing `post_media` bucket before the `posts` insert. Existing announcement permission gating and college/department scope selection remain. Composer error text is localized and generic where backend errors are caught. No new audience contract was added.

Comments keep the existing `post_comments` repository flow and comment sheet. Submission errors show a generic localized message; retry is available for loading failures. Media preserves existing storage paths and gallery interaction. Feed thumbnails now request bounded memory decode dimensions where supported; media remains untinted and is not autoplayed in the feed.

## States, localization, accessibility

Feed and comment loading/empty/error states use shared Horus components. Search/filter/share/non-author menu controls have disabled semantics/tooltips, while available actions expose semantic labels and minimum 44 px targets. The composer, action labels, fallback text, and unavailable states use generated localization resources for Arabic, English, German, and Chinese. Direction-aware layout remains inherited from Flutter/DS2; an Arabic desktop-width test exposed and fixed the Feed title overflow with flexible ellipsis.

## Data and authorization

Existing `posts`, `post_likes`, `post_comments`, profile/college/department joins, and `post_media` storage operations remain behind the current repositories. No feature-data Realtime subscription was found or introduced. Global auth refresh is not counted as Feed content Realtime. Backend scope remains authoritative; UI gating does not replace RLS.

## Debt and limitations

Four UI-A1 `IMPLEMENT_LATER` controls remain disabled: FEED-028-A001 search, A002 filter, A011 non-author post options, and A015 share. No-op callbacks were removed from those controls. No post deletion failure message was added because the existing notifier contract does not expose a typed UI error; optimistic state rollback is preserved. Device runtime was blocked because the sandbox could not start ADB. See the focused test and build reports.
