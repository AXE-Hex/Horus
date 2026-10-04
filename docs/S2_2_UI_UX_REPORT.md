# S2-2 UI/UX Report

## Placement

The teaching workflow replaces the prior teaching FUTURE_S2 placeholder inside `Courses → Course Workspace → Grades`. The Courses list resolves assigned Professor offerings from current-term schedule assignments so teaching staff can reach the existing workspace. It adds no route, primary destination, dashboard, or separate grading app. Students continue to see only the localized FUTURE_S2 message and trigger no unpublished grade query.

## Capability-specific hierarchy

- Lead: context/workflow state, shared Grade Structure and exact total, TA grant controls per component, student marks, explicit final-exam ABS control, server preview, and Submit/Resubmit.
- Other assigned Professor: permitted marks only; no structure/TA grant/ABS/Submit controls.
- TA: only the granted mark fields returned by the scoped workspace; no structure/ABS/Submit controls.
- Submitted: visible locked state and read-only fields.

## Responsive, locale, theme, accessibility

Expanded widths use a readable student/component table with visible maxima and per-student save. Compact widths use student selection and component cards instead of compressing the full matrix. Numeric input accepts at most two decimal places and is not silently rounded. All added copy is in generated English, Arabic, German, and Chinese localization resources. Directional layout APIs and shared Horus theme primitives are used; Arabic RTL + Dark and compact/expanded render paths have widget coverage. Interactive controls use at least 48-pixel constraints where custom constraints are applied, and status labels include text/icons rather than color alone.

## Save/error behavior

Saving is explicit and server-confirmed. Dirty values remain in the editor on validation or network failure. Submit prevents duplicate taps, confirms intent, flushes unsaved edits, and only then invokes the atomic server Submit operation. Safe localized errors replace database/RPC detail. There is no offline-success queue. Device screen-reader, physical keyboard, and runtime visual certification were not performed; see test report.
