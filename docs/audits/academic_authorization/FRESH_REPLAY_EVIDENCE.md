# H13 isolated migration replay and ancestry evidence

All 56 repository migrations replayed in order using ON_ERROR_STOP and a transaction per migration. All 29 SQL suites passed, with 1,015 assertions. Each suite runs in a rolled-back transaction. The five H13 suites account for 107 assertions, including 21 ancestry checks.

The fresh test container is supabase_db_HorusH13Replay20261110, using the already cached Supabase PostgreSQL 17.11.0.004 image, no network, no host ports and tmpfs data. Bootstrap used schema-only Auth/Storage/Realtime platform definitions from the existing local stack; no user records were copied. Application policies and the application Auth trigger were excluded from bootstrap so repository migrations recreated them. Exact missing platform ownership and public bootstrap ACLs were reproduced only in the isolated cluster. Existing cached extension functions were retained after comparison. This is a fresh application migration replay over a reconstructed platform foundation, not verification of a pristine complete Supabase CLI stack.

Initial bootstrap failures and six fixture-dependent SQL failures are preserved privately. The configured unchanged supabase/seed.sql was then applied only to the new disposable database. The six suites require its existing synthetic fixtures. No assertions, RLS, constraints or security checks were weakened. The local seed includes legacy staff roles for test scenarios; these do not approve H13 institutional authority.

The original Preauth database was rechecked: 51 applied migrations, 12 Auth users, no academic_authz schema. Original branch and HEAD are unchanged. No hosted operations, commits or deployments occurred.

Private reproducible evidence: fresh-replay/migration-replay-results.json and fresh-replay/sql-with-configured-seed/results.json under the protected horus-academic-authorization-2026-11-10 output directory. Replay scripts /tmp/horus_h13_clean_replay.py and /tmp/horus_h13_sql_fresh_seeded.py drive the isolated container only. Source hashes and full logs are retained. Do not apply the local seed to hosted databases.

The private ancestry helper resolves actual active college/department/course/section/subsection FK chains and distinguishes resource types even when IDs overlap. Unknown, missing or inactive chains return no result. It is invoker-only, with no client/service execution grants. It does not itself authorize actors. No program/offering ancestry is invented.

Limits: no hosted verification; no fresh-stack Auth/API or Realtime service attached; institutional authority decisions remain unverified. Separate live SDK/Auth compatibility evidence uses the existing isolated Regression API. Whole H13 implementation remains in progress.
