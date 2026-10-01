# Migration History Drift Analysis

**OPS1 update:** 2026-10-01. Starting source commit: `fac6eddcef6a901e642e68b9c3532d6e4f35b3cc` on `ops/migration-drift-reconciliation`.

## Confirmed migration histories

The repository contains **23** checked-in SQL migrations. The authoritative filenames, logical versions, SHA-256 hashes, extracted object names, and dependency signals are in [`repository_migrations.json`](evidence/ops1/repository_migrations.json).

A fresh `npx --no-install supabase db reset --local --yes` applied all 23 files in filename order and ran `supabase/seed.sql`. `supabase migration list --local` then showed 23 local history records. Machine-readable records are in [`local_migration_history.json`](evidence/ops1/local_migration_history.json).

The read-only remote migration metadata API returned **24** rows on two reads. The complete versions and names are in [`remote_migration_history.json`](evidence/ops1/remote_migration_history.json). The remote history uses timestamp versions and contains `003_types_completion` at version `20260930224741`; the repository and local replay have no corresponding migration.

Remote initial history records `003_types` before `002_extensions`. The local repository applies `002_extensions.sql` before `003_types.sql`. Remote timestamp/name mapping also differs from local migration versioning for the initial history and later maps source filenames into timestamped execution versions.

## Remote schema evidence and limits

Supabase CLI v2.118.0 was inspected, including `supabase db dump --help`. The command supports `--local`, `--linked`, and schema filtering. No linked-project CLI configuration/credentials were available in this checkout, so a remote CLI dump was not attempted. The remote comparison was instead collected by read-only catalog `SELECT`s through the connected Supabase metadata/query interface. They captured relation metadata and deterministic catalog fingerprints for `public` and `storage`; the artifacts are [`remote_schema_catalog.json`](evidence/ops1/remote_schema_catalog.json), [`remote_schema_fingerprints.json`](evidence/ops1/remote_schema_fingerprints.json), and [`schema_fingerprints.json`](evidence/ops1/schema_fingerprints.json). No remote rows were selected or exported.

The local SQL artifact [`local_schema.sql`](evidence/ops1/local_schema.sql) is a schema-only `public,storage` dump from the fresh local replay. It contains no `COPY` data section. Remote catalog evidence does not contain a full pg_dump SQL file; it contains complete normalized fingerprint categories and detailed values for the material differences. This limitation is one reason S1 is not migration-safe yet.

## Findings

| Finding | Classification | Evidence and interpretation |
|---|---|---|
| One extra remote migration history row, `003_types_completion` | `REMOTE_EXTRA`; source status `UNKNOWN` | It has no checked-in or recoverable source artifact. Migration metadata does not contain its SQL or checksum. Do not assume its content or reconstruct it speculatively. |
| Initial migration versions/names differ | `NAMING_ONLY` / `HISTORY_ONLY` | Remote records timestamp versions and repository-style descriptions. No evidence says the recorded history should be rewritten. |
| `003_types` and `002_extensions` order differs | `ORDER_ONLY` | This is a history/order fact, separate from schema equality. The final local/remote catalog comparison is the relevant definition check. |
| 2,418 normalized catalog object fingerprints match | `IDENTICAL` | The deterministic comparison covers enums, columns, constraints, indexes, views, functions, routine and relation grants, triggers, RLS metadata, and policies across `public,storage`. |
| 17 public `updated_at` triggers and their backing helper differ | `DEFINITION_DIFFERENCE` | Local replay uses extension `moddatetime(updated_at)`; remote uses `public.horus_set_updated_at()` with an empty trigger-argument list. The remote function body sets `NEW.updated_at = now()`. This is a real definition difference even though both are intended to maintain the same column. Exact equivalence has not been assumed. |
| Local-only Storage Iceberg catalog relations | `LOCAL_EXTRA` | Local Storage catalog includes `iceberg_namespaces` and `iceberg_tables` with their columns, constraints, indexes, RLS metadata, and grants; those relations are absent remotely. This appears associated with different managed Storage schema versions, but the migration history does not prove its origin. |
| Storage relation ACL fingerprint differs for `buckets` and `objects` | `SECURITY_DIFFERENCE` (P0 reviewed) | Raw ACL text differs in the explicit owner grant-option representation. Grantee privileges for `anon`, `authenticated`, `service_role`, and `postgres` match; the owner also has implicit owner authority. All 246 policy fingerprints and RLS flags match. No effective application-role grant or policy mismatch was found. Any future grant change still requires P0 review. |

Detailed object-by-object results and fingerprint counts are in [`OPS1_SCHEMA_DIFF.md`](OPS1_SCHEMA_DIFF.md). The authenticated application schema, including `profiles`, role/permission tables, course/registration/grade/attendance/schedule objects, social and messaging objects, sessions, notifications, and application RPC/helper functions, has matching normalized fingerprints except for the timestamp helper/trigger set described above.

## Fresh local database regression

The fresh local reset and seed passed. After reset:

- pgTAP: **8 files, 280/280 assertions PASS**.
- Database lint: **PASS**, no schema errors, `--fail-on warning`.
- Storage/Auth API validation: **PASS**; loopback-only tests included account auth, upload validation, ownership, guest boundaries, and typed projections.
- Development fixtures: **12/12 PASS**, with **30** permissions; the guest fixture has zero grants.
- Role/route verifier: **21 roles × 47 protected routes PASS**, 30 permissions, 10 public routes, and 58 GoRouter declarations covered.

No production DDL/DML, migration repair, reset, or migration application was run. No production application rows, Auth rows, credentials, or storage objects were exported.

## Required next evidence

Before S1 creates or applies schema changes, recover the exact source/hash for `003_types_completion` or establish through an approved, complete schema-only remote dump and human review what it introduced. Then resolve whether the remote `horus_set_updated_at()` implementation and Storage-version objects are canonical or require a forward-only reconciliation. Do not change remote history for cosmetic equality.
