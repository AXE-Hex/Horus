# UI-A1 Migration Sequence

This is a risk-ordered implementation plan only. It does not authorize any code changes in UI-A1.

1. **Resolve `DESIGN_SYSTEM_SOURCE_CONFLICT` deliberately — completed in DS1.** The identical root copy was reconciled into the canonical `docs/DESIGN_SYSTEM.md`; see `DS1_DESIGN_SYSTEM_RECONCILIATION.md`.
2. **DS1 requirements and Design System v2 — foundation established in DS1.** Use `UI_A1_DESIGN_SYSTEM_REQUIREMENTS.md` and `DS1_IMPLEMENTATION_REPORT.md`; the new tokens/components exist, while device/runtime certification remains a separate verification result.
3. **Shared app shell and identity/capability foundation.** Preserve Supabase Auth, active/banned/missing-profile handling, role/permission loading, data scope, error/recovery states, navigation state restoration, and a consistent identity/search/files/media/notification layer.
4. **Primary navigation shell.** Deliver the five stable domains across phone, tablet rail and desktop sidebar using one app identity. Keep the old dashboards/routes as compatibility entry points while destinations migrate.
5. **Profile / More.** Move profile, Digital ID, settings, security, sessions, password, notifications entry and help. This establishes account and support utility without recreating user administration.
6. **Feed.** Migrate feed list/composer/post interactions; explicitly resolve all NO_OP and backend-missing controls; define course-announcement surfacing without duplicate ownership.
7. **Messages.** Unify conversation list/thread and professor/TA chat on shared thread IDs, attachment ownership, unread/read semantics, and feature-data Realtime.
8. **Courses list and Course Workspace.** Establish course identity/deep links, then migrate course people/groups/TA management, attendance, materials/files and course-scoped grade/schedule/post views. Preserve global academic records in University.
9. **University service hierarchy.** Migrate registration (S1 complete source behavior remains authoritative), transcript/results/progress, timetable/exams, invoices/payment presentation, advising, directory and institutional services.
10. **University operations.** Move schedule builder, advisor/registration approvals and other leadership/registrar workflows with existing permission/scope and backend auth checks.
11. **Dashboard parity checkpoint, then remove legacy dashboard surfaces.** Verify each dashboard function/action/data path against the parity matrix, role contract, and regression suite. Remove dashboard destinations only after zero lost capabilities and a migration decision for every no-op/placeholder.
12. **Orphan/route cleanup.** Replace extra-only entity routes with stable IDs/fetch-by-ID, add missing product entry points, preserve deep-link fallback and guards, then retire merged/legacy routes after parity.
13. **Final regression and runtime certification.** Cross-role action tests, route/deep-link tests, database/RLS/RPC tests, Arabic/English RTL/LTR, light/dark, mobile/tablet/desktop and representative runtime journeys. The A0C visual runtime block must be revisited in an environment with device/desktop access.

## Gate per phase

A phase is complete only when the owning screen/action IDs, permissions, backend path, failure states, payload/deep-link behavior and test mapping reach parity. UI-only or broken actions remain disabled/debt until their own explicit completion decision. No screen deletion is implied by this plan.
