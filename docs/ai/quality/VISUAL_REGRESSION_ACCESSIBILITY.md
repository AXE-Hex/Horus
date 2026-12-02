# HORUS — Visual Regression, Accessibility and Cross-Platform QA

> Complements `TESTING.md`, `../frontend/DESIGN.md`, `../frontend/LOCALIZATION.md`, and `../frontend/RESPONSIVE_ACCESSIBILITY.md`. Automated screenshots and static lint never substitute for actual interaction and assistive-technology verification.

## Shared design resources acceptance

For edits affecting shared tokens, shared widgets or localized copy, check `../frontend/RESOURCE_OWNERSHIP.md` and verify impacts across **all actual consumers** and **all enabled locales** (plus representative themes, widths and semantics), in addition to focused golden/widget tests.

## Visual regression and golden testing

Prefer focused **Flutter golden tests** or equivalent image-diff checks for high-reuse components and critical screens (auth, navigation, chat, courses, GPA, academic records), when golden infrastructure is configured and deterministic. Pin fonts and deterministic test data, control animations/surfaces, and compare approved baseline screenshots before updating them. Never blindly accept a new golden snapshot to hide regressions.

Cover meaningful matrix combinations of Material 3 theme (light/dark/system where applicable), Arabic RTL and English LTR, phone/tablet/desktop widths, text scaling, navigation expanded/collapsed, empty/loading/error states and permission-appropriate content. Use representative cases rather than an uncontrolled combinatorial explosion. Avoid storing real user images or private academic records in test assets.

## Accessibility acceptance

Use **WCAG 2.2 Level AA** as a risk-appropriate design and test target for web experiences, with relevant platform accessibility guidance for Android/iOS/desktop. Do not claim formal conformance from widgets alone. Verify color contrast, text resizing, semantics and accessible names, visible keyboard focus, logical traversal, touch target sizing, reduced-motion behavior, screen reader roles/announcements, non-color state indicators, form validation feedback and predictable navigation.

Test expanded/collapsed Dashboard navigation, chat composer, attachment buttons, unread indicators, dialog focus return, high-priority error/retry messages, and essential RTL directional icons. Verify actual screen-reader behavior with available assistive technology when feasible; otherwise mark it NOT_VERIFIED.

## UI quality gates

- Capture approved before/after screenshots when a shared shell or design-system component changes.
- Perform layout-overflow/keyboard-inset/long-text checks at representative breakpoints.
- Run focused widget and golden tests first, then impacted integration, browser and real-device tests where supported.
- Record test environment, fonts, OS rendering limitations, screenshot diffs and justified baseline approvals.
- No unreviewed screenshot, unverified frame stability, or test-skipping may be reported as a passing visual check.

Reference: https://www.w3.org/TR/WCAG22/
