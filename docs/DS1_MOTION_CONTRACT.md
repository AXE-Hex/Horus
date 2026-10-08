# DS1 Motion Contract

Canonical definitions are in `lib/core/theme/app_animations.dart`.

| Category | Duration |
|---|---:|
| Micro | 120 ms |
| Standard | 220 ms |
| Panel | 300 ms |
| Hero | 400 ms |

Named curves are `standardCurve` (`easeInOutCubic`), `enterCurve`
(`easeOutCubic`), `exitCurve` (`easeInCubic`), and `emphasizedCurve`
(`easeInOutCubic`). Existing duration and curve names remain as compatibility
aliases while old consumers migrate.

`AppMotion.duration` resolves to zero duration when the platform requests
reduced animation, accessible navigation is enabled, or a caller explicitly
marks low-performance mode. `AppMotion.curve` resolves to linear in those
conditions. Motion should communicate state/continuity, must not delay task
completion, and must not be added decoratively to critical academic workflows.
