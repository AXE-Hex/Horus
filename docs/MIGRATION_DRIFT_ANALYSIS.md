# Migration History Drift Analysis

**OPS1-B update:** 2026-10-01. Starting commit: `176655e1382ca359b761d9b8fdbd3aa81c368a98` on `ops/ops1b-canonical-schema`. This update supersedes OPS1's provisional `S1_MIGRATION_SAFE = NO`; it does not authorize S1.

## Confirmed migration histories

The repository contains **23** checked-in SQL migrations. The authoritative filenames, logical versions, SHA-256 hashes, extracted object names, and dependency signals are in [`repository_migrations.json`](evidence/ops1/repository_migrations.json).

A fresh `npx --no-install supabase db reset --local --yes` applied all 23 files in filename order and ran `supabase/seed.sql`. `supabase migration list --local` then showed 23 local history records. Machine-readable records are in [`local_migration_history.json`](evidence/ops1/local_migration_history.json).

The read-only remote migration metadata API returned **24** rows on two reads. The complete versions and names are in [`remote_migration_history.json`](evidence/ops1/remote_migration_history.json). The remote history uses timestamp versions and contains `003_types_completion` at version `20260930224741`; the repository and local replay have no corresponding migration.

Remote initial history records `003_types` before `002_extensions`. The local repository applies `002_extensions.sql` before `003_types.sql`. Remote timestamp/name mapping also differs from local migration versioning for the initial history and later maps source filenames into timestamped execution versions.

## Remote schema evidence and limits

Supabase CLI v2.118.0 was inspected, including `supabase db dump --help`. The command supports `--local`, `--linked`, and schema filtering. No linked-project CLI configuration/credentials were available in this checkout, so a remote CLI dump was not attempted. The remote comparison was instead collected by read-only catalog `SELECT`s through the connected Supabase metadata/query interface. They captured relation metadata and deterministic catalog fingerprints for `public` and `storage`; the artifacts are [`remote_schema_catalog.json`](evidence/ops1/remote_schema_catalog.json), [`remote_schema_fingerprints.json`](evidence/ops1/remote_schema_fingerprints.json), and [`schema_fingerprints.json`](evidence/ops1/schema_fingerprints.json). No remote rows were selected or exported.

The local SQL artifact [`local_schema.sql`](evidence/ops1/local_schema.sql) is a schema-only `public,storage` dump from the fresh local replay. It contains no `COPY` data section. Remote catalog evidence does not contain a full pg_dump SQL file; it contains normalized `public,storage` fingerprint categories and detailed values for material differences. OPS1-B reviewed those fingerprints, bounded the current application-schema differences, isolated managed Storage internals, and tested paired timestamp-trigger behavior. `REMOTE_FULL_DUMP` remains `BLOCKED`, but this reviewed evidence supports a forward-only Horus application migration readiness decision; it does not authorize S1.

## Findings

| Finding | Classification | Evidence and interpretation |
|---|---|---|
| One extra remote migration history row, `003_types_completion` | `REMOTE_EXTRA`; `SOURCE_NOT_RECOVERABLE` | Original SQL/checksum was not recovered. The live remote helper definition/call sites were captured but are not established as that migration's source. Current observable type state is bounded: 27 public enums plus the Storage enum match local definitions/labels. This does not establish historical statements or data-side effects. |
| Initial migration versions/names differ | `NAMING_ONLY` / `HISTORY_ONLY` | Remote records timestamp versions and repository-style descriptions. No evidence says the recorded history should be rewritten. |
| `003_types` and `002_extensions` order differs | `ORDER_ONLY` | This is a history/order fact, separate from schema equality. The final local/remote catalog comparison is the relevant definition check. |
| 2,418 normalized catalog object fingerprints match | `IDENTICAL` | The deterministic comparison covers enums, columns, constraints, indexes, views, functions, routine and relation grants, triggers, RLS metadata, and policies across `public,storage`. |
| 17 public `updated_at` triggers and their backing helper differ | `DEFINITION_DIFFERENCE`; tested behavior equivalent | Local replay uses extension `moddatetime(updated_at)`; remote uses invoker PL/pgSQL `public.horus_set_updated_at()` with no trigger argument and a body assigning `NEW.updated_at = now()`. Rollback-only local probes tested manual timestamp/NULL replacement, multi-row updates, timezone-independent instant, and transaction-stable timestamp behavior; both matched. Canonical recommendation for future triggers: the Horus helper via a separately authorized forward-only migration. |
| Local-only Storage Iceberg catalog relations | `LOCAL_EXTRA`; managed-schema drift | Local Storage has `iceberg_namespaces` and `iceberg_tables`; both are owned by `supabase_storage_admin`, absent remotely, and have no Horus migration/application references. The 73-entry local/remote Storage migration ledgers match, so exact origin is unknown. Do not treat these as Horus product schema. |
| Storage relation ACL fingerprint differs for `buckets` and `objects` | `SECURITY_DIFFERENCE`; effective security equivalent | Raw ACL differs in owner grant-option serialization/order. Effective-privilege and ownership checks show `anon`, `authenticated`, `service_role`, `postgres`, and owner grant-option behavior match. All 246 policy fingerprints and RLS flags match. No unresolved effective Horus security difference was found. |

Detailed object-by-object results and fingerprint counts are in [`OPS1_SCHEMA_DIFF.md`](OPS1_SCHEMA_DIFF.md). The authenticated Horus application schema has no unexplained definition difference after excluding proven managed Iceberg internals and accounting for the timestamp helper/trigger pair. Their fingerprints still differ even though tested behavior matches. See [`OPS1B_CANONICAL_SCHEMA_DECISION.md`](OPS1B_CANONICAL_SCHEMA_DECISION.md), [`OPS1B_TIMESTAMP_TRIGGER_ANALYSIS.md`](OPS1B_TIMESTAMP_TRIGGER_ANALYSIS.md), and [`OPS1B_STORAGE_BOUNDARY.md`](OPS1B_STORAGE_BOUNDARY.md).

## Fresh local database regression

The fresh local reset and seed passed. After reset:

- pgTAP: **8 files, 280/280 assertions PASS**.
- Database lint: **PASS**, no schema errors, `--fail-on warning`.
- Storage/Auth API validation: **PASS**; loopback-only tests included account auth, upload validation, ownership, guest boundaries, and typed projections.
- Development fixtures: **12/12 PASS**, with **30** permissions; the guest fixture has zero grants.
- Role/route verifier: **21 roles × 47 protected routes PASS**, 30 permissions, 10 public routes, and 58 GoRouter declarations covered.

No production DDL/DML, migration repair, reset, or migration application was run. No production application rows, Auth rows, credentials, or storage objects were exported.

## OPS1-B source recovery and readiness update

Searches covered tracked Git history and refs, local refs/objects, stash/reflog, GitHub repository history and all 13 remote branches, Supabase CLI artifacts, and safe repository-local recovery sources. No exact or partial original `003_types_completion` SQL was recovered. The live helper definition is separate evidence and is not attributed to that migration.

The migration most likely completed custom type definitions before `004_identity` (inference from its name and history position). Current observable effects are bounded: all public enum definitions and labels match local replay; no residual remote-only type is present. This does not claim original SQL or historical data effects are known.

The full remote CLI schema-only dump is blocked because CLI authentication/linking is unavailable. No credentials were supplied or exposed. Current `public,storage` catalog fingerprints and detailed differences cover the Horus application contract. Storage Iceberg tables are isolated as managed internals; `storage.buckets`/`objects` effective privileges and policies match. Timestamp implementation behavior passed local controlled tests.

**Current OPS1-B result: `S1_MIGRATION_SAFE = YES` for forward-only Horus application migrations, as a readiness finding only.** No migration was changed or created, and the instruction remains to stop before S1. This does not cover migrations that touch Supabase-managed internals and does not authorize remote operations. Do not change remote history for cosmetic equality.

OPS1-B repeated fresh local reset/seed and regression: 23/23 migrations applied; 8 pgTAP files / 280 assertions passed; database lint passed; Storage/Auth API checks passed; development accounts 12/12 passed; role-route matrix 21 × 47 passed with 30 permissions.
