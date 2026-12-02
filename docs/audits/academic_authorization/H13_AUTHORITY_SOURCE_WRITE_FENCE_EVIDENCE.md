# H13 source revocation and dependent writes

An isolated replay of the previous 79 migrations reproduced a transaction-ordering defect. A repeatable-read transaction opened before an exact source version was revoked and later committed one new grant proposal receipt. A fresh transaction already reported the proposal prerequisite unavailable. The receipt conferred no permission.

[Migration 20261122130500](../../../supabase/migrations/20261122130500_h13_authority_source_write_fence.sql) adds a private revision row for each exact source version. Source restrictions advance that row in the same transaction as the append-only restriction event. Assessments, proposals, and decision attachments lock the row and check the source against the current server time before writing or replaying a receipt. Already committed receipts remain in history. The recorder can still withdraw their own decision attachment after source revocation.

The upgrade on populated synthetic data retained seven source versions, one restriction and one prior proposal receipt. The seven backfilled revision rows reflected that restriction. The migration runs in an explicit transaction because the initial CLI upgrade rejected the table lock outside a transaction.

## Verification

- Fresh replay of all 80 migrations passed. All 39 pgTAP suites passed with 1,443 assertions. Nine new assertions cover per-source revisions, transactional rollback, forced RLS, private ACLs and missing sources.
- Eight real PostgreSQL transaction scenarios passed. Two two-connection tests observed lock waits. A future restriction permitted preparation, and an effective revocation rejected a waiting read-committed writer with SQLSTATE 42501. Six stale repeatable-read snapshots covering new writes and retries across the three operations returned 40001. Fresh attempts returned 42501 and retained the expected receipt counts.
- A real local Supabase Auth sign-in returned HTTP 200. Nine REST checks across anonymous, authenticated synthetic and service callers denied the private schema and found no public table or RPC. Database checks confirmed forced RLS and the absence of direct grants for all three roles.
- First-party schema lint passed for academic_authz, private and public. The unrestricted post-test lint also scanned installed pgTAP internals and reported errors for their transient test objects. The security advisor reported two existing findings for the profile-directory security-definer view and the public moddatetime extension, with zero new findings.
- The authority catalog check, seven database utility tests, Python compilation and whitespace checks passed.

Reproduce using a dedicated fresh local Supabase project with ID HorusH13SourceRestriction. Run pgTAP before the concurrency harness adds synthetic records.

```sh
supabase db reset --local --workdir "$isolated_workdir"
supabase test db --local --workdir "$isolated_workdir"
supabase db lint --local --schema academic_authz,private,public --fail-on error --workdir "$isolated_workdir"
python3 tool/verification/authority_source_fence_concurrency_test.py --workdir "$isolated_workdir"
python3 .github/scripts/check_authorization_catalog.py
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s scripts/database -p 'test_*.py'
```

Supabase and PostgreSQL guidance informed the local replay, isolation-level checks and lock ordering. The code-security skill informed the transaction race tests and private access checks.

All 21 institutional decisions remain unverified. This work issued no effective grants. The local test stack was isolated from the primary database. Flutter and hosted Supabase were outside this change.
