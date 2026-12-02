# HORUS authorization security model

The database derives identity from the authenticated session. Email, username, profile metadata, and legacy role labels cannot provision platform ownership. An operator may initialize the singleton designation against an approved subject identifier and an auditable approval reference. None is seeded by the migration. No client or Data API service role can invoke this function.

Only the owning live subject can inspect their designation. A privilege check that produces an allow decision cannot substitute for authorization within a write. Role creation locks the current ownership row and the affected policy and role sets, rechecks the account and MFA factor, then writes the inactive role and its audit record in one transaction. A duplicate request returns the existing definition without duplicating its audit event.

The current `profile_directory` view remains a legacy projection with `security_invoker=false` and its own `profiles.read` guard. Hosted metadata showed an authenticated-only grant and no phone, email, or national ID in the projection or in ordinary direct column grants. Existing consumers include the institutional directory, attendance, teaching, and advising. Its full tenant-scope policy and per-consumer migration remain pending. Changing the view option alone would not establish the desired security policy.

Remaining security gates include ownership transfer and recovery, safe in-app MFA during account transitions, tenant and role inheritance validation, direct assignments, approval and delegation, Realtime invalidation, and per-operation RLS, Storage, and Edge Function enforcement.
