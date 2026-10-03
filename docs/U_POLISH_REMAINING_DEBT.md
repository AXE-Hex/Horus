# U-POLISH Remaining Debt

## Visual status

University is classified **MINOR_DEBT**, no longer `MAJOR_DEBT`. Directory/detail and academic read surfaces received the closure treatment; a small set of legacy layout and localization candidates remains documented. The available evidence is source/widget-level and does not include device visual certification.

## Preserved product debt

- **S2:** final Transcript/GPA semantics, academic-progress calculations, and GPA-triggered Action Plan behavior remain future work. Current read surfaces do not fabricate status or progress values.
- **S3:** exam planning, seat allocation, publication, and conflict workflows remain future work. The current exam schedule is read-only and does not invent rooms or seats.
- **Backend/product decision:** payment provider integration, invoice export, and staff-rating persistence remain unavailable. Related UI does not report false success; unsupported rating comment/submission is disabled.
- **Presentation debt:** Registration and Schedule Builder preserve older field/card structures and have 33 candidates from a narrow literal-copy scan. Their S1 business logic and backend paths were not changed.
- **Legacy styling:** timetable and subject-analysis screens retain raw one-off visual values not safely replaced in this bounded pass. These are `DOCUMENTED_DEBT`, with subject/grade semantics remaining S2-bound.
- **Accessibility runtime:** no attached device or assistive-technology session was available. Source/widget accessibility checks are partial, not runtime certification.
- **Device/runtime visual:** blocked because no device session was available.
- **Direct Supabase UI call:** the known presentation call is outside University in Profile / More; left untouched as requested.

No DB/schema, production, RBAC/RLS, S1 behavior, S2 behavior, or S3 behavior changed. No dashboard/domain was added.
