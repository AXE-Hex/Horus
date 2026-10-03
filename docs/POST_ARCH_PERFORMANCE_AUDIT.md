# POST-ARCH Performance Audit

## Rendering effects

Three `BackdropFilter` / `ImageFilter.blur` sites remain. The shared glass app bar is sigma 24 and uses its existing low-performance fallback. Full-screen login and shared animated mesh backgrounds were reduced from sigma 80 to 24. The mesh skips its repeating scale animation when `AppMotion.reduceMotionOf` is true; LoginScreen stops its two controllers under the same policy. No blur is used in Feed or Messages repeated list rows.

Full-screen blur at sigma 24 can still cost GPU time. There is no device/browser profile in this pass, so it is not labeled performance-certified.

## Lists, providers, and media

- Feed: ARCH-3 records bounded 20-row pages, lazy slivers, ID deduplication, guarded pagination, image decode sizing, and no feature Realtime.
- Messages: ARCH-4 records bounded conversation/message paging and lazy builders; no per-message blur or feature Realtime rebuild loop.
- Courses: ARCH-5 records bounded catalog/material/announcement lists and course-keyed providers.
- University: registration/Schedule Builder and operations continue their existing S1 request/scope contracts; this phase changes only retry/error presentation on read states. No query, pagination, subscription, or database contract changed.
- Current presentation-layer Supabase access remains confined to Profile editing RPCs. No duplicate repository call or subscription was introduced.

## Cohesion and animation

Feature UI files over 800 lines remain: Schedule Builder (1,129 lines at audit baseline), Registration (883), Course Workspace (858). The registration repository is 816 lines. These are cohesive/high-risk flows, and splitting them is not justified by line count alone. Existing repeated animations in Digital ID, skeletons, welcome/splash and status affordances remain governed by local component behavior; no speculative animation rewrite was made.

## Runtime limit

No attached device/browser performance profile was available. Frame time, GPU blur cost, memory, image decode pressure, and scroll jank remain runtime measurements for a later device pass.
