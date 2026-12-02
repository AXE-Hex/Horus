# HORUS authorization permission catalog

The existing [443-action catalog](../registers/PERMISSION_POLICY_MATRIX_443.csv) supplies candidate academic operations, scoped requirements, ownership, and verification status. The [30-key legacy crosswalk](../registers/LEGACY_PERMISSION_CROSSWALK_30.csv) records proposed mappings, unresolved keys, and cutover gates. A candidate key becomes effective only after operation-specific enforcement and verified approval.

| Enforced key | Owned operation | Scope | Required authority |
| --- | --- | --- | --- |
| `platform.ownership.read_self` | `get_my_platform_ownership` and its My Access decision | Own designation within platform | Live designated System Owner, current enabled policy, and no effective denial |
| `platform.roles.create` | `create_authorization_role` and its My Access form | Platform governance of an inactive definition | Live designated System Owner, current enabled policy, no effective denial, recent TOTP elevation |
| `platform.roles.inherit` | Add a relationship through `set_authorization_role_parent` | Same-domain hierarchy metadata, excluding the owner | Live designated owner, enabled policy, no denial, recent TOTP |
| `platform.roles.remove_inheritance` | Remove a relationship through `set_authorization_role_parent` | Same-domain hierarchy metadata, excluding the owner | Live designated owner, enabled policy, no denial, recent TOTP |
| `platform.ownership.request_transfer` | Request an ownership transfer | Current platform owner and one explicit target | Live owner, recent TOTP, current policy, and no denial |
| `platform.ownership.cancel_transfer` | Cancel a pending transfer | Exact outgoing request in the current ownership revision | Live owner, recent TOTP, current policy, and no denial |
| `platform.ownership.accept_transfer` | Accept a transfer | Exact live incoming request and its target | Live recipient, recent TOTP, valid current owner, no denial |
| `platform.ownership.read_transfers` | Read scoped transfer history | Own outgoing or incoming records | Live current owner or intended recipient with an actionable transfer |

The evaluator rejects unimplemented operations even when a catalog revision uses the corresponding identifier. Platform role definitions are kept separate from the academic proposal register. No new academic capability was registered or activated by these migrations.
