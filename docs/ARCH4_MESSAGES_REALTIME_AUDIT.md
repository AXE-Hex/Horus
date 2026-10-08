# ARCH-4 Messages Realtime Audit

## Finding

**Feature-data Realtime: NOT_PRESENT in the Messages client.** Conversation list, professor compatibility lookup, and message history use bounded FutureProvider/Repository SELECT calls. Sending invalidates the current message and conversation-list providers after a successful INSERT. Opening a thread updates the current member's `last_read_at`. There is no messaging `.channel()`, `.stream()`, `postgres_changes`, broadcast, or presence subscription in the feature providers, repositories, or screens.

**Global authorization Realtime: separate infrastructure.** `AuthController._subscribeToAuthorizationChanges(userId)` owns channel `authorization_changes_$userId`. It subscribes to all Postgres changes on `public.profiles` filtered by `id = userId`, `public.user_roles` filtered by `user_id = userId`, and all changes on `public.role_permissions` and `public.role_definitions` without row filters. Every callback invokes `_refreshAuthorization()` → `_loadProfile(user, force: true)`. `_unsubscribeFromProfile()` removes the channel when replaced/disposed. This is not a message/conversation stream and does not make Messages feature-Realtime-enabled.

Database migrations include messaging tables in the Realtime publication, but a publication entry is not a client subscription. ARCH-4 therefore does not claim live incoming-message or live unread updates and adds no subscription. The current fallback is manual list/thread refresh or provider invalidation after the local successful send; no polling/reconnect mechanism exists.

No duplicate feature subscriptions or new lifecycle obligations were introduced.
