# ARCH-5 Courses Functional Parity

The A1 Courses scope is five screens (ACAD-003, ACAD-004, ACAD-008, ACAD-009, ACAD-011) and 28 action records. All 28 have an explicit ARCH-5 result in `docs/evidence/arch5/courses_migration.json`; actions that remain on a compatibility route or are still non-working are not counted as migrated behavior.

- ACAD-003: course-filtered student attendance read and local page navigation work in the workspace. Legacy `/attendance` is retained. Staff attendance actions are not implemented here.
- ACAD-004: list/catalog and workspace entry are migrated. Enrollment itself remains the existing University workflow.
- ACAD-008: selected-course workspace has a permission-gated link to existing group management, but that legacy view's professor profile scope is broader than the selected course. ACAD-008-A005 remains backend-missing debt per UI-A1.
- ACAD-009: permission-gated route to existing TA management preserves existing add/remove workflow and required route payload; it is not presented as selected-course scoped. Backend row-scope limitation remains documented.
- ACAD-011: announcements and upload have real workspace surfaces. Existing dashboard callbacks A001 (view-all), A003 (urgent news), and A010 (shared-files row) remain no-op debt on the retained legacy route. A005 is already ARCH-4 Messages compatibility and has no course relationship. A007/A008 remain University work for ARCH-6. A006/A011/A012 are callback-forwarding nodes, not standalone product operations. Dashboard aggregate statistics are not recreated as workspace KPIs.

Dashboard course capability status is 3 fully moved/merged, 6 partial with explicit legacy scope/debt, and 1 capability not migrated pending a product decision; see `docs/evidence/arch5/dashboard_course_parity.json`.
