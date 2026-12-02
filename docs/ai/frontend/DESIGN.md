# HORUS — UI/UX Design Authority

**Purpose:** Single specialized reference for HORUS visual changes within this AI instruction package. This is a **policy and acceptance guide**, not a license to replace verified approved artwork or to assert that unreviewed proposals are implemented.

## Enforced design-token ownership

**Mandatory:** Follow `RESOURCE_OWNERSHIP.md` before modifying any visual constant or creating a shared component. Update colors through the canonical theme/color definitions, not individual screens. The same single-owner rule covers typography/fonts, spacing, shape/radii, shadows, animation and icons. Reuse established shared widgets or keep unique behavior feature-local. All developer-authored user-visible text belongs in complete Slang source catalogs across every enabled locale; see `LOCALIZATION.md`.

## Design source precedence

1. Latest explicitly owner-approved HORUS visual decisions and exact approved assets.
2. Current verified HORUS design system, semantic theme tokens and reusable components.
3. This file's consistency and accessibility rules.
4. Historical mockups or screenshots only for identified references, never as automatic redesign authority.

When actual approved visuals are missing or contradictory, preserve the current functioning identity and request clarification rather than inventing a new palette or logo.

## HORUS documented color baseline (verify active approval)

| Semantic role | Historical HORUS token | Value |
|---|---|---|
| University identity/navigation | University Navy | `#081C3B` |
| Primary action | Campus Blue | `#10375F` |
| Selected/highlight | Heritage Gold | `#D4A849` |
| Gold text on light | Golden Ochre | `#90651E` |
| Light canvas | Light Canvas | `#F5F7FB` |
| Dark canvas | Dark Canvas | `#071626` |
| Light surface | Light Surface | `#FFFFFF` |
| Dark surface | Deep Surface | `#11253D` |
| Light text | Light Ink | `#142943` |
| Dark text | Dark Ice | `#EDF4FB` |

These come from the documented HORUS planning baseline. Verify against the actual approved design tokens before editing; never hardcode ten colors across screens. Use semantic `ThemeData`/`ColorScheme` and shared tokens for light/dark/system modes.

## Visual and interaction rules

- One coherent layout, type hierarchy, shape/radius, spacing scale, border and elevation vocabulary across every destination.
- Design **per available width**, not by fixed device names; compact displays show fewer simultaneous panels, expanded displays may show more data alongside each other.
- Avoid dead white space and overly stretched reading columns. Use adaptive grids/cards and balanced maximum reading widths where appropriate.
- Use a single primary action per context; remove proven duplicate add/FAB/menu actions while preserving access to real features.
- Prioritize meaningful information and actions by current role, context and source-backed relevance; avoid sprawling duplicate dashboards.
- Present sensitive creation, publication and approval actions only when the user has an independently verified capability; a hidden action never replaces backend authorization.
- Keep different information domains clearly separated unless the owner explicitly approves a unified representation.
- Place domain-specific details in their authoritative feature surface; use contextual links rather than duplicating full flows.
- Provide meaningful loading, empty, error, retry and permission-denied states; hide useless empty **summary** sections instead of fabricating placeholder data.
- State and status surfaces must use meaningful, source-backed labels and details; avoid vague labels or invented detail.
- Support files/images with preview where authorized, safe loading/error states, progress, cancellation and protected access.

## Accessibility is part of the design

- Validate contrast and text scaling rather than assuming brand colors are accessible everywhere.
- Proper semantics, understandable button labels, minimum tappable targets, keyboard/focus flow, visible selection/focus and reduced motion.
- Use correct bidirectional layouts for Arabic/English and mixed names/numbers; do not mirror copyrighted/localized media incorrectly.

## Visual change acceptance

For each affected screen: verify narrow/medium/wide resizing, light/dark/system appearance, RTL/LTR, text scaling, actual content density and overflow, focus/tap accessibility, and regression of core navigation/data flows. A screenshot-only design approval is not proof that the working Flutter screen is implemented.

## Component adoption

Before adding a new widget or card pattern, locate the existing shared HORUS component or token. Reuse consistent typography, density and action hierarchy; do not place styling tokens in every screen. Avoid decorative duplication and loading spinners that hide errors. Respect motion preferences and test interaction states, not screenshots alone.

## Design review guardrails

- Prefer explicit, consistent semantic tokens for color, typography, spacing and states; honor checked-in theme/component ownership rather than hardcoding constants in feature screens.
- Evaluate hierarchy on real content lengths and real permission/data states, not only idealized mockups. Preserve working actions when removing duplication.
- For forms and uploads expose validation, disabled/progress, interruption, retry and confirmation states with honest outcomes and usable focus behavior.
- Treat a static screenshot as design evidence, not proof of keyboard, screen-reader, error/retry or live-data behavior.

## Material 3 design-system implementation contract

- Use the existing app theme's **Material 3** configuration and semantic `ColorScheme`; theme adaptations must follow the approved HORUS tokens and checked-in `ThemeData` ownership.
- Extend `ThemeData` and theme extensions for documented app-specific semantic tokens rather than sprinkling `Color(0x...)` and text styles across feature screens.
- Prefer theme-owned Material 3 typography roles, spacing/density conventions, shape, elevation, motion, state layers and input components, with explicit accessibility overrides when tokens fail contrast checks.
- Distinguish `primary` action, `surface`/`surfaceContainer` hierarchy, on-colors, success/error/warning semantics, disabled and selected states; do not rely on decorative colors alone to encode meaning.
- Audit controls: navigation bars/rails/drawers, dialogs/bottom sheets, menus, text fields, buttons, cards, chips, indicators, focus rings, touch targets, and adaptive scaffold behavior.
- Verify system/light/dark modes, high text scale, RTL labels, keyboard navigation, touch/pointer differences, reduced motion and real error/loading/data states across screen widths.
- Respect active shared component styling and existing brand identity. Do **not** replace logos or palettes because an archived screenshot or unrelated design project says otherwise.

### Interaction hierarchy and content-state checklist

1. Give each screen one clear main goal and an accessible primary operation, while preserving required secondary actions.
2. Show meaningful, **source-backed** labels and timestamps; never fabricate records or show ghost placeholders as successful results.
3. Use progressive disclosure instead of duplicating the same operation in navigation, a FAB, a card and a menu.
4. Distinguish no records, not authorized, failed load and offline/stale state (these need different UI and accessibility semantics).
5. For forms and files, show input validity, progress, cancellation, server confirmation, retry, failures and privacy-safe previews.
6. Use role-aware rendering for usability; enforcement remains server-side and must be tested independently.
7. Record screenshot comparisons as *visual* evidence and widget/interaction checks as *functional* evidence; one never substitutes for the other.
