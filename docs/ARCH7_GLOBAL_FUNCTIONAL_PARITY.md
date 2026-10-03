# ARCH-7 Global Functional Parity

This ledger reconciles all original UI-A0C meaningful actions. A final state describes the current behavior and architecture ownership; it does not claim runtime end-to-end verification. Source paths, permissions, and action-level evidence are in docs/evidence/arch7/final_action_status.json.

**Actions: 274/274. Unknown/unmapped: 0.**

| Final state | Count |
|---|---:|
| MIGRATED | 219 |
| MERGED | 19 |
| DOCUMENTED_EXISTING_DEBT | 17 |
| REMOVE_PRODUCT_DECISION | 6 |
| BLOCKED_BY_BACKEND | 13 |

## Dashboard action handling

- Working student dashboard shortcuts now resolve in University, Courses, or Profile / More. Dashboard-only local grouping/toggle callbacks are retired with the screen after their destination lists became domain roots.
- Management routes keep their original route and backend permission/scope; new canonical entry is from University Operations or Course Workspace.
- The former Professor Chat path uses shared Messages infrastructure. The Forums screen remains read-only existing debt.
- Empty urgent-news and View All callbacks are product-decision removals. Existing course announcements remain in Course Workspace Posts.
- Course groups and TAs remain reachable through the workspace but preserve the documented profile-wide scope limitation. Shared file metadata remains in Materials; file open/download is still unsupported.

## Non-working action policy

Every original UI-A1 non-working action keeps its source classification and one final disposition: backend-missing actions are BLOCKED_BY_BACKEND, no-ops remain DOCUMENTED_EXISTING_DEBT unless specifically retired as a dashboard-only product decision, and broken source remains documented/blocked. No empty callback is described as implemented.
