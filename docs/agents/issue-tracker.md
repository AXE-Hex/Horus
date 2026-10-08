# Issue tracker: Local Markdown

New skill-generated issues and draft specs for Horus use local Markdown under `.scratch/`. The repository's existing approved contracts, decision packets, blocking decisions, and project documentation under `docs/` remain canonical.

## Conventions

- Use one directory per new effort: `.scratch/<feature-slug>/`.
- Put a new draft spec in `spec.md`.
- Put implementation tickets in `issues/NN-<slug>.md`, numbered from `01`, one ticket per file.
- Start each ticket with a `Status:` line using the role strings in `docs/agents/triage-labels.md`.
- Keep comments and conversation history under a `## Comments` heading.
- When existing Horus docs already specify the contract or decision, link to them; do not duplicate, revise, or supersede them through a generated scratch spec.

## When a skill says “publish to the issue tracker”

Create a file under `.scratch/<feature-slug>/`, creating the directory if needed. Keep approved project documentation in `docs/`.

## When a skill says “fetch the relevant ticket”

Read the referenced local file. The user will normally provide its path or issue number.

## Wayfinding

- Map: `.scratch/<effort>/map.md`.
- Child tickets: `.scratch/<effort>/issues/NN-<slug>.md`, one per question.
- Each child ticket records `Type:` (`research`, `prototype`, `grilling`, or `task`) and `Status:` (`claimed` or `resolved`).
- Record blockers as `Blocked by: NN, NN`. A ticket is unblocked when every referenced ticket is resolved.
- Claim a ticket before work by setting `Status: claimed`; resolve it by adding an `## Answer`, setting `Status: resolved`, and adding a concise decision pointer to the map.
