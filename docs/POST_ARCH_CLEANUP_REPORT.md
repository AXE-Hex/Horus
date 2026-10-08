# POST-ARCH Cleanup Report

## Changes

- Removed unreferenced `HorusAdaptiveScaffold`, a second shell implementation with no production consumers. Replaced its old Home/Forums tests with active `HorusAppShell` tests at seven representative widths.
- Reduced full-screen login and shared auth/startup background blur from sigma 80 to 24 and respected system reduced motion in those repeated animations.
- Replaced raw async exception strings on Specialization Projects, College Departments, Dean Advisor Assignment, and Exam Schedule with safe localized error states and retry/invalidation.
- Replaced the blank no-user Courses empty title with localized copy.
- Updated About product name/description away from “Horus Portal” in Arabic, English, German, and Chinese.
- Kept the existing Specialization Projects Details affordance disabled while its documented backend/product debt remains.
- Added exact post-cleanup debt, route, UX, visual, accessibility, and performance reports plus machine evidence.

## Architecture and behavior boundaries

The five domains and primary order did not change. No route was removed or renamed; dashboard compatibility redirects and payload contracts remain. No permission, auth guard, provider query contract, repository behavior, registration logic, database/schema, production endpoint, or user-account administration UI was changed. S2 and S3 remain unstarted.

## Unchanged debt

University’s broader legacy styling and S1 Schedule Builder size were not mass-refactored. Message/Feed/Course backend limitations, the profile editing Supabase boundary, documented placeholder values, route payload requirements, and runtime visual/accessibility checks remain listed in `POST_ARCH_FINAL_DEBT.md`.
