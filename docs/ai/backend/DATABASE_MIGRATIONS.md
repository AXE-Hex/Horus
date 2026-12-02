# HORUS — PostgreSQL Schema, Migrations, and Integrity

## Rules for the real database

- Use checked-in **versioned SQL migrations** as the design history; verify the actual target environment's applied schema when a live contract matters.
- Never edit previously applied history in place to hide a correction. Create a properly ordered migration when explicitly authorized.
- No automatic remote resets, destructive seeds, table drops, bulk import, production data changes or migration deployment without explicit owner authorization and a reviewed recovery path.
- Treat old handoff exports and planning spreadsheets as snapshots, not proof of current schema/deployment state.

## Migration design checklist

1. Inspect only the affected tables, FKs, constraints, indexes, triggers, views, grants, RLS policies, functions and dependent typed repository models.
2. Document the change's data classification, affected users/tenants, backward compatibility and rollout/rollback or restore strategy.
3. Ensure primary/foreign keys and check/unique constraints encode real invariants; don't rely on Flutter validators alone.
4. Use transactional migrations where supported. For long-running, nontransactional operations, document staged execution and failure recovery.
5. Preserve existing records and migration version history; handle backfill with safe bounds and row ownership.
6. Qualify schemas and review SQL `search_path`, especially with `SECURITY DEFINER` functions.
7. Enforce least-privilege grants and tenant-scoped RLS on accessible user data; check reads and writes separately.
8. Align RPC signatures, Dart DTO mappings, type errors and regression tests with the versioned change.
9. Run migrations and tests in an isolated local/test environment; inspect query plans when a data access path is performance-sensitive.
10. Report anything not executed, including hosted migration rollout and manual recovery drills.

## Critical invariants

- **Academic:** enrollment eligibility, group/section capacity, schedule conflicts, attendance permissions, assessment ownership, grade publication and appeal status follow approved institutional rule versions and server validation.
- **Finance:** amounts, balances, invoices, receipts and refunds require trusted transaction boundaries and idempotency; no fabricated payment success.
- **Membership:** access to shared records and collaboration resources follows scoped assignment and revocation.
- **Regulatory:** do not silently settle conflicting university requirements (credit counts, suspension/withdrawal, GPA, assessment rules); record precise blockers and seek approval.

## Nonbreaking rollout pattern

When appropriate: introduce compatible schema → deploy compatible repository changes → backfill with explicit approval → verify active reads/writes → retire obsolete fields in a separate authorized step. Never conflate conceptual cleanup with a safe production migration.

## Required evidence

Record exact migration identifiers, test commands, affected table/RPC contracts, pgTAP/RLS outcomes, concurrency checks where relevant, backup/recovery assumptions, and unverified deployment state. Record the evidence with the affected change; do not create a parallel tracking system within these rules.

## Migration safety details

Use forward-only versioned migration files consistent with the repository. Validate safe defaults and nullability before adding `NOT NULL`; recheck functions' `search_path`, execute grants, view column exposure, triggers, generated columns and index implications. Avoid irreversible destructive migrations when compatibility/backfill is feasible. Require authorization for rollout and document the recovery options. New backups and successful restoration rehearsals are optional for authorized non-destructive, backward-compatible hosted updates.

## Deployment compatibility and integrity

- Use additive/expand-and-contract schema changes when old and new clients may coexist; coordinate schema, generated types, repositories, RLS and tests before removing fields or RPC behavior.
- Design appropriate constraints, foreign keys, indexes and uniqueness rules for actual access patterns, including tenant scope and repeated requests.
- Evaluate transaction isolation and locking for capacity, concurrency and idempotency-sensitive operations. Test rollback/recovery in isolated environments.
- Avoid unapproved high-volume data backfills, resets or destructive production migration steps. Redact test fixtures and retain a recovery plan appropriate to data sensitivity.

## Expand–migrate–contract deployment discipline

1. Capture verified existing schema, grants, policies, data constraints, indexes and dependent client/RPC contracts.
2. Add compatible columns/tables/policies without breaking deployed clients; choose safe defaults and backfill strategy for existing rows.
3. Migrate data in scoped, restartable/idempotent batches as appropriate; measure lock/load impact and test failure/retry paths.
4. Update SQL functions and typed adapters without changing unverified public behavior; preserve versioned academic/financial invariants.
5. Verify access policy, indexes/query plans, data count checks and rollback/recovery options in an **isolated** environment.
6. Remove deprecated structures only after all supported callers and background processes are safely migrated and separately approved.

## Migration and SQL safety details

- Do not assume `DROP COLUMN`, `CASCADE`, mass updates or RLS-policy removal are safe. Prefer add/rename with compatibility where necessary; require explicit authorization for destructive actions.
- Treat column privacy, `GRANT`/`REVOKE`, `SECURITY DEFINER` execution, `search_path`, RLS `USING`/`WITH CHECK`, triggers and view exposure as part of every affected migration.
- Use real uniqueness, check, foreign-key and transaction constraints for important invariants; a Flutter validator is additional UX only.
- Concurrency-sensitive registration, payments and academic grades may require server-side atomic operations, row locks or optimistic version checks; choose based on verified data model.
- Test migrations forward/replay, non-empty data, failure/recovery and cross-role read/write denial using configured local/isolated PostgreSQL where supported. Report unsupported rollback honestly.
