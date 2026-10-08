# POST-ARCH Final Debt Baseline

This is the source and widget-test baseline before S2. It preserves the ARCH-7 capability/action reconciliation; no feature debt is claimed as implemented by visual cleanup.

## S2

- Authoritative grade scale, repeated-attempt GPA and FR/F/ABS semantics.
- Transcript computation, academic progress, recovery/action plan, and grade review/publication.

## S3

- Attendance session timing, authoritative attendance, absence thresholds/deprivation and enforcement.
- Exam drafts, publication, rooms/seats, student distribution and conflict workflows.

## Feed

- Search/filter/share and non-author post capabilities remain ARCH-3 backend/product debt. No Feed content Realtime was added.

## Messages

- Attachments, search, presence, delivery/read receipts, and course association remain unsupported as ARCH-4 documents them. Forums remain read-only pending semantics.

## Courses

- Assignments are not backed by a current workflow. Group/TA views preserve profile-wide scope limitations and legacy payload requirements. Shared file open/download and course-linked conversation data are incomplete.

## University

- Legacy detail styling remains extensive. Invoice PDF/payment, staff rating, specialization project details, and exam map/calendar controls retain their documented debt. Placeholder/future grade, progress, transcript and exam fields are not made authoritative by this phase.

## Profile / More

- Profile editing still makes two presentation-layer RPC calls in `profile_editing_sections.dart`; extraction remains documented debt. Session revocation limitations and non-authoritative Digital ID attributes remain.

## Backend/Product Decisions

- Decide on invoice export/payment, staff ratings, forum thread/conversation meaning, course-group announcement preparation, shared file opening/downloading, and institutional announcement audience/workflow.
- Current source audit identified **9** retained surfaces with source-audited placeholder values/actions out of the original 11: progress requirements, course instructor absence, exam room/seat fallback, legacy subject-result scale, legacy transcript transformation, invoice export/payment, disabled rating form, local settings/support/test-notification affordances, and Digital ID attributes. Forums’ hardcoded placeholder counts were removed in ARCH-4; the dashboard ID-summary source was removed in ARCH-7. A0C identified no synthetic/mock runtime data sets; this count refers to placeholder values alongside real or local behavior.

## Accessibility Runtime

- Screen reader, keyboard, and full visual verification on a device/browser remain blocked by the execution environment. Widget source coverage is not runtime certification.

## Performance Runtime

- No frame-time, memory, network, or GPU profiling was run. Sigma-80 full-screen effects were reduced to sigma 24; runtime cost remains unmeasured.

## Style

- Raw source counts changed from 1,795 to 1,782 occurrences across the selected constructors/references. Remaining debt is concentrated in University, Auth/System, Profile identity, and shared legacy styles; see `POST_ARCH_RAW_STYLE_DEBT.md`.

## Routing Compatibility

- Four guarded redirects remain for `/dashboard`, `/professor-dashboard`, `/control`, and `/home`. Twenty-seven currently active paths remain temporary pending planned nesting; eleven route-map records require payload state. No route was removed in POST-ARCH.
