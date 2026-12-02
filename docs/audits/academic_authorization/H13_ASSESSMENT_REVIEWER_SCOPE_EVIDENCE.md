# H13 permission assessment reviewer scope

On the preceding 80-migration baseline, a reviewer began assessing a request while their profile was locked for transfer. PostgreSQL recorded one assessment after the transfer to another college committed. The existing trigger correctly denied a separate test where the reviewer session had been deleted. The confirmed defect was the missing current-college predicate.

[Migration 20261122130600](../../../supabase/migrations/20261122130600_h13_permission_assessment_reviewer_scope.sql) adds a private trigger after existing live-session, reviewer-status and current-request checks. It matches the current reviewer profile to the exact definition college and designated institutional decision, and checks the appointment window using server time after acquiring the profile lock. New receipts use that server time. An identical retry must meet the same checks and returns the original receipt. The upgrade preserved both existing synthetic receipts.

## Verification

- Clean replay of 81 migrations and all 39 pgTAP suites passed with 1,447 assertions. Four new assertions cover former-college retry denial, retained history, eligible retry and function grants.
- Seven concurrent PostgreSQL scenarios observed real lock waits. A committed transfer denied a new assessment in read committed and invalidated a repeatable-read attempt. A transferred reviewer could not replay a receipt. Restoring the approved fixture scope permitted an identical retry and kept one receipt. Session deletion, expiry during a lock wait and designation revocation also denied the pending writes, leaving zero new receipts.
- Local Supabase Auth returned HTTP 200 for a synthetic user. Twelve PostgREST checks across anonymous, authenticated synthetic and service contexts confirmed the private schema was unavailable and no assessment table, assessment RPC or trigger RPC was exposed in the default schema. Direct SQL confirmed forced RLS and zero grants on those objects for all three client roles.
- First-party schema lint, the authorization catalog check, seven Python database utility tests, Python compilation and whitespace checks passed.
- The local security advisor repeated two existing findings for the public profile-directory security-definer view and the public moddatetime extension. It reported zero new findings.

Reproduce using a dedicated synthetic Supabase project with ID HorusH13Assessment and run the pgTAP suite before the concurrency harness inserts its fixtures.

```sh
supabase db reset --local --workdir "$isolated_workdir"
supabase test db --local --workdir "$isolated_workdir"
supabase db lint --local --schema academic_authz,private,public --fail-on error --workdir "$isolated_workdir"
PYTHONDONTWRITEBYTECODE=1 python3 tool/verification/assessment_reviewer_scope_concurrency_test.py --workdir "$isolated_workdir"
python3 .github/scripts/check_authorization_catalog.py
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s scripts/database -p 'test_*.py'
```

The Supabase skill informed local replay and API exposure checks. The PostgreSQL skill informed lock ordering and privilege review. The code-security skill informed real session and account-isolation verification. PostgreSQL documents trigger ordering and isolation behavior. [CREATE TRIGGER](https://www.postgresql.org/docs/current/sql-createtrigger.html) · [Transaction isolation](https://www.postgresql.org/docs/current/transaction-iso.html)

All 21 institutional decisions remain unverified, with zero effective grants issued. Verification used synthetic data on an isolated local stack.


## Downstream proposal and evidence assessor fence (2026-11-23)

Three focused tests reproduced a stale assessor gap. After the recorded assessor transferred colleges, the advisory prerequisite still reported readiness and both a new proposal and new decision evidence could be recorded on that recommendation. These writes were limited to the private provisional workflow.

The prerequisite now checks the assessor's current college, live profile and Auth account. Before a new proposal or evidence attachment, the write fence locks the assessor rows and reevaluates the prerequisite after any wait. Existing receipts remain immutable. The recorder can still withdraw evidence already on file when the assessor becomes ineligible.

- The isolated preflight-free checkout passed 40 SQL suites and 1,535 assertions after the repair. The eight new assertions covered college transfer, an Auth ban, profile deactivation, preserved withdrawal and client ACLs.
- Four observed lock waits exercised proposal versus assessor transfer and attachment versus Auth ban. Read committed returned SQLSTATE `42501`. Repeatable read returned `40001`. Each rejected race wrote zero rows. Run `python3 tool/verification/grant_current_assessor_concurrency_test.py --workdir <synthetic-project>` with project ID `HorusGrantAssessorVerify` and a fresh local database.
- Eighteen real local PostgREST checks confirmed that the proposal, intake and trigger entry points are unavailable through both the `public` API and attempted private schema for anonymous, authenticated and service callers. The Supabase skill informed schema and grant boundaries, PostgreSQL guidance informed row locking, and code-security guidance informed the revalidation after a lock wait.

[Assessor fence migration](../../../supabase/migrations/20261122232857_h13_grant_current_assessor_fence.sql) · [SQL regressions](../../../supabase/tests/h13_independent_source_review.test.sql) · [Concurrency harness](../../../tool/verification/grant_current_assessor_concurrency_test.py)
