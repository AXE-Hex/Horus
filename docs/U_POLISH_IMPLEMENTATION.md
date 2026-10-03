# U-POLISH Implementation Report

## Closure result

**Status: COMPLETE_WITH_DOCUMENTED_DEBT.** University moved from `MAJOR_DEBT` to `MINOR_DEBT`. The University hierarchy, route ownership, five-domain shell, permission boundaries, backend contracts, and all business rules remain unchanged. This report closes Pass 1 without rewriting its historical findings.

## Closure changes

- Directory list/detail routes now use constrained Horus page layouts, DS1 cards, themed typography, localized headings, directional navigation affordances, and canonical loading/error/empty states. College details no longer carry an inactive glass branch, repeated hand-built card palette, or unused painter. Real staff, college, and department providers and existing route payloads remain in use.
- College-detail staff tiles wrap by available width. The staff section header now receives finite width constraints; a widget test covers 320–1920 px, Light/Dark, and RTL/LTR.
- Transcript presentation shows only existing grade rows and values. Unsupported “excellent/active” standing and a zero-valued progress bar were removed. No S2 GPA or transcript semantics were added.
- Action Plan retains the existing backend records and legacy passed-record count summary, restyled with DS1 surfaces. The summary remains explicitly non-authoritative for S2; no GPA trigger, advisor action, or automatic completion rule was added.
- Exam Schedule uses theme surfaces, localized date formatting, canonical async states and no invented room/seat values. Existing read provider and date filtering remain. Calendar/map controls stay unavailable per the existing product decision.
- Registration and Schedule Builder received constrained page widths, consistent headers, directional spacing and localized Schedule Builder title. Their validation, data calls, permissions, selection, registration transaction, and conflict rules were not changed.
- Staff rating screens use DS1 surfaces and localized form copy; the unsupported comment/submission action remains disabled and is described as unavailable.
- Removed the unused College Details painter after verifying there were no remaining consumers.

## Boundaries

- S1 registration and Schedule Builder behavior are unchanged.
- Transcript/Academic Progress/Action Plan remain within the existing S2 boundary; exam operations remain within S3.
- No database/schema change, production access, authorization change, or S2/S3 implementation occurred.
- The known direct Supabase presentation file remains outside University scope in Profile / More.
- Device runtime remains blocked; widget/source checks do not claim device visual certification.

## Remaining debt

- Several legacy enrollment/academic forms retain semantically intentional raw layout values and some localized-copy candidates. They are documented, and are not treated as completed business features.
- Existing payment-provider/export debt and unavailable staff-rating submission remain unchanged.
- Assistive technology runtime validation remains unavailable.

See `U_POLISH_CLOSURE_REPORT.md`, `U_POLISH_STYLE_DEBT.md`, `U_POLISH_RESPONSIVE_AUDIT.md`, and `U_POLISH_REMAINING_DEBT.md` for the final evidence.
