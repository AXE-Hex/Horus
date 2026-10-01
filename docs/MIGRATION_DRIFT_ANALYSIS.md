# Migration History Drift Analysis

**Scope:** read-only comparison for F0. No migration or remote history was
changed. Remote inspection read migration-history metadata and relation names
only; it did not execute SQL against the hosted database.

## Repository migration files

The repository contains 23 migration files:

```text
001_reset.sql
002_extensions.sql
003_types.sql
004_identity.sql
005_institution.sql
006_academic.sql
007_registration.sql
008_grading.sql
009_social.sql
010_messaging.sql
011_financial.sql
012_exams.sql
013_library.sql
014_system.sql
015_functions_triggers_rls.sql
20260928152302_database_contract_repair.sql
20260928160000_rbac_profile_security.sql
20260928170000_rls_database_authorization.sql
20260928180000_storage_access.sql
20260928222244_close_audit_authorization_findings.sql
20260929192617_secure_guest_signup_and_permissions.sql
20260929205234_complete_database_hardening.sql
20260929205453_require_academic_permissions_for_owned_records.sql
```

## Fresh local reset history

After `supabase db reset --local`, the local `supabase_migrations` history
contains exactly 23 versions matching the repository's logical migration
versions and descriptions. The reset applied the migrations from zero and
then `supabase/seed.sql`. The sequential versions `001` through `015` appear
in local history under their zero-padded version/name forms; the later
timestamped migrations match the corresponding repository filenames.

## Connected remote migration metadata

Read-only history query was made for project `reyvrbvdgojpnbecvzwn`. It
returned 24 rows. The remote initial history uses timestamp versions and has
an ordering difference between `003_types` and `002_extensions`:

```text
20260930223630 001_reset
20260930224555 003_types
20260930224601 002_extensions
20260930224741 003_types_completion
20260930224803 004_identity
20260930224810 005_institution
20260930224813 006_academic
20260930224816 007_registration
20260930224819 008_grading
20260930224822 009_social
20260930224824 010_messaging
20260930224827 011_financial
20260930224830 012_exams
20260930224833 013_library
20260930224836 014_system
20260930224838 015_functions_triggers_rls
20260930224844 20260928152302_database_contract_repair
20260930224846 20260928160000_rbac_profile_security
20260930224851 20260928170000_rls_database_authorization
20260930224854 20260928180000_storage_access
20260930224858 20260928222244_close_audit_authorization_findings
20260930224900 20260929192617_secure_guest_signup_and_permissions
20260930224903 20260929205234_complete_database_hardening
20260930224906 20260929205453_require_academic_permissions_for_owned_records
```

## Findings

| Finding | Classification | Evidence and limit |
|---|---|---|
| Remote `003_types_completion` has no matching repository migration | Possible schema-definition divergence | It is an extra applied remote history entry. History metadata does not reveal its SQL. Do not assume it was a no-op or reconstruct it speculatively. |
| Remote initial migration versions are timestamped while local reset records sequential versions | History/naming difference | Repository names and remote descriptions align except for the extra row. Supabase history metadata provides no SQL content hash. |
| Remote history orders `003_types` before `002_extensions` | History/order difference with possible definition implications | It may be safe if `003_types` is independent or extensions already existed, but migration bodies/schema snapshot are needed to prove equivalence. |
| Later repair/security migrations map to the repository's timestamped migration descriptions | History/name difference | Remote versions use execution timestamps while descriptions preserve source migration identifiers. This does not prove byte-identical SQL. |
| Relation-name inventory matched local reset names | Limited structural evidence | Read-only catalog comparison found the same named public tables, partitions, and view; `profile_directory` is a view omitted from the table-list API. Relation-name agreement does not prove matching columns, constraints, policies, grants, functions, triggers, or definitions. |

## OPS1 follow-up

Before modifying migration history, obtain an approved remote schema-only
snapshot and securely recover the SQL or source artifact for remote
`003_types_completion`. Compare normalized definitions for types, tables,
columns, constraints, indexes, RLS policies, grants, functions, triggers,
views, and storage policies against both the checked-in migration replay and
the live remote catalog. Decide whether to add a forward reconciliation
migration only after that evidence is reviewed. F0 deliberately created no
speculative migration and changed no production history.
