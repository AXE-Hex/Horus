# ARCH-2 Profile / More Domain Migration

Status: **MIGRATED WITH DOCUMENTED LEGACY DEBT**. Source scope is the 15 UI-A1 `PROFILE_MORE` screens and their 68 mapped actions. Stable routes and permission capabilities remain unchanged.

## Product structure

The existing `/more` domain root now presents the signed-in identity summary, Profile and Digital ID entries, and permission-filtered groups for settings, security, notifications, and help. It uses the DS v2 page/card/section primitives and a compact single-column layout; from 760 px it becomes identity/navigation alongside grouped destinations. The adaptive Profile / More route shell adds a permission-filtered context pane at medium and expanded widths, while compact routes keep the destination full width.

The Profile, Settings, password, About, Privacy, Notifications, Security, Sessions, Support, Tutorials, Language, and Theme surfaces were converted to DS v2 page, card, field, button, state, and typography primitives. Profile editing retains the current RPC, Storage, validation, and read-only rules. Notification reads retain the existing controller/repository calls. Password changes continue through Supabase Auth. Session loading and errors use shared state components; revocation remains unavailable as in the current source.

Digital ID remains a focused premium identity surface with its existing card, flip, share sheet, identity providers, and themed artwork. Professor profile remains the current detail screen with its existing content and callbacks, now hosted in the same adaptive More shell. Their domain-specific identity presentation was retained to avoid changing card or professor-profile behavior in this shell migration. Remaining local styling is measured in the style-debt report.

## Route and authorization behavior

Twelve authenticated Profile / More routes are hosted by `ProfileMoreWorkspaceShell`. `/language-selection` and `/theme-selection` remain usable in the unauthenticated onboarding flow; when the auth state is ready they are wrapped by the router-aware Horus shell and select More. `/ui-style-selection` remains as a redirect to `/theme-selection`. Existing route declarations, extras, route capability checks, and server authorization were not changed.

The root and context pane hide destinations when the existing route capability check denies them. This is a presentation rule only. The route guard and Supabase authorization remain authoritative. No user-administration entries were added.

## Functional debt and compatibility

The UI-A1 action map still identifies no-op or incomplete actions on professor profile, settings support/feedback, notification controls, and security. They remain visibly represented or disabled according to their current implementation. ARCH-2 did not invent backend behavior. The style chooser is retired because DS v2 has one Horus visual identity; its old route redirects to Theme. System/Light/Dark remains available. The old style-provider compatibility code was not deleted.

Profile presentation still accesses Supabase RPC/Storage directly. Moving that code into a repository would change an established boundary and is deferred; details are in the functional parity report.

## Source changes

- Added `ProfileMoreWorkspaceShell` and attached existing Profile / More routes to it.
- Updated More root grouping and identity summary.
- Standardized the settings/profile/security/help screens listed in the route map.
- Added localized strings for notification/profile states in Arabic, English, German, and Chinese resources.
- Retired the visual-style choice surface while preserving its compatibility route.
- No database/schema, business-rule, role-grant, or server authorization changes.

## Verification

See [ARCH-2 test report](ARCH2_PROFILE_MORE_TEST_REPORT.md), [route map](ARCH2_PROFILE_MORE_ROUTE_MAP.md), [functional parity](ARCH2_PROFILE_MORE_FUNCTIONAL_PARITY.md), and [style debt](ARCH2_PROFILE_MORE_STYLE_DEBT.md). Device runtime remains subject to ADB availability.

## Runtime limitation

The source and widget suites pass, and Android/Web/Linux builds complete. ADB could not start its daemon because the environment denied binding its local socket; device visual checks are therefore blocked. This does not affect the source migration or test results.
