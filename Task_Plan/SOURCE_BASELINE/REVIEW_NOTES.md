# HORUS — 37-Phase Roadmap Review Notes

## Source and scope

- Input: `te.zip` → `planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md` (historical task register), plus its `GOALS_CURRENT_SCOPE_AND_PHASE_ALIGNMENT.md`, `EXECUTION_SCHEDULE.md` and `TASK_SUMMARY.json` context.
- This package contains a **proposed copy** of the existing canonical roadmap, not a mutation of the user's live HORUS repository.
- The supplied roadmap has **37 phases, 173 feature packages, 35 categories, and 2,368 atomic tasks**. The number 37 refers to phases, not 37 tasks.

## Applied edits (within the reviewed copy)

1. Made the roadmap title and opening scope explicit: 37 phases and 2,368 tasks.
2. Added the seven existing strategic targets to the canonical roadmap as a goal-to-phase map (G01–G07), with their success boundaries and governance caveats.
3. Reconciled the top overview counters **to the task rows already present**. Supplied overview: 1 verified, 12 partial, 2,329 unverified, 26 blocked. Included records: **9 verified, 5 partial, 2,328 unverified, 26 blocked**.
4. Clarified status definitions and that a status recount does not independently verify any test or implementation claim.
5. Clarified the generic cleanup instruction: explicit user deletion overrides the default archival preference; unrelated historical progress logs and task records remain untouched.
6. Documented that future platform-wide privileged administration is outside present implementation scope, retaining legacy IDs for traceability.

## Preserved exactly

- All **2,368 atomic task IDs, task descriptions, statuses, checkboxes, priorities, evidence lines and task dependencies**.
- All 173 feature index entries, all 37 phase table entries and their existing progress/evidence cells.
- The existing dated execution notes and evidence references. Nothing is retrospectively marked completed.

## Automated document checks

- Unique atomic IDs: **2,368 / 2,368**.
- Phase coverage: **37 / 37**.
- Feature index: **173 / 173 unique**.
- Phase table totals exactly match atomic row counts.
- Checked task boxes agree with `VERIFIED DONE` labels.
- Atomic status counts sum to **2,368**.

## Open issues before applying in a real repository

- The archive is a point-in-time documentation snapshot. Live source, current code, migrations, test results, and actual hosted permissions were **not** inspected.
- Existing phase entry gates include generic predecessor/approval text; replace with verified, specific dependencies only after source and institutional decisions are available, rather than inventing gates.
- Some linked audit/evidence files are not included in this uploaded archive. Their contents and continued paths must be checked in the actual checkout before changing task statuses.
- Historical decision IDs 001–271 lack full verified verbatim records in the supplied context; the one-to-one decision-to-task mapping remains incomplete.
- Existing university policy conflicts and approval-gated scope are preserved, not decided or unblocked by this document cleanup.
- Historical snapshot files (`TASK_REGISTER.csv`, `TASK_SUMMARY.json`, `EXECUTION_SCHEDULE.md`) are deliberately **not** rewritten; the canonical Markdown is the only live status source.

## Deployment instructions

Compare the reviewed `planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md` against the **current** repository file before replacing anything. If that file has newer IDs, decisions or evidence than the provided archive, merge conservatively and recalculate counts; do **not** overwrite newer live progress. No git commit, push, deployment, destructive action, or Supabase mutation was performed here.
