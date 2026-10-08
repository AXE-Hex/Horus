# OPS1-B — Supabase Storage Boundary

## Decision

**`STORAGE_MANAGED_DRIFT = YES`; the two Iceberg relation differences are isolated Supabase-managed schema, not Horus product schema.** The exact remote Storage service build version is unavailable, and the evidence does not prove that a version-number difference caused the schema delta.

## Version and history evidence

- Supabase CLI: `2.118.0`.
- Local Storage API image: `public.ecr.aws/supabase/storage-api:v1.77.0`.
- Local Postgres image: `public.ecr.aws/supabase/postgres:17.6.1.171`.
- Remote Postgres metadata: `17.11.0.002`.
- Remote Storage API build: not exposed by the connected project metadata/API tools. CLI project listing needs an access token, and the CLI checkout has no linked project. No credential was supplied or guessed. An unauthenticated browser request to `/storage/v1/version` was inaccessible; that endpoint was not retried with a key.
- `storage.migrations`: **73 local and 73 remote entries; exact ID/name sets are identical**. See [`evidence/ops1b/storage_migrations.json`](evidence/ops1b/storage_migrations.json).

The identical Storage migration ledger alongside differing internal relations means the catalog delta cannot simply be attributed to differing recorded Storage migration versions. It may reflect service build/configuration behavior or an untracked managed-schema change; available evidence does not distinguish these origins.

## Internal Iceberg catalog

Read-only relation catalog query:

| Relation | Local | Remote | Local owner/RLS |
|---|---|---|---|
| `storage.iceberg_namespaces` | Present | Absent | `supabase_storage_admin`; RLS enabled, not forced |
| `storage.iceberg_tables` | Present | Absent | `supabase_storage_admin`; RLS enabled, not forced |

The checked-in local config has `storage.analytics.enabled = false` and `storage.vector.enabled = true`; the two Iceberg metadata relations are still present in the local Storage schema. The official Supabase docs describe Analytics Buckets as using an Iceberg REST Catalog for metadata separately from S3-compatible data storage ([Iceberg Catalog](https://supabase.com/docs/guides/storage/analytics/connecting-to-analytics-bucket), [Creating Analytics Buckets](https://supabase.com/docs/guides/storage/analytics/creating-analytics-buckets)).

Ownership conclusion: the `storage` schema/`supabase_storage_admin` owner, the Supabase-managed migration ledger, the official catalog role, and lack of Horus migration/Flutter references identify these as managed internals. This is an evidence-based classification, not a claim that their exact deployment origin is known. No Horus migration should create, drop, grant, or reconcile these relations to force local/remote fingerprints equal.

## Horus-owned Storage integration boundary

Horus uses `storage.buckets` and `storage.objects` for its application file access contract. Checked-in policies use ownership, bucket, membership, course/file, and post visibility conditions. The independent local catalog comparison found:

- 246 total public/Storage policy fingerprints match.
- All 20 Storage policies match exactly by roles, commands, `USING`, and `WITH CHECK`.
- `storage.buckets` and `storage.objects` have RLS enabled and not forced in both environments.
- Effective direct privileges for `anon`, `authenticated`, `service_role`, and `postgres` match.
- `supabase_storage_admin` owns both relations in both environments. Effective SELECT/UPDATE grant options are true in both. Raw ACL text only varies in explicit owner grant-option notation and entry order.
- Result: **`EFFECTIVE_STORAGE_SECURITY_EQUIVALENT = YES`**.

Machine-readable owner/ACL/policy results are in [`evidence/ops1b/storage_acl_catalog.json`](evidence/ops1b/storage_acl_catalog.json). Local Storage/API behavior passed the loopback-only suite after a fresh local reset.

## Migration ownership check

Repository migrations and production Flutter sources contain no references to:

- `storage.iceberg_namespaces`
- `storage.iceberg_tables`
- `storage.buckets_analytics`
- `storage.buckets_vectors`

They do use `storage.buckets` and `storage.objects` for grants and RLS policy setup. This keeps Horus authorization contracts in scope while excluding service-owned analytics catalog internals.

## OPS1-B impact

Storage managed-schema drift does not block forward-only Horus application migrations because no Horus migration or production Flutter path depends on the two absent remote Iceberg tables, the Horus Storage access-policy sets match, and the ACL effective-permission check is equivalent. Future work must continue to avoid assuming these internal catalog tables exist on hosted projects.
