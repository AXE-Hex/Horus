# HORUS — Security Engineering, Supply Chain and Data Governance

> **Status: engineering requirements and proposed verification controls, not proof that a scanner, monitoring service or production protection has already been installed.** Read root `AGENTS.md`, current security policies, and applicable source contracts. Security gates apply to any relevant refactor, feature or release. Do not implement the new academic authorization v1.3 permissions during architecture restructuring.

## Threat modeling and authorization boundaries

Use a lightweight **STRIDE** threat-model worksheet for new or materially changed high-risk flows: Auth/session refresh, academic grades, enrollment, student records, academic permissions, messaging/attachments, uploads, Edge Functions and financial transactions.

For each flow record: assets and sensitivity, trust boundaries (Flutter/web client → PostgREST/RPC/Edge → PostgreSQL/Storage/Realtime), actors, attacker capabilities, threats, affected contracts, safeguards, negative test cases, owner, residual risk and verification evidence. Review impersonation, tampering, repudiation, information disclosure, denial of service, and privilege elevation. Treat the client as untrusted; never equate hidden UI with security.

Map relevant controls to **OWASP ASVS** for API/web/backend and **OWASP MASVS** for actual supported mobile clients. Select and justify applicable requirements and assurance targets; never claim certification based solely on adopting this document. Preserve least privilege, time-limited membership, account isolation, fail-closed guards, audited privileged operations and authority of RLS/RPC/DB constraints.

## CI security and software supply chain

- Audit existing CI first. Add **SAST**, secrets scanning, dependency vulnerability alerts, and license compliance checks in least-privilege, non-destructive workflows where approved. Use the existing provider/tools before proposing another vendor.
- Provide reviewed **SBOM** inventory for release candidates when tooling is available; include direct and transitive dependencies across Dart, TypeScript/Deno, platform native dependencies, and tooling. Track dependency origin, version/pin, known exposure, reachability and resolution.
- Restrict untrusted pull-request workflows, workflow token permissions and secrets access. Pin or control third-party build actions and avoid arbitrary unreviewed execution; preserve reproducible build metadata and appropriate artifact integrity/signing. Signing keys must never enter client assets, source or CI logs.
- Define blocking thresholds and documented exception ownership; do not disable failures, suppress findings or introduce blanket ignores merely to pass CI. Emergency exceptions must be time-bounded, risk accepted by an authorized owner, and independently reviewed.
- Use approved **NIST SSDF** practices as an engineering process reference; security assessment and remediation require evidence, not a tool badge.
- For material externally exposed API changes or pre-release security review, consider **DAST and authorized penetration testing** only against an isolated, explicitly approved test environment with defined scope, rate/impact limits, consent, incident contacts and responsible finding remediation; never launch scans against hosted/production services from a documentation task.

## Secret, configuration and client storage lifecycle

Classify secrets by scope (public client configuration, user token, private application credential, server-only service credential, signing key). Document custody, least privilege, environment separation, rotation triggers, incident revocation and access audit. Never put `service_role`, private keys or admin credentials in Flutter bundles, public configuration, push payloads, source history or artifacts.

For device-resident sensitive state, document the actual platform-supported secure storage mechanism and lifecycle. Use available OS keychain/keystore-equivalent protection only where feasible and warranted; do not promise the same guarantees on Web or desktop. Never persist privileged session tokens, plaintext message bodies, private grades or personally identifying account data in unencrypted arbitrary preferences. Logout/account switch must clear or partition caches, encrypted drafts, notifications, background workers and pending requests by the correct authenticated identity. Backups, screenshots and device-restore implications must be assessed per platform.

## Data governance and privacy lifecycle

Create a data classification and retention matrix for **student academic records, private messages/attachments, audit events, auth/session logs, diagnostics, and backups**. For each category record purpose, data owner, authorized readers, encryption/transport boundary, data minimization, retention basis, deletion or archival policy, backup retention, incident response obligations, and whether a legitimate record-hold/integrity requirement applies.

Do **not** invent retention periods, consent rules, legal obligations or academic record-erasure permissions. Deletion/export/rectification and audit requirements must follow an approved institutional/privacy policy and applicable law; unresolved policy becomes a documented blocker. Ensure subject requests cannot erase records whose retention is legally/institutionally required without authority. Protect student data across analytics, telemetry, cache, search indexing, signed URLs and third-party vendors.

## Abuse prevention and API hardening

Plan and test rate limits, bounded pagination, request-size limits, media type/size validation, replay protection, CSRF/CORS only where appropriate to actual browser flows, retry limits, bot/abuse controls where justified, and detection of enumeration, credential stuffing or bulk data scraping. Use backend-enforced policies, no client-only controls. Record expected error codes, fairness, low-connectivity behavior and false-positive mitigation. Protect expensive search/RPC/storage operations against denial of service.

## Security acceptance evidence

- Reviewed threat model and trust-boundary diagram for material high-risk changes.
- Authorized and denied **RLS/RPC/Storage/Realtime** tests including revoked memberships, role changes, cross-account/tenant transitions and direct API access.
- Versioned API and schema contract tests, authentication/authorization negative tests and anti-enumeration safeguards where relevant.
- Evidence of configured or missing SAST/secret/dependency/license checks, SBOM readiness, signing/CI integrity and remediation ownership.
- Explicit list of data retention, access, recovery and incident policy approvals that **cannot** be inferred from source code.

## Normative references (apply only relevant controls)

- OWASP ASVS: https://asvs.owasp.org/
- OWASP MASVS: https://mas.owasp.org/MASVS/
- NIST SSDF SP 800-218: https://csrc.nist.gov/pubs/sp/800/218/final
- Project-specific root `AGENTS.md`, `SECURITY.md`, database migrations and approval records remain authoritative for local execution.
