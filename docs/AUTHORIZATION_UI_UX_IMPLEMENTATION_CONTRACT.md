# HORUS — Complete Screen Inventory, Missing Screens, and UI/UX Modernization Contract

**Status:** Owner-requested implementation scope; mandatory companion to `START_HORUS_AUTHORIZATION_EXECUTION.md`.

## 1. Objective and approval boundaries

The owner explicitly authorizes Codex to **inspect and improve the current HORUS screen system** and **implement genuinely missing, required screens, dialogs, sheets, and controls** while delivering the new academic authorization system. This includes the existing app UI—not merely the Dean's authorization dashboard—when a screen has a demonstrated permission integration, workflow, usability, responsiveness, accessibility, navigation, or shared design-system defect. Implement real code and tests, not mockups or general recommendations.

This expands the prior prohibition on unrelated screen redesign **only to existing-screen UX/quality modernization and screens necessary to complete a documented, approved user workflow**. It does NOT authorize speculative modules, unapproved academic powers, unapproved backend contracts, large unrelated feature additions, or live deployment. Where unrelated product functionality is incomplete, preserve it rather than silently finishing it. Assess screen completeness by actual user tasks and approved policies, not by a desired screen count.

## 2. Enumerate ALL real screens and discover missing experiences

Perform a live repository-wide inventory across Flutter GoRouter routes, shell branches, pages, screens, dialogs, sheets, overlays, embedded content, menus, row actions, notifications, background/deep-link re-entry, relevant tests, and existing design tokens. Do not trust historical page-count catalogs as current facts. Inspect the app's source of truth for route structure, including intentionally hidden but still present pages.

For **each active screen or entry point**, record:

- Stable route/path/screen ID; Flutter source and provider/repository files; owning feature; existing/new/hidden/deprecated status.
- User purpose and complete journey: entry, navigation, view/filters, create/edit/review/approve/revoke, confirmation, result, Back/cancel, restore, exit; all reachable tabs/forms/buttons/data actions.
- Real role/appointment/relationship and verified resource-specific capability requirements per action; server endpoint (RPC/RLS/Storage/Realtime) and current protection evidence.
- Relevant 443-key authorization mapping, and separately the disabled candidate keys and resource-local roles (never infer approval).
- Data states, null/empty/loading/denied/expired/revoked/offline/error/success, mutation-in-flight, retry, stale results, duplicate taps, account/context changes, private draft lifecycle.
- Material 3 shared components/design tokens, Slang resource keys/locale parity, responsive layouts, keyboard/focus/screen-reader support and navigation.
- Missing screens or controls required to finish an **approved** workflow; broken/duplicate/unused routes; usability and visual defects; proposed small reusable components.
- Baseline tests/screenshots and acceptance criteria; current status **NOT_INSPECTED / COMPLIANT_UNCHANGED / NEEDS_FIX / VERIFIED_FIXED / BLOCKED_AUTHORITY / NOT_APPLICABLE** with evidence. These statuses are evidence only; the canonical Markdown tracker remains the single task-status authority.

Create/update one noncompeting evidence-only `docs/audits/academic_authorization/UI_SCREEN_ACTION_COVERAGE.csv`, with exact source paths, route IDs, applicable permission keys, required endpoint policy, inspection/test results and references. Synchronize newly discovered work to unique `AUTH-H13-UI-*` tasks in the existing `planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md`, not another live tracker.

## 3. Mandatory functional surfaces: implement or safely reconcile

Do not blindly add a duplicate page when a working, appropriately placed equivalent already exists. Reuse and improve existing screens first. The following are **required user journeys when their authority and backend contract are verified**; if the authority is still unverified, build safe read-only or inactive UI states as justified, but do not expose effectful operations.

| Work area / surface | Minimum complete workflow |
|---|---|
| My Access | Self-only effective permissions grouped by domain/resource, provenance, expiration, restrictions; current requests and safe request initiation |
| Academic Access Management | Faculty/department-scoped entry in the existing university/faculty management area; summary, safe navigation, pending approvals and recent audit |
| Institution/Rank Policy | Verified appointments, role/assignment policy view; authorized proposal/review/activate flows with versioning and approval separation |
| People / Member Directory | Scoped search, filters, pagination, accessible person detail, verified memberships and appointments, protected personal data |
| Individual Grants | Active, pending, expiring, suspended and revoked grants for one subject in an exact resource context |
| Grant/Restriction Wizard | Target, exact permission and scope, term, reason, preview, approval chain, safe confirmation; no implicit self-grants |
| Requests | My requests, exact requested action/resource, submission, status, cancel/revise allowed only in supported state |
| Review/Approval Inbox | Independent approver workflow: review evidence, conflict check, decision, idempotent issue, denial reason and audit receipt |
| Templates | View/version/propose reusable permission templates; no entitlement until approved issuance |
| Temporary Grants | Start/end, expiry and revoke, renewal request with reapproval; status and history |
| Delegation / Acting Office | Eligible grantor/recipient, constrained scope, handover and revocation; no delegated escalation beyond verified authority |
| Access Preview | Read-only evaluator for exact actor/action/resource with safe redacted explanation; never effects or private-data inspection |
| Audit History | Restricted filtered ledger of grant, review, revoke and use decisions; no secrets/private messages exposed |
| Conflicts / Restrictions | Explain disallowed self-approval, separation of duties, disqualifying conflicts and legal restrictions safely |
| Resource-local Roles | For groups/projects/channels: clear scope and membership view; only activate management controls after exact candidate authority approval |
| Course & Section Screens | Instructor, TA, student, head/office capabilities per actual course/section/resource, including controls and data projections |
| Grades, Exams, Attendance | Strict role, assignment, release-state and independent-review gates across screen, field, submit, export and backend mutation |
| Feed, Posts, Announcements | Author, edit, review, publish, official announcement and audience selection workflow with authorized scope |
| Groups, Tasks, Projects | Membership, ownership, team resources, request/approve/assign actions only when approved contracts exist |
| Messaging and Attachments | Preserve private chat and media permissions, device-lock, identity isolation, download/share restrictions and pending actions |
| Direct Links, Notifications, Restored Views | Safe auth/resource revalidation before content display or action; Back/redirect semantics without loops |
| Error, Empty and Denied States | Safe retry, request-access (only if eligible), expired grant, no resource, offline, missing authority and revocation states |

**Not one page per permission:** A permission may govern a route, tab, component, field, button, row, action, projection or background operation. Missing screen discovery is grounded in a *real approved user journey and supported server contract*, not invented from each of the 443 keys. Explicitly preserve `BLOCKED_AUTHORITY` or `NOT_IMPLEMENTED` for unapproved workflows.

## 4. Modernize the complete existing screen system

After baseline inventory, perform a systematic **actual-source UX improvement pass** across every applicable existing screen (including screens unrelated to the permission manager where improvements are needed for a coherent system). Do not convert a discovery report into signoff; fix tested defects and preserve compliant screens unchanged.

**Structure and navigation**

- Use the **current live canonical HORUS navigation and user instructions**; do not revive historical five-tab or More-page recommendations merely because they appear in old documents. Profile-only identity in the top bar; search, notifications and help where established, with mobile logo if canonical. Sidebar items should be collapsible where appropriate, and dashboard content must not duplicate navigational surfaces. Keep existing route semantics and a usable Back action on every applicable view.
- Permission administration must be nested under existing University/Faculty management, with contextual entry points for staff; do not add a redundant global primary destination. Keep chat full-screen and preserve chat state when leaving/returning.
- Validate deep links, Back stacks, browser refresh, account switching, split-panel views, restoration, modal covering routes, route-owner disposal and permission revocation without visible private-data flashes.

**Design system and visual quality**

- Reuse Material 3 theme/tokens, spacing/typography/iconography, shared widgets and centralized color palette. Improve inconsistent layouts and crowded/empty spaces; hide empty modules and unsupported actions instead of showing fake placeholders. Avoid unnecessary duplicated cards, ornamental bars, nested scroll traps and redundant controls.
- Make meaningful action hierarchy and state feedback consistent: destructive confirmations, loading/disabled states, snackbars, progress, forms, uploads, retries, table/filter pagination and bulk actions. Preserve users' work during safe same-account auth refresh; clear private content when actual owner/scope changes.
- Reuse and improve existing high-quality widgets before introducing general-purpose abstractions. Keep feature-first architecture and no giant monolithic screen implementations; extract subcomponents only where they remove actual duplication or improve independent testing.

**Responsive, localization and accessibility**

- Support phone, tablet and desktop/windowed Web/Linux, using current design breakpoints rather than arbitrary new constants. Test narrow 320/360 px widths, intermediate/tablet and desktop wide/split layouts; large text (at least 200%), both light/dark themes and Arabic RTL / English LTR.
- Use Slang for every new user-facing string; audit all enabled locale resources, interpolation, pluralization and RTL icon/direction behavior. No raw hard-coded visible strings in production widgets.
- Keyboard and focus order, accessible names/semantics, error announcements, touch target sizing, contrast, reduced-motion preferences where applicable, screen-reader paths, validation messages and form restoration must remain usable. Record what was actually tested; do not falsely claim physical assistive-technology verification.

**Data and capability consistency**

- Riverpod **3 only** for app/feature state; typed models, repositories, DI, immutable scoped state and canonical authenticated-identity/scope owners. Avoid duplicate independent state caches and redundant reads. Do not implement BLoC/Cubit or a parallel capability engine.
- Deny/hide/revalidate under loading, expired grant, changed permission, college/department/course switch, signed out, scope round-trip, late responses, duplicated taps and failure/retry. No privileged data display before fresh capability checks. Client gating is UX only: all sensitive effects must be verified by server-side policy.
- For each user-visible control, verify actual functional behavior, authorization, data flow, error, loading, cancel, retry and undo/rollback where supported. A visible enabled button must have a real, tested action; otherwise hide or explicitly mark unavailable and do not advertise it as complete.

## 5. Source-level implementation workflow (not a redesign proposal)

1. Inspect every existing page, route, widget, relevant design token, and authorization-specific action against the live source and specs. Establish baseline with evidence. Treat hidden routes and orphan pages as findings, not deletion authorization.
2. Build and publish to the audit evidence file a complete **screen-to-action-to-permission-to-backend map**; record exact missing screens, gaps, and preservation constraints. Link each justified new screen to a real policy-backed journey.
3. In dependency order, finish backend contracts locally and their RLS/RPC tests, then implement new screens or fix existing screens. For missing authority, keep sensitive features deny-first while implementing independent safe work.
4. For each batch, implement production Dart + Slang resources + providers/repositories + routes + guards + regression tests. Retain existing widget behavior and test existing user navigation. Avoid unrelated backend changes or newly invented role powers.
5. Run focused widget/integration tests with **actual taps, navigation, scrolling, layout, RTL, theme, 200% font, negative access, same-account refresh, cross-account switch, slow response and cancellation**. Add appropriate golden/screenshot checks with stable fixtures when supported. Re-run platform build/analysis/lints and local SQL/policy tests for affected security endpoints.
6. Update the canonical tracker with actual changed paths and test evidence. Report **screens discovered / audited / compliant unchanged / corrected and verified / new and verified / missing and blocked**, and action-level coverage for all 443 keys. Preserve ongoing V4 work and prior verification.
7. Repeat until every existing applicable screen is inspected, every verified violation corrected, and every approved required workflow has a working screen/control and server-backed authorization test; explicitly keep unapproved authority and unsupported product features blocked.

## 6. Acceptance matrix per screen / journey

A screen or control is `VERIFIED_DONE` only when all applicable conditions hold:

- Source route, owning feature, screen/widget and action list are inventoried and reconcile with the current app, not historical assumptions.
- Accessible route/back/deep link and UI action tests pass in permitted and forbidden states; client does not reveal privileged content on loading or stale claims.
- Exact action and resource are server-authorized; denial, revocation, expiry, cross-faculty and crafted/direct API cases are tested locally (with mock vs live boundaries clearly identified).
- Responsive phone/tablet/desktop behavior, RTL/LTR, light/dark, 200% text, basic keyboard/focus/semantics and empty/error/loading states pass relevant tests.
- All controls perform supported actions, preserve important drafts when appropriate, avoid duplicate submits and stale async effects, and show correctly localized outcomes.
- Existing messaging, media, uploads, schedule and academic workflows retain behavior, test evidence and security protections.
- Required screens absent from the app have actually been implemented with typed providers/repositories/DI/GoRouter/Slang, not just sketched; optional/unapproved screens never silently become active.
- No false global architecture/technology closure based only on UI tests. Record actual source checks, fixtures, test results, remaining gaps and blocked institutional decisions.

## 7. Where to execute in H13

- **H13-00/01:** Inventory all screens, routes, controls and candidate missing journeys; map current navigation and existing design system; record baseline.
- **H13-02–09:** Keep user journeys and missing-screen acceptance criteria aligned with actual authority/data contracts; don't implement an unsafe frontend first.
- **H13-10–15:** Implement authorization management screens and all permission-related functionality in existing academic surfaces; build missing screens where justified, improve existing ones comprehensively.
- **H13-16–18:** Full live-screen UX modernization and end-to-end route/action/permission audit, state lifecycle, responsiveness, a11y, localization, consistency and restoration.
- **H13-19–21:** UI/server integrated negative tests, safe shadow rollout/readiness audit, human policy signoffs, release gate and preservation of V4 checkpoint. No hosted changes or deployments without separate consent.

**Instruction:** Begin UI inventory at H13-00 while initiating safe authorization backend tasks. Continue iterating on authorized UI improvements throughout implementation rather than treating screen work as a final cosmetic phase.
