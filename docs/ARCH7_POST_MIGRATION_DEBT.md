# ARCH-7 Post-Migration Debt

This report separates retained product limitations from completed architecture work. ARCH-7 adds no S2 or S3 business behavior.

## S2

- Final grading scale, repeated-attempt GPA, FR/F/ABS handling, publication/review workflow, authoritative transcript computation, and academic progress/action-plan semantics remain future S2.
- Current grade, transcript, subject-results, progress and action-plan screens remain existing compatibility behavior; legacy fields are not treated as authoritative.

## S3

- Staff attendance recording, session timing, absence thresholds/deprivation, server-time enforcement, and attendance publication remain future S3.
- Exam drafting/publication, room/seat assignment, student distribution, approval, and conflict workflow remain future S3. Existing read-only exam schedule and its documented fallback values remain as-is.

## Messages

- Forums remain a real-data, read-only list while forum-thread versus conversation semantics remain a product decision.
- Message attachment uploads, search, presence, delivery/read receipts, and course association remain unsupported as recorded by ARCH-4.

## Feed

- Search, filters, non-author actions, and sharing remain disabled/documented per ARCH-3. No feature-data Realtime was added.

## Courses

- Course Workspace group and TA managers retain their current profile-wide scope limitation and required legacy payload.
- Group announcement preparation and shared-file open/download remain incomplete.
- Assignments and course-linked chat are not implemented; S2/S3 grade/attendance/exam behavior remains bounded to its own phase.

## University

- Invoice PDF/payment actions have no trusted backend/provider path.
- Staff rating submission remains a disabled local form pending product/backend decision.
- Specialization project detail, exam calendar/map controls remain documented no-ops.
- Payload-dependent college/staff routes keep current recovery behavior.
- Final leadership/management visual consolidation remains future post-migration polish; current scoped operations still use their existing screens.

## Profile / More

- Existing settings support/feedback affordances and session revocation limitations remain as documented in ARCH-2.
- Digital ID contains source-audited placeholder identity attributes; these are not represented as authoritative credentials.

## Backend/Product Decisions

- Decide whether to implement invoice export/payment, staff ratings, forum threads, course-group announcement preparation, file open/download, and urgent institutional announcements.
- Product decision: dashboard-only professor KPI aggregation has no selected-course scope; dashboard-only urgent-news callback had no action contract and was retired.
- User/account administration remains excluded.

## Accessibility Runtime

- No attached device is available for screen-reader, keyboard-on-device, or visual verification. Widget-level semantics/responsive tests remain source evidence only.

## Performance Runtime

- No device/browser profiling was performed during ARCH-7. The removed dashboard sliver/card trees are no longer active; remaining workflow performance limitations are not certified.

## Visual/Style Debt

- Dashboard-only raw styling code was removed with those surfaces. Existing advisor, assignment, Schedule Builder, group, and TA workflow screens were not rewritten and retain the measured style debt in ARCH7_MANAGEMENT_STYLE_DEBT.md.
- ARCH-6's 41-file University detail style debt remains unchanged.
