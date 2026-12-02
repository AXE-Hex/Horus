# H13 institutional decision evidence intake

Migration [20261122130400](../../../supabase/migrations/20261122130400_h13_grant_decision_intake.sql) adds an append-only ledger for documentary reports tied to one exact grant proposal. Attachments record a reported outcome, an owned evidence reference, the recorder, server time and the expected revision. The applicant, permission definition author, assessor and supporting source parties cannot record the outcome. The recorder needs a live session and current access scope in the proposal's college. Source, assessment, review and appointment documents cannot be reused as outcome evidence.

A correction creates a new revision under the original recorder. A withdrawal preserves the prior evidence. The recorder can withdraw their own intake after the proposal becomes unavailable. A moved or deactivated recorder loses access. Identical retries return the original revision, while stale revisions and different input under the same operation key fail. A composite foreign key prevents a new revision from changing the recorder, even in a direct privileged insert. The read projection exposes the latest state only to the recorder.

The verification state is constrained to unverified. A reported approval creates no institutional approval or grant. The table has forced RLS and the functions are security invoker with a fixed search path. Anonymous, authenticated and service roles have neither table access nor execution grants. The existing approval register, client API, role mappings and legacy authorization contracts keep their current behavior.

## Verification

- A clean replay of all 79 migrations passed in the dedicated synthetic HorusH13DecisionIntake project. All 39 pgTAP suites passed with 1,434 assertions, including 28 new intake assertions. Schema lint reported no errors.
- Six real two-connection races observed database lock waits. Identical retries returned the same revision. Competing revisions produced SQLSTATE 40001 under read committed and repeatable read. Applicant withdrawal and reviewer revocation rejected waiting attachments with 40001 and persisted no events. Recorder session revocation rejected a waiting attachment with 42501 and persisted no event.
- Nine local REST denial checks passed across anonymous, signed-in synthetic and service credentials. The private schema was unavailable, and the public table and intake mutation were absent. Database ACL checks also verified that all three roles lacked direct access and both execution privileges.
- All 21 institutional decisions remain unverified. The committed synthetic race fixtures have three unverified intake events and zero verified outcomes. The local authorization catalog validator, seven database utility tests, Python compilation and whitespace checks passed.
- Supabase security advisors found no new intake-object finding. The pre-existing profile directory security-definer view and public moddatetime extension remain reported.

Reproduce on a fresh dedicated local project with project ID HorusH13DecisionIntake. Run the SQL suite before inserting race fixtures.

```sh
supabase db reset --local --workdir "$isolated_workdir"
supabase test db --local --workdir "$isolated_workdir"
supabase db lint --local --fail-on error --workdir "$isolated_workdir"
python3 tool/verification/grant_decision_intake_concurrency_test.py --workdir "$isolated_workdir"
```

The migration is additive. No backfill, activation, Flutter changes or hosted rollout were performed. Recovery for the throwaway stack is a clean replay. A future rollout with retained reports needs a reviewed recovery plan and approved backup.

Supabase guidance informed the local replay, REST denial and advisor checks. PostgreSQL guidance informed foreign keys, append-only revisions and lock ordering. Code-security informed live identity, document separation and caller isolation. Institutional signatory verification and the effective issue, suspend, revoke and delegation paths remain open.
