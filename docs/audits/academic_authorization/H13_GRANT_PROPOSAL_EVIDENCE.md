# H13 scoped grant proposal evidence

Migration [20261122130300](../../../supabase/migrations/20261122130300_h13_scoped_grant_proposals.sql) records an immutable private proposal for the applicant’s exact submitted request revision. The request and definition bind the subject, permission, resource and validity window. The foreign key binds the proposal to the independent assessment for that submission. Only a live, same-college applicant with a current recommendation and supporting source can record the proposal. Its technical prerequisite is awaiting institutional approval. The contract issues zero effective grants.

Identical retries return the same receipt. A competing operation key cannot create a second receipt for the same submission. A withdrawn or expired request, superseded definition, revoked assessment designation, invalid scope or unsupported source cannot prepare a proposal. Withdrawal preserves the historical receipt while invalidating its prerequisite. A later institutional decision must evaluate current evidence independently.

The applicant request and its current revision are locked for the write. The reviewer request and reviewer status locks order it against assessment withdrawal and revocation. The applicant’s live session and account are rechecked under row locks. The table uses forced RLS and the invoker functions have no execution grants for anonymous, authenticated or service roles. The existing public RPCs and legacy policies retain their contracts.

## Verification

- Replayed all 78 migrations in the newly created synthetic project HorusGrantProposalRaces. The final clean invocation passed 39 pgTAP suites and 1,406 assertions, including 18 proposal assertions added to the independent review suite. Database lint found no schema errors.
- Six concurrent PostgreSQL scenarios observed real lock waits. Identical retries returned one receipt. Withdrawal won under read committed and repeatable read with SQLSTATE 40001. Proposal-first recording preserved one stale receipt after withdrawal. Waiting proposals persisted zero rows after applicant session deletion (42501) and reviewer revocation under repeatable read (40001).
- Six authenticated and anonymous HTTP boundary checks passed. The public proposal table and RPC were absent, and the private schema was unavailable. Final PostgreSQL ACL checks confirmed that anonymous, authenticated and service roles have neither proposal table access nor creation execution. All 21 authority decisions remain unverified.
- The earlier full-suite run on the previous preview database failed in the S2 fixtures because that database retained synthetic grades from the prior walkthrough. The untouched fresh seed passed both S2 suites. No assertions were changed to accommodate the existing preview data.
- A first attempt to copy schema metadata into a temporary database met platform ownership and scheduler constraints. Verification switched to a fresh Supabase project and required exact SQLSTATE checks rather than matching generic errors.
- The authorization catalog validator, seven database utility tests, Python syntax validation and whitespace checks passed.
- Supabase security advisors found no issue on the new proposal objects. The existing security-definer profile directory view and the moddatetime extension in public remain reported. Their definitions predate this migration.

Reproduce from a fresh dedicated project whose Supabase project ID is HorusGrantProposalRaces.

```sh
supabase db reset --local --workdir "$isolated_workdir"
supabase test db --local --workdir "$isolated_workdir"
supabase db lint --local --fail-on error --workdir "$isolated_workdir"
python3 tool/verification/grant_proposal_concurrency_test.py --workdir "$isolated_workdir"
```

Run the pgTAP suite before the concurrency harness. The harness commits only synthetic fixtures inside its dedicated disposable project so that independent connections can contend on real rows. Matching retry, stale snapshot and revocation checks use exact results and SQLSTATEs. No hosted deployment or recovery drill was performed. The migration is additive and leaves previous records in place. A disposable test run can be recovered by recreating its clean seeded project. Any future rollout with persisted proposals would require an approved backup and a reviewed forward-recovery plan.

The Supabase skill informed the private schema and REST checks. PostgreSQL best practices informed immutable keys and lock ordering. Code-security informed the database privilege, session and exact race assertions review. Formal approval, policy publication, issuance and delegation remain open.
