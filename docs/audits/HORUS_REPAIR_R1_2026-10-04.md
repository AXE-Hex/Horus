# Horus Repair R1 — Blocking S2 Authorization

## Result and scope

**COMPLETE: HA-01 CLOSED, HA-02 CLOSED, HA-04 CLOSED.** This is a local-only authorization repair, not a new S2 phase. The original [recent-change audit](HORUS_RECENT_CHANGE_AUDIT_2026-10-04.md) remains unchanged as historical evidence.

- Branch: `feat/s1-student-registration`.
- HEAD before: `a60f5c31c19c86e7f7c1a845feab8bcce0ac21d8`.
- Owning domain: Courses → existing Course Workspace grading backend; shared canonical RBAC infrastructure.
- Impact: **LEVEL 4**, migration/RPC/security.
- Architecture/UI/Design System: no application source, routes, visual tokens or localization changed. No parallel RBAC rule set, shell or S2 feature introduced.
- S1 business semantics unchanged. S2-3 not started. HA-03/05/06 and S2D-06 remain unresolved.
- Production accessed: **NO**. Push: **NO**.

## Read order and repair approach

Read AGENTS first, then the original audit and canonical S2 specification, security plan, mark-entry contract and security report. Existing migrations and neighboring pgTAP suites supplied schema/API conventions. No glossary/ADR governance was created.

Applied diagnosing-bugs and TDD at the public RPC seams explicitly requested by the user: authenticated component creation, retained grant/revoke, and canonical set-grants. Real PostgreSQL/migrations/RBAC/assignment fixtures were used, with no internal authorization mocks. The user explicitly required failures for all three target findings before any fix; that requirement took priority over TDD's default one-test-at-a-time ordering.

The minimized shared fixture has two Course/Term contexts, two legitimately assigned Professors and one assigned TA. Privileged SQL prepares role/assignment/workflow scenarios; the operations being asserted run under `SET LOCAL ROLE authenticated` with a synthetic actor identity. The entire test transaction rolls back. Workflow fixtures do not invoke or implement the deferred Dean publication API.

Ranked diagnostic predictions:

1. If missing recognized-role validation causes HA-01, sharing the unchanged canonical RBAC predicate will deny the unknown role while retaining valid actor access.
2. If retained RPCs use a weaker explicit-Lead-ID check, replacing that check with the existing assigned-Lead predicate will deny removed/reassigned Leads while retaining current Lead behavior.
3. If revoke omits editability, a pre-mutation DRAFT/RETURNED guard will reject Submitted/Published, including idempotent requests, while retaining editable-state revoke behavior.

The red/green public-interface results below confirm all three. No production instrumentation was needed. Early test-harness savepoint bookkeeping was corrected before implementation; the clean pre-fix run below had no TAP parse errors.

## HA-01 before / after

**Before:** canonical `get_my_role()` returned NULL and `has_permission('grades.manage')` returned false after the Professor role definition became unrecognized, but authenticated `create_s2_grade_component` and retained grant succeeded.

**After:** one internal evaluator, `private.has_permission_for_user(uuid,text)`, owns the existing canonical permission query. Both `public.has_permission(text)` and the existing S2 arbitrary-user permission interface delegate to it. The query retains recognized `public.user_role` codes, active role definitions, actual role-permission membership, grant start/expiry and active/non-banned/non-deleted profiles. `get_my_role()` is unchanged.

An arbitrary-user evaluator is required because S2 validates designated Leads and granted TAs, not just the caller. It is private and client execution is revoked. Its two callers preserve existing signatures; it does not expose arbitrary-user authorization queries as a client API.

Authenticated tests prove recognized assigned Lead success, unknown-role denial (`42501`), recognized actor without `grades.manage` denial and wrong academic context denial. Existing canonical RBAC/account-state regressions also pass.

**Status: CLOSED.**

## HA-02 before / after

**Before:** the explicit Lead identity retained `grant_s2_ta_component` authority after its Course/Term teaching assignment was removed. The stronger S2-2 predicate would deny the same actor.

**After:** retained grant uses the existing `private.s2_is_grade_lead(context,actor)` predicate, as canonical set-grants already does. It requires authenticated active identity, recognized canonical `grades.manage`, current explicit context Lead and actual assignment to that exact Course/Term. Existing current-structure, editable-state and legitimate TA assignment validation remains in place. Public signature and additive grant behavior remain intact; it is not replaced with set-grants' whole-roster semantics.

Tests prove current assigned Lead success; removed-assignment, reassigned previous Lead, another-context Lead, assigned non-Lead Professor and TA denial. The removed-assignment test explicitly removes an old active grant before requesting a new grant, so a uniqueness error cannot masquerade as authorization denial. Canonical set-grants denies the removed Lead too.

**Status: CLOSED.**

## HA-04 before / after

**Before:** retained revoke returned true for a SUBMITTED context. It also accepted a removed assignment and could return an idempotent false without enforcing current assignment/editability.

**After:** revoke uses the same assigned-Lead predicate and rejects any state outside DRAFT/RETURNED before mutation or idempotent return. It acquires the context lock before the grant-row lock, matching canonical set-grants order and avoiding inverse context/grant locking between those interfaces. It still records revoked actor/time and returns true for first authorized revoke, false for an already revoked grant while editable.

Tests prove DRAFT/RETURNED success, authorized repeat-revoke behavior, SUBMITTED/PUBLISHED denial (`55000`), and removed/reassigned Lead and TA denial (`42501`). Context fixtures alone are advanced for these state tests; no historical marks/results are modified by the repair migration.

**Status: CLOSED.**

## Migration and rollout

New forward-only migration:

[`20261004043811_s2_r1_canonical_grading_authorization.sql`](../../supabase/migrations/20261004043811_s2_r1_canonical_grading_authorization.sql)

Created using the installed CLI's `supabase migration new` command. No committed migration was edited. It adds one private canonical evaluator and replaces only the existing public permission wrapper, private S2 permission wrapper and retained grant/revoke routines. No table/constraint/policy/data migration, historical record rewrite or permission-catalog grant is added.

Security-definer functions use fixed empty `search_path` and schema-qualified references. Public compatible functions retain authenticated execution and deny anon/PUBLIC. The private evaluator and S2 wrapper deny client execution. Local catalog verification reports all **17 S2 tables ENABLE+FORCE RLS**, and authenticated/anon cannot execute the new private evaluator. The migration does not alter direct client table writes.

Deployment is **not performed**. Apply the forward migration through a separately authorized deployment procedure. Historical disallowed grants are not automatically deleted or rewritten; this repair closes future authorization paths and preserves history. Any remediation of previously granted access requires a separately reviewed data task.

## New regression coverage

[`s2_r1_authorization_repair.test.sql`](../../supabase/tests/s2_r1_authorization_repair.test.sql): **22 assertions**.

| # | Scenario | Expected / final result |
|---:|---|---|
| 1 | Recognized assigned Lead creates component | ALLOWED |
| 2–3 | Unknown role's canonical role and grade permission | NULL / false |
| 4–5 | Unknown role component creation / retained grant | DENIED `42501` |
| 6 | Recognized role without grade capability creates component | DENIED `42501` |
| 7 | Grade capability with wrong academic context | DENIED `42501` |
| 8 | Current assigned Lead retained grant | ALLOWED |
| 9–10 | Removed Lead retained grant / canonical set-grants | DENIED `42501` |
| 11 | Removed Lead revoke, even already revoked | DENIED `42501` |
| 12–13 | Previous Lead after reassignment grant / revoke | DENIED `42501` |
| 14 | Lead of another context grants | DENIED `42501` |
| 15 | Assigned non-Lead Professor grants | DENIED `42501` |
| 16–17 | TA grants / revokes | DENIED `42501` |
| 18–19 | Current assigned Lead DRAFT revoke / repeat | true / false |
| 20 | Current assigned Lead RETURNED revoke | true |
| 21–22 | SUBMITTED / PUBLISHED retained revoke | DENIED `55000` |

### Before implementation: clean red run

```text
supabase test db supabase/tests/s2_r1_authorization_repair.test.sql --local
Failed tests: 4-5, 9, 11, 21-22
caught: no exception
wanted: 42501 (4,5,9,11), 55000 (21,22)
Files=1, Tests=22, Failed=6
Result: FAIL
```

This drives the actual reported defects through client-callable interfaces. It is not a source-string assertion or a private-helper mock. All six previously failing assertions pass after migration replay. Fixtures restore scenario state without rolling back pgTAP's bookkeeping; final rollback isolates the whole file.

## Authorization matrix after R1

| Actor / workflow | Retained grant | Canonical set-grants | Retained revoke |
|---|---|---|---|
| Current active recognized assigned Lead, `grades.manage`, DRAFT | ALLOWED | ALLOWED | ALLOWED |
| Same actor, RETURNED | ALLOWED | ALLOWED | ALLOWED; focused R1 revoke test |
| Same actor, SUBMITTED / PUBLISHED | DENIED | DENIED | DENIED `55000` |
| Unknown/unrecognized role despite stored permission links | DENIED | DENIED | DENIED |
| Recognized role without `grades.manage` | DENIED | DENIED | DENIED |
| Lead teaching assignment removed | DENIED | DENIED | DENIED |
| Explicit Lead reassigned to another authorized Professor | Previous Lead DENIED | Previous Lead DENIED | Previous Lead DENIED |
| Lead of another context / assigned non-Lead Professor | DENIED | DENIED | DENIED |
| TA / student / Parent / unrelated actor | DENIED | DENIED | DENIED |
| Anonymous role / missing authenticated identity | DENIED | DENIED | DENIED |

ALLOWED still requires matching current component/structure and legitimate Course/Term TA assignment. This matrix combines source checks, new R1 cases and existing real S2 regression coverage; it does not claim a new dedicated test for every cell. A grant permits only the established component scope, not grade-structure/ABS/Submit/Dean authority.

## Full validation results

All commands ran in a temporary copy of the **current worktree** with `.env` and `.git` excluded. Local Supabase project `HorusRepairR1` used separate 593xx ports; the existing user's local stack was preserved. No project linkage, remote database operation or runtime against default remote configuration occurred.

| Check | Result |
|---|---|
| Fresh `supabase db reset --local`, complete migration replay + synthetic seed | PASS |
| Focused R1 pgTAP after replay | **22/22 PASS** |
| `supabase db lint --local --fail-on warning` | PASS |
| Complete `supabase test db --local` | **501/501 PASS, 12 files** |
| S1 `s1_registration.test.sql` | PASS within full suite |
| S2-1 `s2_1_grading_foundation.test.sql` | PASS within full suite |
| S2-2 `s2_2_grade_entry.test.sql` | PASS within full suite |
| Canonical RBAC/RLS/storage/account hardening suites | PASS within full suite |
| `dart format --output=none --set-exit-if-changed .` | PASS, 297 files / 0 changed |
| `dart analyze` | PASS, no issues |
| `dart run custom_lint` | PASS, no issues |
| `flutter test` | **226/226 PASS**; 58 hidden harness entries excluded |
| `git diff --check` / staged patch whitespace | PASS |
| Public/private function privilege catalog and S2 FORCE-RLS flags | PASS |
| Platform builds | NOT RUN: no Flutter application source changed; user explicitly does not require builds in this case |
| Device runtime / real assistive technology | NOT RUN; SQL authorization is tested on real local DB, not a device claim |

The separate S1 last-seat concurrency script was not used as this task's regression gate; its existing HA-16 cleanup defect remains unresolved. The required S1 pgTAP suite passes. The unrelated role-route CI verifier HA-29 also remains unresolved. No passing claim is made for either defect.

## Guard passes

### Standards

Independent Standards reviewer found **0 documented-standard or actionable smell findings**. Shared private evaluation has two present callers; wrappers preserve compatible APIs. Forward migration, existing fixed-search-path conventions, authenticated public-RPC testing and rollback isolation conform to AGENTS. Revoke uses canonical context-before-grant locking.

### Spec

Independent Spec reviewer found **0 findings**: all three target behaviors implemented, current valid Lead behavior preserved, no missing authorization condition or scope expansion. No table/history/S1/later-phase change identified. Review fixed point is HEAD before above; WIP staged diff supplied new files before commits, since the three-dot committed diff was then empty.

**code-review:** Standards 0, Spec 0; neither axis has an outstanding issue.

**clean-code-guard: clean.** No new dependency, speculative abstraction, swallowed exception, fake success or duplicate effective-permission rule. Existing cohesive grant transaction is retained except its authority predicate; compatibility signatures require command return values and are not redefined for generic CQS preferences.

**test-guard: clean.** Real infrastructure and public behavior; independently specified SQLSTATEs; incident-linked names; no weakened/deleted existing tests or internal mocks. Trusted fixture mutations are setup, not user authorization proof.

**docs-guard:** R1 claims, function signatures, paths, links, counts and command results verified against source and local evidence. Current S2 security reports receive dated R1 addenda; historical findings/counts are retained. Those addenda do not certify unrelated open invariants.

## Remaining findings and boundaries

R1 closes only **HA-01, HA-02 and HA-04**. All other original audit IDs remain outside this repair:

- **HA-03:** Submitted attempt/result membership and enrollment capture coordination; next technical blocker.
- **HA-05 / HA-06:** Enrollment eligibility and mandatory-final semantics need business decisions. No decision or enforcement change here.
- **HA-07 / HA-11 / HA-15:** Grades lifecycle, mutation test seams and responsive/accessibility certification.
- **HA-12:** Broader database concurrency/state/history coverage; R1 fills the specific retained authorization gaps only.
- **HA-16 / HA-29:** S1 concurrency cleanup and CI nested-route verifier.
- **HA-18:** Retained account-derived Feed cache/privacy debt.
- **HA-08/09/10/13/14/17/19/20/21/22/23:** State/cursor/domain/source/docs/form/test/local-artifact debt. HA-17 is narrowed by R1 addenda but is not globally closed.
- **HA-24–28:** Decision gates and information/runtime/toolchain limitations remain applicable.

Documentation observation retained separately: policy configuration metadata is readable to active profiles under existing policy predicates, including Parent/Guest profiles; blanket old “no S2 academic data” wording must not be interpreted as denial of all policy metadata. R1 does not change those reads or student-grade access. This is part of the outstanding security-documentation scope (HA-17), not a new permission grant or an R1 repair.

**S2D-06 remains PENDING.** S2-3/4 are not authorized by completing R1. Safe to resume new feature work: **NO** until remaining blockers/decisions are handled. Next authorized planning target: **Repair R2 — HA-03 + business decisions for HA-05 / HA-06.**

## Git discipline and commits

Only the R1 migration, new regression file, this repair report and dated addenda to the two S2 security reports belong to this change. The original audit remains untracked and unchanged; all existing AGENTS, provider-generator, decision-ledger and unrelated assets/notes/docs patches are preserved and excluded from staging/commits.

Focused commit subjects:

1. `fix(s2): unify grading authorization semantics`
2. `test(s2): cover retained grading authorization paths`
3. `docs(audit): record authorization repair evidence`

Final commit hashes and HEAD after are supplied with the completion response. No push or deployment is performed.
