# HORUS — Slang Localization and Bidirectional UI

## Complete-catalog requirement — every enabled language

**Mandatory:** Every **new or changed developer-authored, user-visible string**, including accessibility, validation, error, empty, loading, navigation, notifications and button text, must have a key in the **actual Slang source catalogs** with complete, meaningful values across **every configured product locale**. Verify the locale list in the active checkout, preserve plural/interpolation parity and generate code rather than hand-editing outputs. Do not silently accept missing locales, fake translations, or fallback as completion. The complete scope, data exceptions and checks are in `RESOURCE_OWNERSHIP.md`.

## Communication vs product content

- Agent-authored explanations, documentation, plans, reports and code comments are **English only**, unless the owner explicitly changes that rule.
- Existing Arabic and other localizations are **product data**: retain, maintain and validate them. Do not strip localized UI or translate the agent's communications into Arabic by accident.

## Internationalization ownership

- Use the established **Slang** translation catalogs and generated APIs present in the actual checkout.
- Never inline a new user-visible English string when an approved localized key should be used.
- Keep key naming consistent; preserve pluralization, interpolation, date/time formats, terminology and source-backed labels.
- Update all required locales and run only the actually configured generator where relevant. Do not manually edit generated Slang output.
- Format numbers, dates, durations, time zones, credits, currency and names according to locale and product policy; never fabricate translated academic titles.

## RTL/LTR constraints

- Use `EdgeInsetsDirectional`, `AlignmentDirectional`, semantic `start/end` positioning and direction-aware icons/navigation where appropriate.
- Check mixed Arabic/English names, section IDs (e.g. I2), course codes, room numbers, URLs and phone numbers for bidi rendering.
- Do not reverse stored strings or mirror images/media to simulate RTL.
- Validate navigation order, focus traversal, dropdown menus, breadcrumbs, dialogs, date pickers and notifications in both text directions.

## Functional checks

- English and Arabic layouts on phone/tablet/desktop for affected screens.
- Longer translations and large text must not truncate primary actions or create inaccessible offscreen content.
- Runtime language changes should invalidate only affected presentation state; avoid clearing authenticated/domain data.
- If an official academic/regulatory translation is not verified, surface the uncertainty instead of inventing a legally authoritative term.

Design guidance: `DESIGN.md`; adaptive rules: `RESPONSIVE_ACCESSIBILITY.md`.

## Generated localization integrity

Do not hand-edit generated Slang Dart output. Edit only the current localization source resources, run the checked-in generation command, and verify AR/EN fallbacks and placeholders. Mixed Arabic and Latin text, numerals, dates and direction-sensitive icons require visual/interaction testing.

## Formatting and source fidelity

- Format calendar dates, durations, decimals, monetary values and time zones using the repository’s localized APIs; distinguish stored UTC from displayed local time when applicable.
- Preserve immutable identifiers and exact user/academic record values while formatting their presentation; translation is not authorization to alter database values.
- Keep translation placeholders and keys type-safe across all required locales; test missing/long keys and fallback behavior rather than silently adding English-only UI text.

## Internationalization and generated-source contract

- Use existing Slang translation sources and the checked-in generation workflow. Preserve message keys, fallback strategy, parameter placeholders, gender/plural forms and codegen compatibility.
- Localize the *entire* user-facing action, including async error/empty/loading states, screen-reader labels, date/currency/number formatting and directional icons when appropriate.
- Distinguish document authoring language (English engineering communication by default) from product translations (keep all available languages).
- Regression-test mixed Arabic/English text, right-to-left layouts, numerals, punctuation, calendars and long strings; never mirror logos or user-supplied media blindly.
