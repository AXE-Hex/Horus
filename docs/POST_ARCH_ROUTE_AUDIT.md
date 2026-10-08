# POST-ARCH Route Audit

## Result

The ARCH-1 route-domain map contains 64 records: 59 original screen-route records plus shell roots/aliases and nested workspace entries. The current route files contain 63 `GoRoute` declarations. All 59 original screens remain reconciled in ARCH-7 evidence. No broad path rename or database/backend route behavior was performed.

| Classification | Count | Basis |
|---|---:|---|
| CANONICAL | 28 | `KEEP_PATH`, new primary roots, and ARCH-5 nested routes |
| LEGACY_COMPATIBILITY | 5 | Existing feature paths planned to merge while preserving current entry behavior |
| REDIRECT_ONLY | 4 | `/dashboard`, `/professor-dashboard`, `/control`, `/home` |
| TEMPORARY | 27 | Existing paths planned for later nesting; retained to protect route and payload contracts |
| DEAD | 0 | No active route was proven safe to remove in this pass |
| Payload-dependent records | 11 | Existing route-extra contract; counted as a separate property, not another exclusive classification |

The redirect paths remain guarded. Their targets are University, Courses, University, and Feed respectively. Route guards and target-domain admission remain unchanged. The redirect risk is an old external/bookmarked URL losing its old screen-specific contents; retaining the redirects avoids a broken link and does not render a dashboard.

The payload-dependent routes remain compatible, including profile, college, staff, group/TA, and professor-chat contexts. Missing payload continues through existing route recovery behavior. `/forums` and other mapped compatibility details remain because they still have real or intentionally retained product behavior.

Machine-readable route-to-domain evidence is in `docs/evidence/post_arch/route_audit.json`. It is derived from `docs/evidence/arch1/route_domain_map.json`; no route record is omitted.
