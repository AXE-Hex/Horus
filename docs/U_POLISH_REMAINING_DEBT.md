# U-POLISH Remaining Debt

The phase remains **INCOMPLETE** because the audit's major University visual debt is not closed across all reachable surfaces.

## Remaining high-impact work

- Transcript and Exam Schedule still use legacy glass/dark-only presentation assumptions; review in a presentation-only pass while preserving S2/S3 boundaries.
- Action Plan and Semester Timetable retain legacy visual systems and should receive theme/state treatment.
- College portal, college/departments, staff and department details still contain duplicated glass wrappers, custom type styling, and hand-built directory hierarchy.
- Registration and Schedule Builder still contain legacy form styling and English literals. They need a string/theme-only pass with explicit S1 regression after each edit.
- Several University routes still need a broader Light/Dark, RTL and expanded-width widget matrix.
- Genuine English UI literals remain in Schedule Builder, registration and staff-rating surfaces. Backend values, course codes and IDs are intentionally not counted as UI strings.
- Accessibility runtime checks (screen reader, keyboard on real desktop/browser, platform text scaling) remain unverified on device.

## Explicitly retained product debt

- Academic Progress requirement totals, final Transcript/GPA semantics and Action Plan calculations remain FUTURE_S2.
- Exam planning operations remain FUTURE_S3; current read-only exam information was not changed.
- Invoice payment provider integration and statement export remain existing product/backend debt; existing actions were not represented as successful transactions.
- Submit Rating remains as previously classified and was not made interactive.

No database, production service, role permission, backend contract, S1 business rule, S2 workflow or S3 workflow was changed.
