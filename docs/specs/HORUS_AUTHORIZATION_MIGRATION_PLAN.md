# HORUS authorization migration plan

The initial comparison found private branch revision `cb7f3c35012d21580c9969f058cbf219598548b8`, 76 Git-tracked migrations, and 117 migration files in the local checkout before this batch. Hosted HORUS had 75 recorded migrations, 22 legacy role definitions, 30 legacy permissions, and 10 private H13 tables. Exact dependency reconciliation remains required before rollout.

The foundational migrations add private domains and ownership, versioned decisions, and the step-up role creation command. They do not backfill assignments or rewrite old migration history. All verification used synthetic local data. Hosted inspection was read-only.

Next, bind role assignments to trusted tenants, resources, and explicit verified authority. Migrate each protected operation and its Flutter consumer together, compare allow and deny outcomes, and carry forward only confirmed grants. Maintain the [decision register](../registers/AUTHORITY_DECISION_REGISTER.csv) as the source of academic approvals.

Cutover requires proven enforcement across all clients and resources, tested revocation, a recovery baseline, and a reconciliation of each remaining legacy consumer. Remove legacy contracts only after comparison and dependency verification. A live owner designation requires the owner's explicit operator-approved subject and provisioning reference.


## Hosted prerequisite check on 2026-12-01

Read-only HORUS checks found 75 hosted migration records and 127 local migration files. Two version-and-name pairs match exactly. Other identifiers still require a schema equivalence check before they can be classified as applied or pending.

The hosted database has `academic_authz.require_live_request_actor()`. It lacks `academic_authz.resolve_academic_term_scope(text,uuid,uuid)`, which the trusted academic scope resolver requires. The local source for that contract is `20261110220935_h13_canonical_registration_term_scope.sql`. Hosted platform ownership, the transfer workspace, and the hierarchy options endpoint are also absent. Keep the authorization batch local until the prerequisite sequence has been reconciled and rehearsed against the hosted schema baseline.

A separate read-only check found that the hosted database also lacks the private permission-request tables, versioned definition table, and applicant projection required by the new request summary. The local prerequisites are `20261111075844_h13_versioned_permission_definitions.sql` and `20261111080046_h13_permission_request_draft_lifecycle.sql`. Reconcile their dependencies before rehearsing the new history and withdrawal endpoints.
