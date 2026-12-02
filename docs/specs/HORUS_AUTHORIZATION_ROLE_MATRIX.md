# HORUS authorization role matrix

| Principal | Verified new platform capabilities |
| --- | --- |
| Anonymous caller | None |
| Authenticated account with an academic or technical title | None from its title alone |
| Designated `system_owner` with a live session | Own platform designation |
| Designated `system_owner` with a fresh verified TOTP session | Own platform designation, creation of inactive definitions, and scoped role-graph configuration |
| Designated owner with an applicable denial | The denied operation is unavailable |
| Suspended, banned or expired owner session | Protected operations are unavailable |

New text role codes can be declared inside each domain without a database enum edit or a Flutter release. A declaration alone grants nothing. Existing academic roles remain under their current authoritative contracts while exact replacements are verified.

See the [H13 role workflow matrix](../audits/academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) and [resource-local role proposals](../registers/HORUS_RESOURCE_LOCAL_ROLES_48_CANDIDATES.csv) for academic scope and evidence.
