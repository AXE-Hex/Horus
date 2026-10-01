# OPS1 — Migration History & Schema Drift Reconciliation

**Status:** OPS1 original assessment retained for history; superseded by the OPS1-B canonical decision below. No schema reconciliation is authorized or performed.

## Scope and starting point

- Repository: Horus.
- Starting branch: `feat/f0-core-foundation`.
- Starting commit: `fac6eddcef6a901e642e68b9c3532d6e4f35b3cc`.
- OPS1 branch: `ops/migration-drift-reconciliation`.
- Current target project was identified as the Horus Supabase project from connected project metadata; remote actions were limited to migration/table metadata reads and catalog `SELECT`s.
- No migration, source, application code, schema, row, or remote history was changed.

At the requested safe-start check, the branch was correct but the worktree was **not clean**: three pre-existing untracked image assets were present (`assets/images/Logo.png`, `Logo_dark_1.png`, `Logo_light_1.png`). They were not edited, staged, deleted, or included in the OPS1 commit. OPS1 changes are documentation/evidence only.

## Repository and local replay

- Repository migration files: **23**; per-file name, version, SHA-256, object inventory, and dependency signals are in [`evidence/ops1/repository_migrations.json`](evidence/ops1/repository_migrations.json).
- Fresh command: `npx --no-install supabase db reset --local --yes`.
- Result: all 23 repository migrations replayed from zero; `supabase/seed.sql` ran.
- Fresh local history: **23** versions; see [`evidence/ops1/local_migration_history.json`](evidence/ops1/local_migration_history.json).
- pgTAP: **8 files / 280 assertions PASS**.
- Database lint: **PASS**, no schema errors (`--fail-on warning`).
- Storage/Auth API suite: **PASS**.
- Development-account verification: **12/12 PASS**, guest has zero permissions.
- Role-route verifier: **21 × 47 protected route checks PASS**, 21 roles, 30 permission codes, 10 public routes, all 58 GoRouter declarations covered.

## Remote migration history

A read-only migration metadata read returned **24** rows, confirmed on a second read. The full exact list is [`evidence/ops1/remote_migration_history.json`](evidence/ops1/remote_migration_history.json).

History differences:

1. Remote history has `003_types_completion` at version `20260930224741`; there is no matching repository/local migration.
2. Remote initial entries are timestamp versions, with `003_types` ordered before `002_extensions`; local replay applies `002_extensions` before `003_types`.
3. Later remote rows use timestamp versions while names preserve repository migration identifiers.

## `003_types_completion` source recovery

**Classification: `NOT_FOUND`.**

Searches covered current files (excluding the report references), all reachable Git object paths/refs, migration history, file-specific history, reflog (reviewed earlier in OPS1), and 62 unreachable commit/tree objects. No source file or exact SQL artifact was found. The remote metadata endpoint provides only version/name metadata, not SQL or a content hash. No SQL has been guessed or executed.

## Schema evidence and method

Inspected Supabase CLI v2.118.0 and `supabase db dump --help`. A schema-only local dump was created after fresh reset for `public,storage`: [`evidence/ops1/local_schema.sql`](evidence/ops1/local_schema.sql). It is 417,595 bytes, contains no `COPY` data sections, and credential-pattern checks returned zero matches.

No linked-project CLI configuration or usable CLI remote connection was present, so no `supabase db dump --linked` was attempted. Remote data was obtained through read-only metadata and `SELECT` catalog inspection only. The remote evidence is [`remote_schema_catalog.json`](evidence/ops1/remote_schema_catalog.json) plus full normalized catalog fingerprints in [`remote_schema_fingerprints.json`](evidence/ops1/remote_schema_fingerprints.json). The remote evidence contains no application rows. The MCP catalog method produces normalized definitions/fingerprints rather than a complete remote pg_dump SQL artifact; exact values for every material mismatch are recorded in the detailed diff report. This limits certainty about omitted system schemas and reinforces the conservative readiness result.

### Comparison totals

| Measure | Local fresh replay | Remote | Result |
|---|---:|---:|---|
| Normalized catalog fingerprints | 2,472 | 2,439 | — |
| Exact matching fingerprints | — | — | 2,418 |
| Material fingerprint differences | — | — | 56 |
| Public/storage enum definitions (including labels) | 28 | 28 | Identical |
| Public functions | 49 | 49 | Same count; only timestamp helper pair differs |
| Triggers | 52 | 52 | Same count; 17 timestamp triggers differ |
| RLS policies | 246 | 246 | Identical expressions/roles/commands |
| Storage relations | 10 | 8 | Two local-only Iceberg catalog relations |

The complete object set and classifications are in [`OPS1_SCHEMA_DIFF.md`](OPS1_SCHEMA_DIFF.md). The explicit security check included relation RLS enabled/forced flags, policy roles and expressions, relation ACLs, and function security-definer/search-path metadata.

## Security differences

The initial fingerprint pass classified `storage.buckets` and `storage.objects` relation-grant fingerprints as `SECURITY_DIFFERENCE` (P0 review required). Exact raw ACL inspection then established:

- For both relations, the `anon`, `authenticated`, and `service_role` ACL entries match between environments; the `postgres` grant-option entry also matches.
- The raw ACL differs only in the explicit grant-option notation for `supabase_storage_admin`, which is the table owner and already has implicit owner authority. There is no observed effective application-role grant difference.
- `relrowsecurity` is enabled in both environments, `relforcerowsecurity` is false in both, and all **246** local/remote RLS policy fingerprints match, including Storage policy definitions.
- No difference was found in application role/permission tables, application RPC security/search-path fingerprints, or user-data privacy policies.

Therefore the raw ACL mismatch remains explicitly classified `SECURITY_DIFFERENCE` for future P0 review, but evidence does **not** establish a production security regression that should be reconciled by changing remote grants. Do not broaden or reduce grants based only on the differing ACL serialization.

## Reconciliation decision

**OPS1-time decision C — SOURCE RECOVERY REQUIRED.**

The exact source for a remote-only applied migration is unknown, and the remote catalog has real definition differences (timestamp triggers/helper and Storage catalog inventory). The 2,418 matching fingerprints and identical RLS policy set are strong evidence of broad equivalence, but they do not prove what the missing migration did or establish canonical intent for the nonmatching definitions. A speculative forward migration is not justified by current evidence.

**OPS1-time `S1_MIGRATION_SAFE = NO`.**

Blockers:

1. `003_types_completion` source/checksum is not available, so its effect cannot be tied to source control.
2. The 17 trigger definitions differ between checked-in local replay and remote schema.
3. Storage relation inventory/version differs, and a remote CLI schema dump was unavailable.
4. No reviewed decision establishes which differing definitions are intended canonical state.

Future work should recover the exact migration artifact or capture and review a complete remote schema-only dump through an approved linked CLI connection. Compare it with the existing local dump/fingerprints and then decide if a forward-only migration is required. Do not edit migration history to make lists cosmetically equal.

## No-mutation attestation

- All remote operations in OPS1 were read-only project/history/table metadata or catalog `SELECT` statements.
- No remote migration, migration repair, reset, production DDL, or production DML was run.
- No production application/Auth rows, password hashes, tokens, emails, profile rows, storage objects, or credentials were exported into OPS1 evidence.
- No repository migration file changed; local replay remains reproducible from all 23 checked-in migrations and seed.
- No push occurred.

## OPS1 completion qualification

Database/schema analysis and documentation are complete, but the literal start-state condition was not met: the worktree had three unrelated untracked image files before OPS1. They remain preserved and uncommitted. OPS1 documentation/evidence is committed separately; the branch is not reported as a clean worktree while those pre-existing files remain.

## OPS1-B superseding assessment (2026-10-01)

OPS1-B started at `176655e1382ca359b761d9b8fdbd3aa81c368a98` on `ops/ops1b-canonical-schema`. It is an evidence-only continuation; the original OPS1 findings above remain as the record of what was known at that time.

- Source recovery: `SOURCE_NOT_RECOVERABLE` for the original `003_types_completion` SQL. The live remote `horus_set_updated_at()` body/call sites were recovered from catalog reads, not tied to that migration.
- Effects: `SOURCE_NOT_RECOVERED_BUT_EFFECTS_FULLY_BOUNDED` for current observable schema definitions: 27 public enum definitions plus the Storage enum match by labels. This does not recover historical SQL or bound historical data-side effects.
- Remote full dump: `BLOCKED`; Supabase CLI 2.118.0 had no authenticated linked project. Read-only catalog evidence was used; no credentials were invented or exposed.
- Timestamp triggers: the 17 local `moddatetime('updated_at')` and remote `horus_set_updated_at()` trigger definitions differ, but rollback-only behavior probes matched the tested contract. Canonical recommendation for future triggers is `public.horus_set_updated_at()` with `now()`.
- Storage: `storage.iceberg_namespaces` and `storage.iceberg_tables` are isolated as Supabase-managed local-only internals. Local/remote Storage migration ledgers match 73/73. The Horus bucket/object policy definitions, RLS state, and effective application-role privileges match; the raw ACL serialization difference is not an effective security difference.
- Current readiness: **`S1_MIGRATION_SAFE = YES` for forward-only Horus application migrations**. This supersedes the OPS1-time NO because the differences are now bounded and classified. It is not authorization to begin S1 or to change existing/remote migration history. Managed Storage internals remain outside that scope.
- Revalidation: fresh local reset/seed passed (23 migrations), pgTAP 8 files / 280 assertions, database lint, Storage/Auth API suite, 12/12 development accounts, and 21 × 47 role-route checks with 30 permissions.

The detailed current decision and object evidence are in [`OPS1B_CANONICAL_SCHEMA_DECISION.md`](OPS1B_CANONICAL_SCHEMA_DECISION.md), [`OPS1B_TIMESTAMP_TRIGGER_ANALYSIS.md`](OPS1B_TIMESTAMP_TRIGGER_ANALYSIS.md), and [`OPS1B_STORAGE_BOUNDARY.md`](OPS1B_STORAGE_BOUNDARY.md).
