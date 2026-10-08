# OPS1 — Normalized Schema Diff

**OPS1-B interpretation update (2026-10-02):** Raw fingerprint counts below remain unchanged. `003_types_completion` source is `SOURCE_NOT_RECOVERABLE`; its current observable type effects are `SOURCE_NOT_RECOVERED_BUT_EFFECTS_FULLY_BOUNDED`. The 17 trigger definitions differ, but their tested behavior is equivalent. The Storage ACL serialization difference is not an effective security difference, and local-only Iceberg relations are isolated Supabase-managed internals. Current readiness is `S1_MIGRATION_SAFE = YES` for forward-only Horus application migrations; no migration change or S1 work is authorized here. See [`OPS1B_CANONICAL_SCHEMA_DECISION.md`](OPS1B_CANONICAL_SCHEMA_DECISION.md).

This is the object-level companion to [`OPS1_SCHEMA_RECONCILIATION.md`](OPS1_SCHEMA_RECONCILIATION.md). It compares a fresh reset of the 23 checked-in migrations against read-only remote `public,storage` catalog fingerprints. Local schema DDL: [`local_schema.sql`](evidence/ops1/local_schema.sql). Remote table metadata and fingerprints: [`remote_schema_catalog.json`](evidence/ops1/remote_schema_catalog.json), [`remote_schema_fingerprints.json`](evidence/ops1/remote_schema_fingerprints.json), and [`schema_fingerprints.json`](evidence/ops1/schema_fingerprints.json). No row data was included.

## Comparison method and totals

Fingerprint key = catalog object type + qualified object name. The fingerprint value is MD5 of deterministic normalized catalog definition fields; hashes are used for equality testing, not as a security primitive. The comparison covered enums, columns/defaults/nullability, constraints, indexes, views, function definitions/security/search path, triggers, RLS enabled/forced flags, policies, relation and routine ACL metadata, default privileges, schema grants, and extension names.

| Result | Count |
|---|---:|
| Local fingerprints | 2,472 |
| Remote fingerprints | 2,439 |
| `IDENTICAL` fingerprints | 2,418 |
| `LOCAL_EXTRA` | 35 |
| `REMOTE_EXTRA` | 2 |
| `DEFINITION_DIFFERENCE` | 17 |
| `SECURITY_DIFFERENCE` | 2 |
| Total classified differences | 56 |

Other classified category counts are zero for matched schema definitions; migration-history-only categories are itemized below. `UNKNOWN` applies to the unavailable source content of remote migration `003_types_completion`, not to a guessed SQL object.

## Migration history (separate from schema state)

| Object | Local | Remote | Category | Risk / likely origin / required action |
|---|---|---|---|---|
| Initial migration version IDs | Logical versions `001`–`015` | Timestamp IDs `20260930223630`–`20260930224838`, names preserve source labels | `NAMING_ONLY` | History encoding differs; do not rewrite remote history for appearance. |
| Initial ordering | `001_reset`, `002_extensions`, `003_types`, … | `001_reset`, `003_types`, `002_extensions`, `003_types_completion`, … | `ORDER_ONLY` | Recorded application order differs. Final catalog was compared independently; no migration-history operation is indicated. |
| Extra migration record | None | `20260930224741 / 003_types_completion` | `REMOTE_EXTRA`; source `SOURCE_NOT_RECOVERABLE` | Exact source/hash remains unavailable. Its current observable type effects are bounded: 27 public enums plus the Storage enum match definitions/labels. This does not establish historical SQL or historical data effects. Do not reconstruct or execute guessed SQL. |
| Timestamped hardening migrations | Repository version is filename timestamp | Remote version is execution timestamp; name contains repository filename | `NAMING_ONLY` / `HISTORY_ONLY` | Later descriptions map to the same source filenames; metadata does not prove byte-identical SQL. |

Exact histories are in [`local_migration_history.json`](evidence/ops1/local_migration_history.json) and [`remote_migration_history.json`](evidence/ops1/remote_migration_history.json).

## `LOCAL_EXTRA` — local Storage Iceberg catalog (35 object records)

The remote catalog has no `storage.iceberg_namespaces` or `storage.iceberg_tables`. The following full table definitions are present in the fresh local dump and absent remotely:

```sql
CREATE TABLE storage.iceberg_namespaces (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  bucket_name text NOT NULL,
  name text COLLATE pg_catalog."C" NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
  catalog_id uuid NOT NULL
);

CREATE TABLE storage.iceberg_tables (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  namespace_id uuid NOT NULL,
  bucket_name text NOT NULL,
  name text COLLATE pg_catalog."C" NOT NULL,
  location text NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  remote_table_id text,
  shard_key text,
  shard_id text,
  catalog_id uuid NOT NULL
);
```

Local-only child objects:

- Columns (18): `storage.iceberg_namespaces.{id,bucket_name,name,created_at,updated_at,metadata,catalog_id}`; `storage.iceberg_tables.{id,namespace_id,bucket_name,name,location,created_at,updated_at,remote_table_id,shard_key,shard_id,catalog_id}`.
- Constraints (5): `iceberg_namespaces_pkey`, `iceberg_namespaces_catalog_id_fkey`, `iceberg_tables_pkey`, `iceberg_tables_catalog_id_fkey`, `iceberg_tables_namespace_id_fkey`. The catalog FKs point to `storage.buckets_analytics(id)`; the tables namespace FK points to `storage.iceberg_namespaces(id)`; deletes cascade.
- Indexes (5): `iceberg_namespaces_pkey`, `iceberg_tables_pkey`, `idx_iceberg_namespaces_bucket_id` (unique `(catalog_id,name)`), `idx_iceberg_tables_location` (unique `(location)`), `idx_iceberg_tables_namespace_id` (unique `(catalog_id,namespace_id,name)`).
- RLS/grants: both local relations have RLS enabled; no force-RLS flag. The local dump grants `SELECT` to `anon` and `authenticated`, and all privileges to `service_role`. No policy for either Iceberg relation is present in the local policy catalog, so RLS denies ordinary roles absent another applicable bypass/owner path.

Classification for each of these 35 fingerprints: `LOCAL_EXTRA`. OPS1-B isolates the two Iceberg relations and dependent catalog objects as Supabase-managed schema, based on schema/owner, Storage migration ledger, official documentation, and absence of Horus migration/application references. Exact service/configuration origin is not proven; local and remote Storage ledgers have the same 73 ID/name pairs. Required action: do not create/drop these managed tables in a Horus migration.

## Timestamp helper and triggers

### Function and extension pair

| Object | Local fresh replay | Remote | Category | Risk / likely origin / action |
|---|---|---|---|---|
| `public.moddatetime()` | Present through extension `moddatetime`; C entry point `$libdir/moddatetime`, trigger argument `updated_at` | Absent | `LOCAL_EXTRA` | Local checked-in migrations create it; extension implementation is external. Do not remove or substitute without a forward migration/replay review. |
| `moddatetime` extension | Present locally | Absent remotely | `LOCAL_EXTRA` | Tracks the local helper implementation. |
| `public.horus_set_updated_at()` | Absent | Present, `plpgsql`, invoker security, no explicit function `search_path`; body: `BEGIN NEW.updated_at = now(); RETURN NEW; END;` | `REMOTE_EXTRA` | Remote definition has no recovered source. Exact origin unknown; likely remote-only setup/migration, but not attributed without evidence. |
| `ROUTINE_GRANTS` entries for the two names | Grant metadata attached to local extension function | Grant metadata attached to remote custom helper | `LOCAL_EXTRA` / `REMOTE_EXTRA` | These correspond to the absent/present function identities and are not independent grants to an application role. |

### All 17 trigger definition differences

For each row below, local is `BEFORE UPDATE ... EXECUTE FUNCTION moddatetime('updated_at')`; remote is `BEFORE UPDATE ... EXECUTE FUNCTION horus_set_updated_at()` (no trigger arguments). The target table has `updated_at` in both catalogs. Local C function uses the `updated_at` trigger argument. The remote PL/pgSQL body explicitly assigns `NEW.updated_at = now()`. Definitions are not identical, but controlled local probes tested caller-assigned timestamps and NULL, multi-row updates, timezone handling, and transaction-stable values; behavior matched. See [`OPS1B_TIMESTAMP_TRIGGER_ANALYSIS.md`](OPS1B_TIMESTAMP_TRIGGER_ANALYSIS.md).

| Qualified trigger | Local definition | Remote definition | Category | Risk / required action |
|---|---|---|---|---|
| `public.action_plan_items.action_plan_items_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Confirm intended canonical helper before future timestamp changes. |
| `public.colleges.colleges_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same. |
| `public.conversations.conversations_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same. |
| `public.courses.courses_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same. |
| `public.departments.departments_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same. |
| `public.enrollments.enrollments_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same. |
| `public.grades.grades_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same; avoid changing academic update semantics without review. |
| `public.invoice_schedules.invoice_schedules_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same; finance data update path. |
| `public.invoices.invoices_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same; finance data update path. |
| `public.library_borrows.library_borrows_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same. |
| `public.library_items.library_items_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same. |
| `public.online_exams.online_exams_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same; avoid changing exam update semantics without review. |
| `public.post_comments.post_comments_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same. |
| `public.posts.posts_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same. |
| `public.profiles.profiles_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same; profile update contract. |
| `public.registration_requests.registration_requests_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same; registration update contract. |
| `public.semester_gpa.semester_gpa_updated_at` | `moddatetime('updated_at')` | `horus_set_updated_at()` | `DEFINITION_DIFFERENCE` | Same; academic record update contract. |

## `SECURITY_DIFFERENCE` — Storage relation ACL fingerprints (P0 review)

| Object | Local raw ACL | Remote raw ACL | Semantic comparison / risk / action |
|---|---|---|---|
| `storage.buckets` | `{supabase_storage_admin=arwdDxtm/supabase_storage_admin,postgres=a*r*w*d*D*x*t*m*/supabase_storage_admin,service_role=arwdDxtm/supabase_storage_admin,authenticated=arwdDxtm/supabase_storage_admin,anon=arwdDxtm/supabase_storage_admin}` | `{supabase_storage_admin=a*r*w*d*D*x*t*m*/supabase_storage_admin,service_role=arwdDxtm/supabase_storage_admin,authenticated=arwdDxtm/supabase_storage_admin,anon=arwdDxtm/supabase_storage_admin,postgres=a*r*w*d*D*x*t*m*/supabase_storage_admin}` | Entry order is immaterial. Owner identity, direct effective privileges, and owner grant-option probes match. RLS and policies match. Raw serialization differs but `EFFECTIVE_STORAGE_SECURITY_EQUIVALENT = YES`; no P0 blocker remains. Do not change grants to normalize the hash. |
| `storage.objects` | Same as local `storage.buckets` | Same as remote `storage.buckets` | Same result. |

For both relations `relrowsecurity = true`, `relforcerowsecurity = false` in both environments. All **246** policy fingerprints match by name, command, roles, `USING`, and `WITH CHECK`. The ACL fingerprint does not demonstrate a widened anonymous/authenticated policy or an effective role grant difference. Retain the raw representation difference as evidence; no grant change is indicated.

## `IDENTICAL` security/application contract evidence

- 28 public/storage enums and labels match.
- 246 RLS policy definitions match exactly by normalized fingerprints.
- Application role and permission catalogs (`role_definitions`, `permissions`, `role_permissions`, `user_roles`) and profile contracts have equal fingerprints.
- Named application domains requested for comparison—courses/sections/prerequisites/semesters, registrations/requests, grades/attendance/schedules/exams, posts/comments/likes, conversations/members/messages, sessions, notifications/preferences, and application RPCs—have equal fingerprints, with timestamp triggers listed as the exception above.
- RLS enabled/forced flags, policy expressions, function `SECURITY DEFINER`, function configuration/search path, and routine grants match for all common non-differing object identities.
- Remote and local views each include the same `public.profile_directory` definition fingerprint.

## `UNKNOWN` / evidence limits

- The SQL behind `003_types_completion` cannot be recovered from migration metadata. No exact source/hash is available; the current observable type state matches, but historical statements/data effects are not recovered.
- Remote comparison used read-only normalized catalog fingerprints because there was no linked-project CLI configuration. It is comprehensive for the captured `public,storage` catalog fields, but it is not a full remote `pg_dump` artifact; no claim is made for uninspected `auth`/managed system schema internals.
- No difference is automatically repaired or hidden by this report. OPS1-B reviewed known Horus application definitions and selected a canonical timestamp helper. Current result: `S1_MIGRATION_SAFE = YES` for future forward-only Horus application migrations only. No migration history or schema changed, and this does not authorize S1.
