# HORUS — Responsive, Adaptive, Accessible Layouts

## Adaptive composition contract

- Responsive design is **content-sensitive**, not the same number of cards in three different screen widths.
- Compact phone: prioritize actionable content, one-column summaries, clear navigation, efficient overlays and full-screen conversations where needed.
- Medium tablet: use extra width for side-by-side panels when meaningful; avoid simply scaling phone text and cards.
- Expanded desktop/web: multi-column dashboards, sidebar/navigation and detail panes as appropriate; avoid duplicated navigation shortcuts and excessive unused space.
- A wide desktop canvas may display more information simultaneously than a phone; a narrow desktop window may behave like a compact viewport.

## Respect the repository's actual breakpoints

Do not invent breakpoints. Inspect `lib/core/utils/responsive_helper.dart` and `ResponsiveHelper.windowClassForWidth` / `HorusWindowClass` if present. **Historic numeric breakpoints are not a current contract.** Shared breakpoint changes require explicit scope and affected-screen regression coverage.

## Layout safety

- Avoid hardcoded widths and heights that overflow under text scaling, rotation, split-screen or keyboard display.
- Use Flutter constraints, safe areas, scrollable content and intrinsic minimums only where suitable for performance.
- Prevent unbounded width and viewport/Sliver interaction errors in complex scrollable pages.
- Use adaptive grids with meaningful minimum child widths and explicit density decisions.
- Keep an accessible reading line length when content is primarily long text, while using useful horizontal space for dashboards/tables.
- Ensure data tables can scroll or reflow without hiding primary actions.

## Accessibility and platform behavior

- Semantic labels, roles and states for controls; screen reader and RTL reading order.
- Keyboard/tab navigation, focus visibility, escape/back behavior, selection and shortcuts where relevant.
- Sufficient color contrast, dynamic type, large-text and bold-text handling; minimum interactive hit areas.
- Reduced-motion alternative for animations such as digital-ID flipping; do not encode validation/security as animation.
- Respect system brightness and input method, hover, touch, mouse/trackpad and web resize.
- Do not rely on color alone to convey warning/approval/denial.

## Required focused checks

For modified layouts test: smallest supported viewport, normal phone, medium tablet, large desktop/web, orientation, long localized strings, Arabic RTL, English LTR, text scaling, keyboard overlay, no-data/error/success, and assistive focus where impacted.

Do not claim "responsive on all devices" based on a single emulator screenshot.

## Adaptive behavior is functional

For affected screens test a narrow, mid-width and wide layout; change actual information layout rather than scaling the same grid. Check overflow, keyboard insets, touch/keyboard input, text scaling and screen-reader order. Do not assume fixed breakpoints from an old audit without verifying the current helper.

## Density, localization and motion checks

- Prefer constraints and content-adaptive breakpoints over fixed physical-device assumptions; preserve a clear primary-action hierarchy across densities.
- Ensure user-relevant tables or dense data can scroll, reflow or expose detail without hiding mandatory information or actions.
- Verify high text scaling, reduced-motion preference, screen readers, keyboard-only use and mixed RTL/LTR content for affected flows.

## Accessibility acceptance matrix

- Screen-reader names, roles, state changes and logical heading/reading order must remain correct in both RTL and LTR, including mixed numerals, dates and filenames.
- Keyboard and switch navigation: reachable controls, predictable focus sequence, Escape/Back semantics where appropriate, visible focus indicator and no keyboard traps in dialogs/menus.
- Test dynamic text scaling and narrow/rotated/resized views for clipping and horizontal overflow; treat accessible reading width as a content decision, not hardcoded device dimensions.
- Verify hit-target sizes, accessible text contrast, error announcements, disabled state meaning, accessible progress indicators and reduced-motion preferences.
- In dialogs, text editors and forms, account for screen keyboard, safe areas, system insets and platform differences; preserve unsaved user input when navigation fails.
- Avoid controls that convey state only through hue, icon color or animation. Pair visual state with text/semantics.
