# POST-ARCH Visual Review

This is a source and widget-level consistency review. No screenshot/device session was available, so these classifications do not claim visual runtime certification.

| Domain | Status | Evidence and remaining visual debt |
|---|---|---|
| Feed | MINOR_DEBT | ARCH-3 post hierarchy, media sizing, lazy pagination and theme states are consistent with the Feed contract. Post search/filter/share and non-author controls remain product/backend debt. Device scroll and media review remain unavailable. |
| Messages | MINOR_DEBT | ARCH-4 uses a restrained conversation list, sender-identifiable bubbles, responsive master/detail, and shared states. Attachments, search, presence and delivery/read states remain unsupported. |
| Courses | MINOR_DEBT | ARCH-5 uses course identity, shared workspace navigation and bounded lists. S2/S3 destinations remain truthful unavailable/future states. The workspace file remains cohesive but large. |
| University | MAJOR_DEBT | Root service hierarchy is structured, but legacy detail and management surfaces retain high raw style counts and older glass/font choices. Specialization Projects now uses safe loading/error/empty states and its no-op Details control is disabled; a broader visual pass remains. | U-POLISH subsequently normalized finance, two advisor workflows, Academic Progress, and Grades and removed a false zero rating fallback; directory detail, transcript/exam/action-plan, and registration form debt remain, so MAJOR_DEBT is retained.
| Profile / More | MINOR_DEBT | Settings and identity grouping are coherent. Digital ID intentionally remains the expressive premium surface. Placeholder credential attributes, profile editing architecture, and raw style on identity-specific code remain documented. |

Cross-domain source polish completed: duplicate unused shell removed; About product wording corrected; blank Courses state replaced; and full-screen sigma-80 auth/startup blur reduced to sigma 24. No colors, brand identity, or product hierarchy were redesigned.

## Shared hierarchy

Material 3 theme and Horus tokens remain the common source for typography, color, spacing, radius, and states. Domain-owned cards and navigation remain distinct where task context differs. Shared state widgets are being used in the touched async error/loading/empty surfaces. Remaining legacy screens still use local `Colors.*`, dimensions, GoogleFonts, and Glass components; the measured per-domain counts are in `POST_ARCH_RAW_STYLE_DEBT.md`.
