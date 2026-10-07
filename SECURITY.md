# Security Policy

Horus is proprietary, closed-source software maintained under GT and developed and led by Axe.

Security reports are treated as confidential project information. Do not disclose suspected vulnerabilities, exploit details, credentials, tokens, private data, or security-sensitive implementation details in public issues, pull requests, discussions, screenshots, or other public channels.

## Supported Scope

Security fixes are prioritized for:

- the current `main` branch;
- the latest tagged Horus release, when a tagged release exists;
- the current Supabase schema, migrations, RLS/RBAC policies, storage policies, and RPC boundaries;
- the current Flutter client and supported build/release tooling.

Older commits, archived documentation, superseded builds, and unofficial forks are not guaranteed to receive security updates.

## Reporting a Vulnerability

If you discover a potential security issue:

1. Do **not** open a public GitHub issue.
2. Do **not** publish proof-of-concept exploit code or sensitive reproduction data.
3. Contact the project owner through an authorized private channel available to you.
4. Include only the information needed to reproduce and assess the issue safely.

A useful report should include:

- a concise description of the vulnerability;
- affected component, route, table, policy, storage bucket, RPC, workflow, or platform;
- reproduction steps;
- expected behavior versus observed behavior;
- security impact;
- relevant logs or screenshots with secrets and personal data removed;
- suggested remediation, if known.

## Sensitive Data

Never include any of the following in a report unless an explicitly authorized secure channel requires it:

- Supabase `service_role` or secret keys;
- database passwords;
- signing keys or keystores;
- access or refresh tokens;
- private user data;
- production credentials;
- payment provider secrets;
- GitHub secrets;
- private environment files.

Client-side publishable/anon configuration is not treated as a privileged server secret, but access to backend data must still be enforced through RLS, RBAC, storage policies, and trusted server-side boundaries.

## Security Model

Horus follows these security principles:

- backend-authoritative access control;
- least privilege;
- canonical RBAC;
- PostgreSQL Row Level Security;
- scoped RPCs for privileged operations;
- explicit storage access contracts;
- no `service_role` credentials in Flutter clients;
- reproducible CI validation;
- dependency and vulnerability scanning;
- secret scanning;
- forward-only database migration discipline where applicable.

Client-side UI visibility is not considered authorization.

## Coordinated Remediation

Security issues should be investigated privately before disclosure. Fixes may include:

- application code changes;
- RLS/RBAC policy changes;
- database migrations;
- storage policy changes;
- dependency upgrades;
- workflow or build hardening;
- credential rotation where exposure is confirmed.

No remediation should weaken authorization, disable security checks, or introduce undocumented bypasses solely to make a failing workflow pass.

## Disclosure

Do not publicly disclose a vulnerability before the project owner has had a reasonable opportunity to investigate and remediate it.

Public disclosure, if any, is determined by the project owner and must not expose credentials, private data, or operational details that would create additional risk.

## Ownership

Horus is proprietary software.

**Developed and led by Axe under GT.**

All rights and usage restrictions remain governed by the repository's `LICENSE`.
