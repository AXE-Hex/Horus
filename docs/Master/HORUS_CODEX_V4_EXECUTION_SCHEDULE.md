# HORUS — Dependency-Driven Execution Schedule (V4.0)

> This is a **starter phase schedule**, not a record of completed work or an estimate of dates. Codex must create and update the working schedule in the live repository from the actual file inventory.

## Main goal

Complete repository-wide implementation of all applicable engineering rules for all 11 approved technology groups AND all 24 architecture contracts (including all five SOLID checks) with evidence for each first-party source file and mandatory DOCS rule. Preserve current features, private data and all uncommitted work. Do not implement new academic authorization or change alpha release metadata.

## Wave schedule

| Wave | Technology / workstream | Seed tasks | Prerequisite waves | Evidence / exit condition |
|---|---|---:|---|---|
| W00 | META: Protect worktree and establish baseline | 5 | — | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W01 | META: Extract canonical DOCS requirements | 5 | W00 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W02 | META: Build complete first-party file inventory | 5 | W01 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W03 | CROSS: Establish ownership and architecture baseline | 6 | W02 | Feature map, current source contracts and ownership verified |
| W03A | ARCH: Inventory 24+5 principle applicability in EVERY module | 29 | W03 | Architecture matrix initialized from real source; module-specific child tasks created |
| W04 | T01: Flutter/Dart source modernization | 6 | W03 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W05 | T06: Dependency Injection and Clean Architecture | 6 | W04,W03A | DI and dependency-direction interfaces verified |
| W05A | ARCH: Implement A01–A24 and all five SOLID children | 58 | W05,W03A | Apply actual corrections across every applicable module, with independent evidence |
| W06 | T02: Riverpod 3 state management | 8 | W05 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W07 | T03: GoRouter routing and navigation | 6 | W06 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W08 | T04: Slang localization | 6 | W07 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W09 | T05: Material 3 design system | 6 | W08 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W10 | T07: Supabase Auth and identity isolation | 6 | W09 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W11 | T08: PostgREST/RPC/Edge Functions | 7 | W10 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W12 | T09: PostgreSQL/RLS | 7 | W11 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W13 | T10: Supabase Storage | 6 | W12 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W14 | T11: Supabase Realtime | 5 | W13 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W15 | CROSS: Cross-cutting architecture/security/reliability | 7 | W14 (and the relevant technical prerequisite gates) | Cross-cutting security/reliability/observability verified |
| W15A | ARCH: Independent cross-module principle closure for A01–A24 and SOLID | 29 | W05A,W06–W15 | No unchecked applicable architecture entries; documented blockers and failures |
| W16 | VERIFY: Final regression and platform verification | 8 | W15A | All applicable tasks verified or explicitly blocked, module/rule matrices updated |
| W17 | META: Final audit/acceptance/readiness verdict | 6 | W16 (and the relevant technical prerequisite gates) | All applicable tasks verified or explicitly blocked, module/rule matrices updated |

## Operational rules

1. Create the working task backlog and this schedule before new source edits, after protecting the working tree.
2. Expand the catalog into per-module/per-violation tasks from the actual checkout; never fabricate paths.
3. Work in small source-change batches with baseline tests, code change, focused verification, and proof.
4. Mark tasks VERIFIED_DONE only with current-run evidence; blocked and pending counts remain visible.
5. Stop at the boundary of new authorization work and product features.
6. This schedule contains no fixed time estimate. Do not invent deadlines or promise work outside a current authorized session.

## Seed catalog totals

| Measure | Count |
|---|---:|
| Planned waves | 21 |
| Seed task rows | 227 (111 original + 116 new architectural tasks) |
| Real source files reviewed | 0 (not yet inspected by this generated plan) |
| Actual tasks completed | 0 (starter catalog) |
| Files requiring updates | Unknown until live audit |


## 24 Architecture Principles — Detailed Execution Grid

Each of these is a separate **MUST-ASSESS** item. `MUST-ASSESS` does not mean blindly create classes; it means inspect, implement when a real mandatory violation is found, test and document evidence.

| ID | Principle | Primary implementation wave | Per-principle traceability |
|---|---|---|---|
| `A01` | Clean Architecture | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A02` | Feature-Based Architecture | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A03` | Modular Architecture | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A04` | SOLID (parent) | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A05` | DRY | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A06` | KISS | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A07` | YAGNI | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A08` | Separation of Concerns | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A09` | DDD Lite | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A10` | Repository Pattern | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A11` | Dependency Injection | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A12` | Dependency Inversion | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A13` | Typed Models / DTOs / Mappers | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A14` | Immutable State | `W06` | Inspect → Correct → Test → Cross-module Gate |
| `A15` | Single Source of Truth | `W06` | Inspect → Correct → Test → Cross-module Gate |
| `A16` | Clean Code / Maintainability | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A17` | Reusable Components | `W09` | Inspect → Correct → Test → Cross-module Gate |
| `A18` | Design System Architecture | `W09` | Inspect → Correct → Test → Cross-module Gate |
| `A19` | Error Handling Architecture | `W05A` | Inspect → Correct → Test → Cross-module Gate |
| `A20` | Testing Architecture | `W16` | Inspect → Correct → Test → Cross-module Gate |
| `A21` | Security by Design | `W15` | Inspect → Correct → Test → Cross-module Gate |
| `A22` | Reliability & Resilience | `W15` | Inspect → Correct → Test → Cross-module Gate |
| `A23` | Performance Engineering | `W15` | Inspect → Correct → Test → Cross-module Gate |
| `A24` | Maintainability & Scalability | `W15A` | Inspect → Correct → Test → Cross-module Gate |

### SOLID child obligations (in addition to A04 parent)

| ID | Principle | Explicit proof |
|---|---|---|
| `A04-SRP` | Single Responsibility Principle | Unit tests for extracted responsibilities, widget behavior parity and no new cross-layer dependency. |
| `A04-OCP` | Open/Closed Principle | Add representative variation without changing stable policy, contract backward-compatibility tests. |
| `A04-LSP` | Liskov Substitution Principle | Run same contract suite against fake and concrete adapters, null/denied/timeout edge cases. |
| `A04-ISP` | Interface Segregation Principle | Compile against narrow fakes; test provider consumers and unchanged integrations. |
| `A04-DIP` | Dependency Inversion Principle | Import-rule checks, fake adapter unit tests, concrete integration tests. |

## Mandatory execution order and stop gates

1. The 111 existing V3 starter tasks and existing real verified work must be **reconciled**, not erased. New architecture tasks default PLANNED, except evidence-backed actual work recovered from the checked-out repository.
2. `W03A`: enumerate A01..A24 and A04 children × actual modules/files; register applicability evidence.
3. `W05A`: source-level fixes and tests for all applicable architecture dimensions; cross-cutting principles continue at natural technology waves.
4. `W15A`: independent second pass; no unchecked applicable principle or file can be certified.
5. `W16`: run fresh unit/widget/integration/SQL/denial/accessibility/platform gates only after the required architecture work.
6. `W17`: issue VERIFIED / PARTIAL / BLOCKED, never call blocked items verified.
7. If automatic approval review is unavailable, save the checkpoint and exact blocked operation; never bypass that review or claim execution happened. No artificial deadlines.

**This is a source-code implementation task, not a product feature task.** New Academic Authorization v1.3.1 remains excluded, as do unfinished media tools and unrelated feature tasks.
