# POST-ARCH UX Review

## Scope and method

Reviewed router/shell source, five domain roots and migration reports, known high-traffic workflow states, responsive widget tests, no-op/error patterns, and compatibility-route evidence. This is a source/widget review; device-level visual usability is blocked because no Android device is attached.

## Findings

| ID | Severity | Finding | Outcome |
|---|---|---|---|
| UX-01 | HIGH | An unused `HorusAdaptiveScaffold` still expressed a second five-destination model and had a test using Home/Forums. | Removed; replacement tests exercise active HorusAppShell at seven widths. |
| UX-02 | HIGH | Six async surfaces displayed raw backend exceptions. | Replaced with localized HorusErrorState and retry/invalidation paths. |
| UX-03 | HIGH | Login and shared auth/startup backgrounds used sigma-80 blur and repeating animation without a reduced-motion branch. | Sigma reduced to 24; AppMotion reduced-motion handling stops these repeats. Device performance remains unmeasured. |
| UX-04 | MEDIUM | Courses could render a blank empty-state title if no current user was resolved. | Localized, specific no-courses state added. |
| UX-05 | MEDIUM | About called the product “Horus Portal,” leaving old portal language in active UI. | Replaced with the localized university identity and app description. |
| UX-06 | MEDIUM | Specialization Projects showed an enabled-looking Details control with an empty callback and exposed raw errors. | Control is disabled; errors are safe/localized and retryable. The Details capability remains tracked debt. |
| UX-07 | LOW | Raw styling remains widespread in University and selected legacy screens. | Measured and retained as bounded style debt; no mass rewrite. |
| UX-08 | LOW | A narrow scan found hardcoded user-facing string candidates. | Candidate count fell from 48 to 41. The remainder includes real copy, data labels, technical values, and legacy workflow copy; see debt notes. |

There were no Critical findings. Six findings were resolved at the UI/control level (UX-01–06); the Details business capability remains unavailable, and the raw-style/copy findings remain partially open. The action inventory and S1 semantics did not change.

## Navigation and state

- The five primary destinations remain centrally defined and in the same order. The active shell derives selection from router state and maintains stateful primary branches.
- Compact NavigationBar, medium NavigationRail, expanded/large sidebar, and selected-route behavior remain covered by the ARCH tests. The new active-shell layout test covers widths 320, 390, 600, 768, 1024, 1440, and 1920 px.
- Messages retains its list/detail model; Course Workspace retains course-context routes; University workflows retain their current routes; More detail routes continue to use router-aware back behavior. No route or feature was moved.
- Switching-domain visual continuity, keyboard focus behavior in a real browser, and device back/keyboard interaction remain runtime checks.

## Retained friction

- Several legacy details still require route payloads and cannot be opened from a fresh deep link without their documented recovery path.
- Messages still has documented unsupported search, attachments, presence, receipts, and course association.
- Course groups/TA administration retains its documented profile-wide scope limitation and required payload.
- Several University workflows retain legacy styling and placeholder/future data states. These are not hidden by this cleanup.
- Four old home/dashboard URLs remain guarded redirects to preserve bookmarks and external deep links.
