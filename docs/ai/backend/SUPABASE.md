# HORUS — Supabase Integration and Trusted Contracts

## Scope and authority

Supabase is the current backend foundation: **Supabase Auth, PostgreSQL, PostgREST/API, RPC/database functions, Storage and Realtime**. The Flutter client is untrusted. Database policies and trusted server routes enforce sensitive operations, not the visual UI.

## Typed access path

```text
Widget -> Riverpod feature controller/provider -> typed repository
       -> injected Supabase client / trusted service / RPC
       -> PostgreSQL transaction, grants and RLS
       -> typed response/error -> provider state -> widget
```

- Prefer the existing canonical injected Supabase client provider. Do not create parallel clients or direct SDK singletons throughout features.
- Check schema, migrations, RPC signatures, parameter types, row mappings and actual grants before changing callers.
- Keep domain-facing repository contracts stable; translate SDK DTOs and errors at boundaries.
- Never infer table/column names from screenshots or old schema snapshots.
- Use pagination, deterministic ordering, appropriate indexes and scoped selects instead of fetching entire tables.
- Avoid repeated network calls from widget rebuilds and unbounded Realtime subscriptions.

## Authentication and sessions

- Follow the existing Supabase Auth lifecycle and verified account activation/recovery contract.
- Use time-limited verified recovery; protect tokens and avoid logging reusable secrets.
- Do not store service-role credentials or private API keys in Flutter, build config, client logs or browser-visible code.
- Verify session refresh, logout, account switch, re-authentication and privilege revocation across scoped providers.
- Do not claim OS-hardware-backed credential storage or offline encryption without inspection of the actual platform implementation.

## RPC and service-layer safety

- Prefer scoped operation-specific RPCs for atomic changes and other multi-table invariants.
- Avoid insecure `SECURITY DEFINER` functions: evaluate execution privileges, search path, caller identity, ownership checks and edge cases.
- Validate required claims and row scope **server-side** before any privileged action.
- Use transactions and idempotency for retry-sensitive operations; client confirmation is not authoritative proof of success.
- Use edge functions only when a verified business requirement demands a trusted third-party integration or orchestration; do not introduce new backend services by default.

## Errors and offline states

- Distinguish invalid input, authentication expiry, authorization denial, conflict, rate limit, network error and server failure.
- Never present a successful mutation until it is confirmed; reconcile optimistic state and retries safely.
- For source-backed UI, distinguish no data from data not authorized or temporarily unavailable.

## Verification gate

Before completing Supabase changes, validate authorized and denied roles, tenant separation, account switching, RLS grants, RPC behavior, upload/realtime behavior if affected, and local migrations where applicable. Remote hosted Supabase changes require task-specific approval; never execute them merely because this document is present.

See `AUTHORIZATION_RLS.md`, `DATABASE_MIGRATIONS.md`, `STORAGE_REALTIME.md` and `../quality/TESTING.md` as directly relevant.

## Trusted edge contract

Client-visible authorization, validation and optimistic state do not replace server authority. When a flow needs an atomic change across tables, use a verified trusted RPC/transaction with least-privilege execution. Identify deployed RPC signatures before changing code; never silently cast unknown JSON columns into domain truth.

## API errors, resilience and observability

- Treat the RPC/PostgREST response as a typed external contract: check pagination, ordering, nullability, error codes, rate limits and field-level authorization explicitly.
- Build client retry behavior around idempotent server outcomes and cancellation. Avoid retry storms, duplicate payment/enrollment writes and unbounded polling.
- Use structured, privacy-safe operational diagnostics at trusted boundaries while avoiding raw SQL parameter values, private records, tokens and signed links in logs.
- Never assume live schema and historical migration files match: confirm actual target deployment before a remote change, using read-only verification where possible.

## Typed API / RPC contracts

Every public repository-to-backend operation should define, as applicable:

| Contract facet | Required review |
|---|---|
| Authentication | Caller identity, token/session expiry and anonymous behavior |
| Authorization | Server-checked role, tenant, resource, action and assignment scope |
| Request | Typed arguments, validation, pagination/filtering, nullability, version expectations |
| Response | Typed DTO mapping, stable ordering, nullable/unknown field handling |
| Errors | Validation, forbidden, not found, conflict, rate-limit, unavailable and retryable categories |
| Consistency | Transaction/atomicity needs, idempotency and concurrency/version checks |
| Lifecycle | Timeouts, cancellation, retries and backoff without duplicate side effects |
| Security | Minimum returned columns, grants, definer hardening, privacy-safe diagnostics |

- Check PostgREST/table/select, views, RPC/Edge Functions and Storage each as **separate API surfaces**: RLS on a base table alone does not validate an exposed view, function or signed download.
- Differentiate `not found` from `not authorized` without leaking protected resource existence. Handle token refresh and server-side rate limiting explicitly.
- Never assume client-calculated grades, balances or ownership are trusted values. Confirm authoritative results from approved policies and the backend.
- Change both sides of a contract together only within approved scope, with backward compatibility or a verified migration; add actual contract tests at the boundary.

## Reliability and operational API conventions

- Set reasonable limits for page sizes, retry/backoff, idempotency-key retention and query scope based on observed requirements. Do not invent universal timeout constants.
- Use correlated request identifiers where the stack supports them, with redacted error metadata and no private payload/secret logging.
- Prefer event delivery with explicit deduplication, ordering and reconnect semantics; avoid exactly-once claims without verified server guarantees.

## Additional lifecycle, abuse and API compatibility contracts

For sensitive RPC/Edge changes apply `../security/SECURE_DEVELOPMENT.md` and `../operations/RELIABILITY_OBSERVABILITY_RECOVERY.md`: threat boundaries, least-privilege secrets, request-size/rate/abuse control and structured privacy-safe diagnostics. Test deployed-client and checked-in-migration **signature compatibility** (including missing RPC `PGRST202` and PostgREST schema exposure) without modifying hosted schemas unless separately approved. Version additive changes and test older supported clients. See `../reliability/OFFLINE_SYNC_NOTIFICATIONS.md` for idempotent writes and safe reconnect behavior; a client retry is not permission to repeat a privileged mutation.
