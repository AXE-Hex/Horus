# Domain Docs

These notes configure the engineering skills for Horus. They are subordinate to the root `AGENTS.md` and canonical Horus specifications.

## Before exploring

- Read the root `AGENTS.md` and inspect the current repository state.
- Identify the relevant product domain and read its canonical contracts, decision packets, and latest reports under `docs/`.
- For S1, S2, or S3 work, follow the phase boundaries and canonical documents named in `AGENTS.md`.
- Treat `docs/CURRENT_PROJECT_HANDOFF.md` as a navigation aid; verify current contracts and status in their canonical source documents.

## Existing documentation convention

Horus is a single-context Flutter application. Project documentation and canonical contracts live under `docs/`. The repository currently has no root `GLOSSARY.md`, `GLOSSARY-MAP.md`, or `docs/adr/`; their absence is intentional for this setup and is not a reason to create them.

Use terminology and decisions already established in Horus's canonical docs. Do not create a parallel glossary, ADR system, architecture, or governance contract. If a future task establishes a real need for another domain reference, first present a scoped proposal consistent with `AGENTS.md` and the existing `docs/` convention for user review.
