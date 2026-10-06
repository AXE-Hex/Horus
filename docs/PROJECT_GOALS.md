# Horus Project Goals — Canonical Reference

This file is the source of truth for product goals agreed during the implementation audit.
It should be updated after each screen/module review.

## Status legend
- ✅ Achieved
- 🟡 Partially achieved / needs improvement
- 🔴 Not achieved yet

---

## 1. Home + Social Feed

### Product goal
Make the Home experience the university social hub, with a Facebook-like feed adapted to Horus University.

### Agreed capabilities
- Display a live university feed on Home.
- Create posts.
- Support text and media posts.
- Show author identity and role.
- Comments.
- Replies to comments.
- Likes.
- Multiple reactions such as heart/other reactions.
- Share/repost.
- Edit and delete own posts.
- Feed scoped by appropriate university/college/department visibility where applicable.
- Notifications entry point.
- Profile entry point.
- Quick access from Home to important academic services based on permissions.
- Responsive experience across mobile, tablet, and desktop.

### Current implementation observed
- `HomeScreen` currently renders `FeedScreen`.
- Feed loading, refresh, empty state, error state, and skeleton loading are implemented.
- Posts are loaded through `feedProvider` -> `PostRepository`.
- Quick post entry exists for users with post permission.
- Create post flow exists.
- Text/media/link presentation exists in the feed code.
- Likes are implemented with optimistic UI update and rollback on failure.
- Comments are implemented.
- Comment submission refreshes comments and feed state.
- Edit post is implemented.
- Delete post is implemented.
- Author role presentation exists.
- Responsive right-side context panel exists on wider screens.
- Permission-aware shortcuts exist for schedule, grades, registration, notifications, profile, settings, attendance, exams, support, forums, dashboards, and other routes.

### Still missing / incomplete
- Multiple reactions beyond Like are not part of the current implemented interaction flow.
- Share/repost is not implemented as a complete feature.
- Realtime feed updates are not yet confirmed as part of the client flow.
- Comment/reply depth and interaction workflow still need full verification.
- Search/filter/sort/discovery behavior for the feed still needs review.
- Official/verified post identity must be backed by a trusted data contract; it should not be invented in UI.
- Final responsive and screenshot QA is still pending.

### Current status
🟡 Partially achieved / needs improvement

---

## Audit rule

For every remaining screen/module, record:
1. Product goal.
2. Expected user workflow.
3. Existing UI.
4. Existing functions/actions.
5. Backend/data source.
6. Security/permissions.
7. What is fully working.
8. What is partial.
9. What is missing.
10. Improvement items.
11. Final status.
