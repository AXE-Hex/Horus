# OPS1-B — Canonical Schema Decision

## Final statuses

| Required field | Result |
|---|---|
| `SOURCE_RECOVERY_STATUS` | `SOURCE_NOT_RECOVERABLE` |
| `REMOTE_FULL_DUMP` | `BLOCKED` |
| `TIMESTAMP_TRIGGER_EQUIVALENCE` | `YES` for the tested PostgreSQL behavior contract |
| `CANONICAL_TIMESTAMP_IMPLEMENTATION` | **B — `public.horus_set_updated_at()` using `now()`** |
| `STORAGE_MANAGED_DRIFT` | `YES` — local-only Iceberg catalog relations; exact service/configuration origin unknown |
| `EFFECTIVE_STORAGE_SECURITY_EQUIVALENT` | `YES` |
| `HORUS_APPLICATION_SCHEMA_STATUS` | All public Horus objects match except the timestamp helper/17 trigger definitions; tested behavior matches. Horus Storage policy/ACL contract is effectively equivalent. |
| `003_TYPES_COMPLETION_EFFECT_STATUS` | `SOURCE_NOT_RECOVERED_BUT_EFFECTS_FULLY_BOUNDED` for the current observable schema state; original SQL/provenance remains unknown |
| `S1_MIGRATION_SAFE` | **`YES` for forward-only Horus application migrations** |
| `BLOCKERS` | None for forward-only Horus application schema work. Raw remote pg_dump remains unavailable; original migration SQL is unrecoverable. Do not touch managed Storage internals. |

**This is a readiness decision only. S1 has not started.** No migration files were changed or created, and nothing was applied remotely.

## Source recovery

The source file for remote migration `003_types_completion` (`20260930224741`) was not recovered. Search coverage included local tracked history/refs, GitHub repository history and all 13 remote branches, tags, the exact historical path, stash, reflog, dangling objects, repository-local files, and Supabase CLI artifacts. The one unreachable blob matching the text `NEW.updated_at = now()` was an earlier local schema dump. Its match belongs to Supabase-managed `storage.update_updated_at_column()`, not the Horus helper; it had neither target migration nor helper provenance.

The live remote `public.horus_set_updated_at()` definition and its 17 call sites were captured from read-only catalog queries. This is evidence of current live objects, not recovery of source code for the migration that created them. See [`source_recovery.json`](evidence/ops1b/source_recovery.json).

### What `003_types_completion` most likely established

Its position after `003_types` and `002_extensions` and before `004_identity`, together with its name, most strongly suggests a completion/repair for custom type definitions needed by following migrations. This is an inference, not recovered SQL. Current type state is fully observable and equal: 27 public enum definitions plus the Storage enum are present locally and remotely with matching labels. There is no remaining remote-only or differently defined type fingerprint. Thus the migration has no unexplained **current schema** effect. No claim is made about its original statements or unobservable historical data side effects.

## Timestamp helper and canonical implementation

All 17 affected tables have identical `updated_at` types (`timestamptz`), non-nullability, defaults, trigger timing/event/row level, and no trigger condition. Local uses the `moddatetime` extension argument `updated_at`; remote uses the one-line invoker PL/pgSQL helper. A local rollback-only experiment showed both replace caller-supplied values and `NULL`, handle multi-row updates, store the same instant under a non-UTC session zone, and use a stable transaction timestamp across repeated updates in one transaction.

Choose **B, `public.horus_set_updated_at()`** for future triggers because it is the established remote implementation, uses built-in PL/pgSQL, avoids requiring the optional C extension on a hosted target, and has a simple auditable body. When an authorized future migration introduces a new trigger that needs this helper, it must define the helper before creating that trigger; a migration may be forward-only and idempotent. Existing repository migrations remain unchanged by OPS1-B. A cosmetic rewrite of the old migration ledger or trigger definitions is not needed solely to erase a behavior-equivalent implementation difference.

## Storage boundary and ACL decision

The local Storage API image is `v1.77.0`; the remote Supabase project metadata does not expose its Storage service build version. The local and remote `storage.migrations` ledgers contain the same **73/73** ID/name pairs. Despite that equal ledger, local has `storage.iceberg_namespaces` and `storage.iceberg_tables`, both owned by `supabase_storage_admin`; remote has neither. Both are under the Supabase-managed `storage` schema, no Horus migration or production Flutter code references them, and Horus migrations do not create/drop them. Storage migrations/reporting can treat this as isolated managed-schema drift. Do not add Horus migrations to create or drop them.

Horus's actual Storage integration remains `storage.buckets`/`storage.objects` grants and policies. Their 246 policy fingerprints match, including the 20 Storage policies. `anon`, `authenticated`, `service_role`, and `postgres` effective relation privileges match. For both tables in both environments, `supabase_storage_admin` is the owner and has effective SELECT/UPDATE grant options. Raw ACL strings differ only in owner grant-option serialization/order. Therefore `EFFECTIVE_STORAGE_SECURITY_EQUIVALENT = YES`; no P0 application-role security blocker remains.

The distinction is supported by official Supabase documentation describing Iceberg Analytics as a managed catalog metadata layer distinct from S3 object data: [Supabase Iceberg Catalog / Analytics Buckets](https://supabase.com/docs/guides/storage/analytics/creating-analytics-buckets). Treating the relations as platform-managed is also based on their schema/owner, Storage migration ledger, and absence from Horus migration/application references.

## Remote access limit

Supabase CLI 2.118.0 supports `db dump --linked --schema`, but `projects list` reports that no CLI access token is available and `supabase status` shows `linked_project: null`. No credentials were invented, printed, or entered; no `supabase link` or remote dump was attempted. Thus **`REMOTE_FULL_DUMP = BLOCKED`**. The current application schema is nevertheless bounded by the existing full normalized `public,storage` catalog fingerprints (2,439 remote objects), the local schema-only replay, and the object-by-object differences. No application data was selected or exported.

## Why S1 readiness is YES

The seven schema-readiness conditions are met for **forward-only Horus application migrations**:

1. The current Horus-owned `public` schema and Storage access contracts are covered by normalized catalog fingerprints and the detailed difference set.
2. All application differences are understood: the timestamp implementation differs in definition but matched in controlled behavior; no other Horus-owned definitions differ.
3. No unresolved effective Horus authorization difference remains: grants, owner grant options, RLS, and policies are equivalent.
4. The internal Iceberg tables are isolated as Supabase-managed relations and are not referenced by Horus migrations or Flutter production code.
5. `003_types_completion` source remains unknown, but its final observable type/schema state has no unexplained residual difference; the original SQL is not represented as recovered.
6. A canonical timestamp strategy (B) is selected.
7. Future work can add forward-only migrations without altering or repairing historic migration rows.

The blocked raw pg_dump is recorded as a limitation, but it does not leave an unknown Horus application definition in the catalog comparison. It does not authorize S1 to start: that remains subject to the user's explicit next-step authorization. Any future migration touching Storage internals, requiring unknown managed schemas, or relying on raw production rows needs a separate scoped review.

## OPS1-B regression

After a fresh local reset and seed:

- pgTAP: **8 files, 280/280 PASS**.
- Database lint: **PASS**, no schema errors.
- Local Storage/Auth API tests: **PASS**.
- Development accounts: **12/12 PASS**; guest has zero grants.
- Role/route matrix: **21 × 47 PASS**, 30 permissions; all 58 GoRouter declarations covered.
- Timestamp trigger experiment: **PASS**, both implementations matched the observed contract; all test DDL and rows rolled back.
- Remote migration history: read-only; OPS1's 24-row `003_types_completion` entry remained present.
- `git diff --check`: recorded after documentation edits before commit.

No migration, application code, production schema, production data, or remote migration history changed. The three pre-existing untracked logo images were not modified, staged, or committed.
