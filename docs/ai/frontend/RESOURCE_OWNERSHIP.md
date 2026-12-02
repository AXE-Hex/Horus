# HORUS — Centralized UI Resources and Shared Code Ownership

**Status:** Mandatory durable engineering policy. **Applies to:** every relevant new or modified Flutter/Dart UI file, shared component, localization source, theme implementation and test in HORUS. This document is subordinate to root `AGENTS.md` and verified canonical application contracts. It does not independently authorize a repository-wide cleanup, production changes or new dependencies.

## Non-negotiable rules

1. **Colors:** All production app colors must be declared, named, composed or mapped through the **existing canonical theme/color source(s)**, not invented in individual widgets or feature files. Use semantic `ColorScheme` and approved theme extensions. Changing an existing semantic color requires editing its canonical owner, auditing impacted consumers and validating light/dark variants. No scattered `Color(0x...)`, `Colors.red`, hex color literals, independent palette classes or duplicate feature-specific copies, except a justified controlled resource-definition/compatibility boundary.
2. **User-facing text:** Every developer-authored, user-visible string must be represented by an **approved Slang translation key in the actual source catalogs**, complete for **every currently enabled product locale**. Change the source catalogs and regenerate the typed accessors; **never** edit generated localization output. Do not ship a new key with missing locales, placeholder translations or silent English fallback disguised as full localization.
3. **Shared UI and code:** A widget, layout, formatter, validator or visual pattern used by multiple features **under the same contract** belongs to its **single canonical shared/core owner**. Import and reuse that owner rather than copying implementations. Keep feature-specific state/business logic inside its owning feature. Do not create giant `shared.dart`, `common.dart`, generic god-widgets or redundant shared folders.
4. **Other design tokens:** Typography/fonts, font sizes/weights, spacing/density, radii/shapes, borders, shadows/elevation, motion/animation durations/easing, breakpoints, icons and state semantics use their **existing canonical owners**. Avoid scattering independent values that duplicate a defined token. Extend shared tokens only for distinct, justified semantic needs.
5. **State management:** **Riverpod 3 only** for feature/application state and dependency injection. Local `setState`/hooks are permitted solely for transient widget state. **Never introduce BLoC/Cubit/flutter_bloc** or a parallel application-wide state/DI system.
6. **Behavior and safety:** Centralization is a structural change; it must preserve approved appearance, identity, route targets, API contracts, accessibility, privacy, permission checks, state restoration, and observable behavior unless separately authorized.

## Exact owner selection: inspect the checked-out repository first

These are **candidate existing owners**, not permission to fabricate new paths or replace a newer verified structure. Keep one authoritative owner per concern:

| Resource | Preferred existing owner/path family to verify | Consumer requirement |
|---|---|---|
| Semantic colors & theme | `lib/core/theme/app_colors.dart`, `app_theme.dart`, `horus_theme_extensions.dart`, `ThemeData` and `ColorScheme` | `Theme.of(context).colorScheme`, approved extensions or token APIs |
| Typography & fonts | `lib/core/theme/app_text_styles.dart` and current theme typography | Shared semantic text roles; Arabic/English font behavior preserved |
| Spacing, shapes, radii, borders, elevation | `lib/core/theme/app_spacing.dart`, existing theme/design tokens, component theme definitions | No redundant constants or unexplained magic values |
| Shadows, animations, reduced motion | `lib/core/theme/app_shadows.dart`, `app_animations.dart` and current motion rules | One canonical token set, platform and reduced-motion responsive |
| Reusable widgets and layout | `lib/shared/widgets/`, `lib/shared/layout/`, approved `core` design foundations | Reuse by contract; single shared implementation |
| Feature-only components | `lib/features/<feature>/presentation/widgets/` or current verified equivalent | Stay feature-owned; do not export globally without proven reuse |
| Translation sources | Existing checked-in Slang source catalogs and Slang configuration (discover actual paths) | Add/update the same stable keys in **all enabled locales** |
| Generated translation APIs | Verified generated Slang Dart files, such as existing `lib/core/i18n/*.g.dart` | Generate only; **never hand-edit** |
| Navigation targets | Verified GoRouter route registry, named paths, destination definitions | Refer to canonical route IDs; no duplicate string routes |
| Images, icons, illustrations, media | Existing registered asset manifest, asset catalog and icon naming conventions | Reuse licensed/approved assets, don't clone or invent variants |
| Common error states, validators and formatters | Existing `core` or `shared` owner if common contract exists | Reuse one implementation and localize user messages |

**No blanket conversion:** Different feature contracts with similar visuals may need independent implementations. A helper used once is not automatically shared. Never move business authorization, Supabase queries or feature-specific mutation logic into a UI widget library.

## Color-change protocol (mandatory)

1. Classify the color by semantic role: primary/secondary action, surface/container, foreground, outline, success, warning, error, status, selection, disabled or role-specific approved brand treatment.
2. Search the existing token/theme owner before editing feature code. Add or modify the token there only if a current token does not safely express the desired meaning.
3. Provide light/dark/system variants and high-contrast behavior as applicable; avoid interpreting brand gold as success/error/warning.
4. Update all relevant consumers via the canonical token; never scatter hardcoded replacement colors.
5. Test text/icon/background contrast and disabled, hover, focus, pressed, error and selected states, including Arabic/English layouts.
6. Record exactly which shared token changed and which components/screens were reviewed. Do not alter approved brand values without explicit owner approval.

**Allowed explicit exceptions:** A literal within the single canonical token-definition file, a verified external asset specification, a test fixture, or an unavoidable platform interoperability format. Document the reason. A feature screen is not an exception merely because its mockup used a custom color.

## Localization protocol (mandatory: all supported languages)

All **developer-authored text that a user can see or an assistive tool can announce** must come from localization catalogs, including:

- screen titles, headings, labels, subtitles, tooltips, hints, placeholders and captions;
- all navigation text, buttons, menus, dialogs, snackbars, banners, confirmation and destructive-action warnings;
- loading, empty, offline, stale, retry, error, validation, session-expired, access-denied and permission messages;
- notifications and push payload templates under our control, share text, attachment descriptions and accessibility/semantics labels;
- plural/count-aware strings, gender variants, relative time, time intervals and interpolated records.

Process for *every* new or modified key:

1. Inspect the Slang configuration to enumerate **all currently enabled locales**. Do not assume only AR/EN; existing repository history also contains German and Chinese catalogs. Preserve other configured locales if they exist.
2. Reuse the existing key if semantically correct; otherwise add **one** stable, feature-namespaced key to the authoritative source catalog and provide an actual reviewed translation for every enabled locale.
3. Preserve placeholders, interpolation names, variables, plural/gender branches and any supported nested structure **with equivalent meaning** in every locale; never solve missing text by copying English as a fake translation.
4. If a correct official/legal/accreditation translation needs external institutional approval, mark the feature **BLOCKED** rather than publishing invented official content; continue independent work.
5. Run the **actual repo-configured** Slang code generator, validate generated file consistency, missing/extra keys, placeholder parity and runtime behavior. Never hand-edit a `*.g.dart` localization file.
6. Test representative long text and Arabic RTL, English LTR **and each other enabled locale**, including date/number/currency/timezone and language switching. Keep consistent text semantics, not literal word-for-word translations when unnatural.

**Not translated by this rule:** User-generated chat/posts/names, stored academic record values, institutional proper nouns without approved translations, identifiers/codes, URLs, programmatic enum values, analytics event IDs, logs, test-only assertions or backend machine error codes. Translate the **UI surrounding** this data and map typed backend errors to localized safe UI text. Do not alter source data or translate arbitrary user content without a separately requested feature.

## Shared-components protocol (mandatory)

1. Before creating a component, use `rg` or relevant IDE search for existing equivalents, checking contracts, usage, theme, accessibility and tests.
2. If reused by two or more features with **the same semantics and lifecycle**, place or keep it in the canonical existing `shared/widgets`, `shared/layout` or approved core package. Expose minimal typed input/outputs, e.g., callbacks, view models and localized labels.
3. If unique to one feature, keep it under that feature even if its styling matches another feature. Reuse token/theme primitives without forcing false abstraction.
4. Shared widgets must not hardcode roles, course IDs, route destinations, direct Supabase calls, Riverpod feature business decisions or localization literals; consumers supply typed values and callbacks or stable extension points.
5. Before modifying a shared API, inspect and preserve **every actual consumer**; update relevant tests across features and preserve exported compatibility where required.
6. No circular imports, duplicate theme providers, parallel localization systems or competing navigation registries.

Recommended truly reusable UI families when needed (not instructions to create unused widgets): app headers, adaptive navigation surfaces, confirmation dialogs, accessible forms and fields, empty/error/loading states, semantic status chips, responsive list/card primitives, skeleton loaders, feedback banners, pagination, image/loading/error surfaces and common file pickers.

## Additional centralized ownership rules

- **Typography:** Define semantic text roles and fonts in canonical theme/style definitions; no arbitrary per-screen `TextStyle` copies. Text size may adapt to user/system scale, never hard-code against accessibility.
- **Spacing & layout:** Centralize spacing/radii/breakpoints in verified resources; choose adaptive layouts by available width. Avoid magic pixels to 'fix' one screenshot while breaking phone/tablet/RTL.
- **Icons & imagery:** Standardize semantic icon mappings in shared design resources where it adds value; preserve approved branding, asset names, licenses and RTL directionality. Do not duplicate images under feature folders without a valid owner.
- **Navigation:** Reuse GoRouter route IDs and permission-aware destination contracts; no duplicate hardcoded string paths or two sidebar entries to one destination.
- **Validation & error UX:** Keep domain validation in domain/application, shared generic input presentation in shared UI, and user-facing error copy localized. The backend remains authoritative for security.
- **Configuration:** Shared environment configuration, endpoints, feature flags and error categories belong in established typed configuration/contracts, never scattered literals or secrets. Maintain separate debug/production configuration without client-embedded privileged keys.

## Reviewer acceptance / enforcement

For each relevant change, confirm:

- [ ] All changed UI colors resolve through canonical theme/color tokens with correct light/dark semantics.
- [ ] All changed developer-authored strings have valid Slang catalog entries for **every enabled locale**; no missing keys/placeholder mismatches, and generated files came from the generator.
- [ ] Shared code was **reused first**; new shared implementations have a proven common contract and feature-only logic remains feature-owned.
- [ ] Typography, spacing, icons, radii, motion and route IDs follow their established owners.
- [ ] No BLoC/Cubit or new competing app-wide state system introduced; Riverpod 3 lifecycle and identity-scoped state are preserved.
- [ ] RTL/LTR, text scaling, accessibility, responsive widths, light/dark and relevant UI states verified.
- [ ] Focused tests, relevant golden tests (when configured), analyzer/lints, `git diff --check`, generation checks and affected integration tests actually executed and reported.
- [ ] Existing behavior, permissions, private data isolation, generated-code integrity, navigation and active uncommitted work are preserved.

### Guardrails for tooling

Use existing lints/tests before writing a new custom checker. If automated safeguards are needed, implement targeted checks in the existing CI/static-analysis infrastructure only with the user's authorization and protect legitimate resource files, test fixtures and generated output from false-positive hardcoded-string/color findings. A string literal is not automatically a localization violation; classification matters. Never mass-format or change unrelated files merely to satisfy a naive regex.

## Related sources

- `DESIGN.md` — visual intent and Material 3 principles.
- `LOCALIZATION.md` — Slang, locale fidelity and RTL/LTR behavior.
- `../core/CODING_STANDARDS.md` — maintainability, feature ownership and SOLID.
- `../core/ARCHITECTURE.md` — the approved Riverpod 3 feature-based clean architecture.
- `../quality/VISUAL_REGRESSION_ACCESSIBILITY.md` — regression and accessibility checks.
- `../core/AGENT_WORKFLOW.md` — short routing rules and safe execution.
