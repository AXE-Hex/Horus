# HORUS — Detailed 37-Phase Master Implementation Plan

**Language:** English-only engineering documentation. **Project:** HORUS only. **Date:** 2026-10-26.
**Source:** Approved stage taxonomy, documented role/function inventory, requirements logs, and known historical audits. This English implementation guide replaces the Arabic-language phase document in this handoff; it does not claim to be a certified literal translation of the original document.
**Status:** Task planning baseline, not an assertion of live implementation or institutional policy approval.

## Global delivery constraints

1. Begin with UX review and targeted UI improvements, then foundations, Flutter architecture and adaptive design, then academic and service systems.
2. Run P0 security validation in parallel from the first phase. No private-data workflow may use unverified authorization.
3. Preserve Flutter, Riverpod 3, GoRouter, Supabase, Slang, and approved HORUS design tokens; do not introduce competing state-management frameworks.
4. Keep communication and engineering documents in English. Maintain the application's existing user-facing localization resources unchanged unless a separately approved feature needs updates.
5. All tasks have stable IDs in `HORUS_TASKS_AND_37_PHASE_SCHEDULE.md`; this plan links phase scope but is not a competing task-status register.
6. Keep regulation disagreements open until an appropriately authorized institution supplies a written interpretation. Never infer approval from design decisions.
7. Use up to three concurrent sub-agents only if available; the supervising agent independently reviews outputs and evidence.
8. New skills require express owner approval. Local source changes may follow the owner's authorized plan; commits, push, deployment and hosted Supabase changes require separately explicit authorization.
9. Archive proven obsolete documents, code and assets safely to the owner's external archival path; preserve original relative paths, hashes, and rollback instructions; do not delete `docs/`.

## Official HORUS design colors

| Token | Hex | Usage |
|---|---|---|
| University Navy | `#081C3B` | Identity, navigation |
| Campus Blue | `#10375F` | Primary actions |
| Heritage Gold | `#D4A849` | Selected and active elements |
| Golden Ochre | `#90651E` | Gold text on light backgrounds |
| Light Canvas | `#F5F7FB` | Light background |
| Dark Canvas | `#071626` | Dark background |
| Light Surface | `#FFFFFF` | Light cards and surfaces |
| Deep Surface | `#11253D` | Dark cards and surfaces |
| Light Ink | `#142943` | Main text in light mode |
| Dark Ice | `#EDF4FB` | Main text in dark mode |

## Seven delivery waves

| Wave | Scope | Phases |
|---|---|---|
| A | Visual Experience and UX | P01–P05 |
| B | Regulation, Security, and Foundations | P06–P10 |
| C | Architecture, Navigation, and Adaptive UI | P11–P15 |
| D | Academic Core | P16–P25 |
| E | Learning, Communications, and Finance | P26–P30 |
| F | Campus, Research, and Quality | P31–P35 |
| G | Operations, Verification, and Release | P36–P37 |

## Stages with implementation scope and verification

### P01 — Screen, Action, and UX Defect Inventory

**Wave:** Visual Experience and UX. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Inventory every real route, screen, action, control, role gate and error state.
- Link observations to files, screenshots, affected roles and reproducible tests.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `UX-01` — Full screen and action inventory

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P02 — Unified HORUS Design System

**Wave:** Visual Experience and UX. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Standardize the ten approved HORUS colors as semantic design tokens without redesigning the brand.
- Specify typography, spacing, elevation, controls, status colors and theme variants.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `UX-02` — Brand identity and design tokens

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P03 — High-Priority Screen Visual Redesign

**Wave:** Visual Experience and UX. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Prioritize welcome, login, home feed, course pages, dashboard and institutional directory.
- Compare phone, tablet, desktop and web without breaking existing workflows.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `VIS-01` — Welcome and public navigation
- `UX-03` — Welcome, login and dashboard redesign
- `UX-04` — Cards, college images and avatars

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P04 — UX Defect Repair and Duplicate-Action Consolidation

**Wave:** Visual Experience and UX. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Remove redundant buttons and destinations, fix back-navigation loops and broken search routes.
- Preserve useful contextual shortcuts and prevent hidden functionality regressions.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `UX-05` — UX issue repair and redundant-action cleanup

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P05 — Post Composer, Media Experience, and Accessible Interaction Design

**Wave:** Visual Experience and UX. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Design mixed text, multi-image, video, link and official-announcement compositions.
- Specify gallery navigation, upload progress, preview, editing and failure recovery.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `SOC-02` — Mixed-media post composer
- `SOC-03` — Post editing and galleries
- `UX-06` — Posts composer and media UX
- `UX-07` — Shared errors, loading and accessibility

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P06 — Regulatory Audit and Institutional Policy Matrix

**Wave:** Regulation, Security, and Foundations. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Scope every policy by institution, faculty, academic program, cohort and version.
- Escalate conflicting credit rules and official interpretations before automated decisions.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `POL-01` — Regulation version registry
- `POL-02` — Credit and curriculum conflicts
- `POL-05` — Institutional approvals and audit

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P07 — Critical Security Remediation and Personal Data Protection

**Wave:** Regulation, Security, and Foundations. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Recheck historic profile-column exposure, RLS, grants, signed file URLs and multi-tenant isolation.
- Fix confirmed P0 exposures before testing with private or production data.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `DB-02` — PostgreSQL authorization and RLS
- `SEC-01` — Private profile data hardening
- `SEC-03` — Sensitive financial/academic workflows
- `SEC-04` — Privacy, retention and legal rights

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P08 — Authentication, Identity, Activation, and Account Recovery

**Wave:** Regulation, Security, and Foundations. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Separate guest, student and employee identity proofing; implement secure reset and session handling.
- Reject self-assigned elevated roles and unverified identity changes.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `VIS-02` — Visitor registration and verification
- `VIS-03` — Student and staff signup claims
- `AUTH-01` — Login and session lifecycle
- `AUTH-02` — Password and account recovery
- `AUTH-03` — Account identity and role claims

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P09 — Role, Permission, and Academic Assignment Matrix

**Wave:** Regulation, Security, and Foundations. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Define role, operation, resource scope, term and valid delegated assignment for all user types.
- Preserve verified multi-role behavior and independently test server-side denial.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `FAC-07` — Faculty profile and office hours
- `DEAN-02` — Advisor appointments
- `ADMIN-01` — Super-admin scope and tenant management
- `ADMIN-02` — Leadership appointment management
- `EXT-02` — Parent/dependent access (approval-gated)
- `AUTH-04` — Profiles and audience visibility
- `AUTH-05` — Settings and device preferences
- `SEC-02` — Identity, roles and privilege boundaries

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P10 — Database, Supabase, Storage, and Service Contracts

**Wave:** Regulation, Security, and Foundations. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Align Flutter repositories, migrations, RPCs, storage policies and server data contracts.
- Validate migrations locally, idempotency, transactional correctness and rollback.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `ADMIN-04` — Feature configuration and operational flags
- `DB-01` — Schema and regulated migrations
- `DB-03` — Secure Storage and media lifecycle
- `DB-04` — Third-party providers and resilience

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P11 — Flutter Architecture, Riverpod, and Clean Code

**Wave:** Architecture, Navigation, and Adaptive UI. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Preserve Riverpod 3 and incrementally separate screen state, use cases, repositories and infrastructure.
- Consolidate provider ownership, avoid new direct client singletons and remove proven dead code safely.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `ARCH-01` — Riverpod 3 standardization
- `ARCH-02` — Feature-first layering and domain rules
- `ARCH-03` — Repository and API boundaries
- `ARCH-04` — Dependency and SDK maintenance

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P12 — Information Architecture, Unified Dashboard, and Navigation

**Wave:** Architecture, Navigation, and Adaptive UI. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Enforce the approved main navigation and one role-adaptive Dashboard.
- Prevent duplicate schedules, duplicate routes, unsupported actions and misleading permissions.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `STU-01` — Student dashboard and priorities
- `FAC-01` — Faculty dashboard and teaching assignments
- `TAS-01` — Teaching assistant dashboard
- `ADV-01` — Advisor dashboard and caseload
- `DEAN-01` — Dean college dashboard
- `HOD-01` — Department dashboard and memberships
- `NAV-01` — Navigation information architecture
- `NAV-02` — GoRouter redirects and deep links
- `NAV-04` — Dashboard and data density

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P13 — Adaptive Layout Architecture and Available-Width Design

**Wave:** Architecture, Navigation, and Adaptive UI. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Use measured width classes and adaptive layout compositions, not stretched mobile-only screens.
- Verify resizing, long text, split-window layouts, orientation and accessibility scaling.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `NAV-03` — Mobile/tablet/desktop adaptation

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P14 — Screen Composition, Profiles, Settings, and Search

**Wave:** Architecture, Navigation, and Adaptive UI. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Consolidate profile, account, settings, search and help destinations.
- Align owner/visitor/employee field visibility and test broken profile-to-message navigation.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `ORG-04` — People search and filters
- `NAV-06` — Search and settings hierarchy

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P15 — Localization, Accessibility, and Cross-Platform Visual Performance

**Wave:** Architecture, Navigation, and Adaptive UI. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Maintain four supported localizations in the app; engineering documentation remains English only.
- Test RTL/LTR, screen readers, reduced motion, keyboard control and responsive rendering.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `NAV-05` — RTL, accessibility and visual platform verification

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P16 — Universities, Colleges, Departments, Programs, and Directory

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Verify institution and faculty rosters, departments, majors, campuses and assigned staff.
- Use authoritative institution data; do not fabricate missing college or staff entries.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `DEAN-04` — College directory and leadership profiles
- `ADMIN-03` — Institution and academic catalog stewardship
- `ORG-01` — University, campus and college hierarchy
- `ORG-02` — College pages and official content
- `ORG-03` — Staff and department directory
- `DB-05` — Official data catalog and import

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P17 — Admissions, Enrollment Identity, and Transfers

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Track admissions application, evidence, eligibility, verified approval, and deferment/transfer.
- Keep applicant and registered-student states distinguishable.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `REG-01` — Admissions and record intake
- `VIS-04` — Applicant progress and documents

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P18 — Course Catalog, Curriculum Regulations, and Academic Plans

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Version official catalog codes, mandatory/optional credit groups and prerequisite rules.
- Block unresolved regulation mappings from automatic degree-progress calculation.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `ADV-03` — Academic plans and interventions
- `POL-03` — Course code and prerequisite reconciliation
- `POL-04` — Academic warning and status rules
- `CRS-01` — Versioned course catalog
- `CRS-02` — Degree plan and graduation matrix
- `CRS-03` — Academic advising plans

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P19 — Course Registration, Advisor Requests, and Seat Allocation

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Implement eligible course selection, review, add/drop/withdrawal, capacity and payment gating.
- Enforce academic advisor and institutional authority only where approved by regulation.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `STU-04` — Course catalog and registration
- `STU-07` — Academic advisor and action plans
- `ADV-02` — Registration request review
- `REG-02` — Enrollment and academic status
- `ENR-01` — Eligibility and credit limits
- `ENR-02` — Enrollment request lifecycle
- `ENR-03` — Section and seat assignment
- `ENR-04` — Add/drop/withdrawal/exceptions

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P20 — Faculty, Teaching Assistants, Academic Groups, and Sections

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Manage leader, professor and assistant assignments per institution/term/course.
- Support bulk eligible student selection, main groups and subsections, and capacity safeguards.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `FAC-02` — Course and lecture management
- `FAC-03` — Teaching groups and bulk student management
- `TAS-02` — Sections and laboratory sessions
- `HOD-02` — Teaching workload assignments
- `EXT-04` — Class representative responsibilities

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P21 — Timetables, Buildings, Rooms, Laboratories, and Facilities

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Publish confirmed student, teaching, assistant and invigilation schedules.
- Prevent venue/instructor/group conflicts and audit equipment bookings and maintenance.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `STU-02` — Daily and weekly timetable
- `DEAN-03` — Timetable coordination
- `HOD-03` — Department scheduling
- `SCH-01` — Class and staff timetables
- `SCH-03` — Buildings, rooms and accessibility
- `SCH-04` — Lab equipment and reservations

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P22 — Attendance, Absence, Excuses, and Conduct Controls

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Record attendance from validated sessions and permitted QR/manual fallback.
- Calculate official hour-based thresholds, excuses, warnings and appeal decisions.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `STU-03` — Attendance and absence
- `TAS-03` — Attendance capture and corrections
- `ATT-01` — Session attendance capture
- `ATT-02` — Absence calculations and thresholds
- `ATT-03` — Excuse and correction workflow
- `ATT-04` — Reporting and exceptions

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P23 — Official Examinations, Control Office, and Invigilation

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Protect exam schedules, invigilation rosters, control office and anonymous grading where applicable.
- Enforce question confidentiality, approved publication and exceptional-case review.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `STU-05` — Examination schedules and grades
- `SCH-02` — Exam and invigilation timetable
- `EXM-01` — Exam calendar and eligibility
- `EXM-02` — Exam materials and anonymous marking
- `EXM-03` — Invigilation and incidents
- `EXM-04` — Approval and appeal workflow

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P24 — Grades, GPA, Academic Records, Graduation, and Appeals

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Calculate official weighted grade outcomes, GPA/CGPA, attempts, transcript and graduation.
- Test exact numeric boundaries and keep unpublished results invisible.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `STU-06` — Academic transcript and progress
- `FAC-05` — Grades and academic publication
- `GRD-01` — Assessment grade composition
- `GRD-02` — GPA and repeat-course calculations
- `GRD-03` — Official transcript and corrections
- `GRD-04` — Degree audit and graduation

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P25 — Student Affairs, Certificates, Records, and Appeals

**Wave:** Academic Core. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Implement administrative requests, official certificates, student records and appeals.
- Track authority, approvals, documents, decision notices and immutable audit evidence.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `STU-10` — Student account and service requests
- `REG-03` — Academic request queues
- `REG-04` — Official academic documents
- `REG-05` — Student service and support
- `GRD-05` — Graduation and alumni records

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P26 — Course Content, Assignments, Online Assessments, and Projects

**Wave:** Learning, Communications, and Finance. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Support course lectures, sections, protected media, assignments and online quizzes.
- Test individual/team submissions, corrections, file access, due dates and grading workflows.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `FAC-04` — Assignments and assessment
- `TAS-04` — Materials and practical assignments
- `CRS-04` — Course-level presentation
- `LMS-01` — Lecture materials and file access
- `LMS-02` — Individual and group assignments
- `LMS-03` — Assessment feedback and moderation
- `LMS-04` — Quizzes and online assessments
- `LMS-05` — Course and capstone projects

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P27 — University Community, Posts, Media, Clubs, and Events

**Wave:** Learning, Communications, and Finance. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Support scoped posts, comments, reactions, media editing, student communities and events.
- Keep official-announcement privileges separate from ordinary posting permission.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `FAC-06` — Faculty announcements and media posts
- `SOC-01` — University feed and targeting
- `SOC-04` — Comments, reactions and sharing
- `SOC-05` — Student clubs, events and forums

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P28 — Direct and Group Messaging, Teams, and Privacy

**Wave:** Learning, Communications, and Finance. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Implement authorized direct, course and project conversations with attachments and reactions.
- Verify realtime reconnect, unread state, privacy, search, read receipts and scoped access.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `TAS-05` — Student communication
- `ADV-04` — Advisor communications
- `MSG-01` — Direct and multi-role conversations
- `MSG-02` — Course, group and project messaging
- `MSG-03` — Realtime sync and delivery states
- `MSG-04` — Replies, reactions and message edits
- `MSG-05` — Media, audio and downloads
- `MSG-06` — Message retention and export

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P29 — Notifications, Calendar, Institutional Alerts, and Emergencies

**Wave:** Learning, Communications, and Finance. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Route true push and in-app notices for classes, exams, messages, decisions and emergencies.
- Separate delivery, reading and formal acknowledgment, and retry failures without duplication.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `NTF-01` — Device notifications and consent
- `NTF-02` — Academic and course reminders
- `NTF-03` — Official decisions and read acknowledgment
- `NTF-04` — Shared calendar and events
- `NTF-05` — Emergency and maintenance notices

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P30 — Finance, Invoices, Payments, Credit Balances, and Refunds

**Wave:** Learning, Communications, and Finance. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Manage verified tuition, registration fees, credits, payment methods and invoices.
- Prevent duplicate charges and refund actions, and require confirmation from payment providers.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `STU-08` — Invoices, payments and credits
- `ENR-05` — Payment-gated registration
- `FIN-01` — Fees, student balance and invoicing
- `FIN-02` — Payment collection and reconciliation
- `FIN-03` — Refunds, waivers and financial appeals
- `FIN-04` — Financial history and PDF receipts

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P31 — University Library, References, and Licensed Digital Content

**Wave:** Campus, Research, and Quality. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Manage catalog titles, copies, reservations, borrowing, renewals and licensed materials.
- Enforce librarian roles, physical handoff and digital licensing policies.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `LIB-01` — Library catalog and holdings
- `LIB-02` — Loans, returns and renewals
- `LIB-03` — Reservations and digital access
- `LIB-04` — Librarian operational workspace

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P32 — Campus Services, ID, Housing, Transport, Safety, and Support

**Wave:** Campus, Research, and Quality. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Implement verified digital ID, map, transit, dormitory, lost-property and student support.
- Keep sensitive welfare services private and emergency notices authoritative.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `STU-09` — Digital student identification
- `EXT-05` — Dorm and safety operational roles
- `CAMP-01` — Digital campus ID and access
- `CAMP-02` — Housing applications and room allocation
- `CAMP-03` — Transport and campus map
- `CAMP-04` — Lost property, maintenance and safety
- `CAMP-05` — Student wellbeing and support center

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P33 — Field Training, Careers, Alumni, and Verified Employers

**Wave:** Campus, Research, and Quality. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Link field training supervisors and hours to academic policies and verified companies.
- Protect student applications, employment status, alumni and recruiter data.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `EXT-01` — Alumni access and privacy
- `EXT-03` — Recruiter company access (approval-gated)
- `CAREER-01` — Approved field training programs
- `CAREER-02` — Employer onboarding and verification
- `CAREER-03` — Student career profile and applications
- `CAREER-04` — Alumni opportunities and mentorship

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P34 — Research, Grants, Ethics, and Intellectual Property

**Wave:** Campus, Research, and Quality. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Support research proposals, approvals, ethics, documents, grants and conflicts of interest.
- Enforce project confidentiality, intellectual-property policy and finance approvals.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `RES-01` — Research proposal and ethics approval
- `RES-02` — Research teams and project repository
- `RES-03` — Research grants and budgets

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P35 — Institutional Quality, Evaluation, and Administrative Reporting

**Wave:** Campus, Research, and Quality. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Collect privacy-safe feedback, anonymous aggregates, quality actions and approved reports.
- Avoid deanonymization and require valid institutional audiences and release windows.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `DEAN-05` — Dean academic reports and approvals
- `HOD-04` — Department reporting and plans
- `RES-04` — Academic quality surveys
- `RES-05` — Quality dashboards and institutional reporting

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P36 — Operational Reliability, Monitoring, Recovery, and Incident Response

**Wave:** Operations, Verification, and Release. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Measure service health, durable outbox delivery, backup restores, RPO/RTO and maintenance.
- Conduct repeatable incident drills, rate limiting and multi-environment rollback checks.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `ADMIN-05` — Support, safety and audit oversight
- `SEC-05` — Security incident and vulnerability response
- `OPS-01` — Application performance and network
- `OPS-02` — Realtime and subscription lifecycle
- `OPS-03` — Error monitoring and privacy-safe logs
- `OPS-04` — Backup, recovery and maintenance

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

### P37 — End-to-End Acceptance, Device Testing, Releases, and Deployment

**Wave:** Operations, Verification, and Release. **Initial status:** UNVERIFIED (until live-repository inspection).

**Specific requirements:**
- Verify each supported role, device class, build, translation, permissions and critical journey.
- Require traceable tests, security sign-off, release evidence and explicit publishing approval.
- Preserve existing role-specific behavior; record source links, dependent rules, and test coverage in the canonical task register.

**Linked work packages:**
- `QA-01` — Test inventory and realistic coverage
- `QA-02` — Automated quality and platform builds
- `QA-03` — Real-device and integration acceptance
- `QA-04` — Security and policy release gate
- `QA-05` — Documentation, Git and publishing

**Phase exit criteria:** Verified implementation behavior; negative authorization/security checks for affected paths; responsive phone/tablet/desktop/web coverage when applicable; migration or data-policy approval where needed; test evidence recorded in the canonical Markdown register. Unresolved blockers remain visible and may not be marked DONE.

## Critical dependencies and readiness gates

- Regulatory approvals (P06/P18) gate authoritative enrollment, grading, advancement and graduation decisions (P19/P22–P25).
- Verified role/scope authorization (P07/P09) gates protected profiles, staff controls, messaging, financial actions and all student records.
- Backend contracts (P10) gate transactional functions and realtime synchronization in subsequent stages.
- Reusable design rules (P02/P13) are propagated to all later screens; no one-off widgets duplicating shared controls.
- Finance (P30) must supply genuinely confirmed payment outcome before institutional enrollment policies may depend on payment.
- Reliability checks (P36) are built continuously; P37 adds full regression, real device checks, and release approval, not the first tests.

## Important historic findings and open decisions

- Previous source audit reported overly permissive `profiles` column visibility. Revalidate and protect private fields before real-data use.
- The AI faculty 2024 regulation had documented conflicts: official degree total 134 versus a conditional 137 detail-sum; foundation-science 27 versus 30; mandatory/elective category distribution; conflicting suspension clauses; and inconsistent course codes.
- These are open institutional policy conflicts, not engineering choices. Keep relevant automated calculations blocked until written authorized resolution.
- Source checklists include 130 original requirement records and 24 extension records; 376 product decisions have been discussed but individual source mapping for some earlier decisions was not fully recovered.
- Old bugs included Professor Dashboard access denial, broken search and navigation, password-recovery unavailability, inconsistent mixed-media posts, image gallery traversal and profile-to-message navigation. Reproduce before diagnosis.
- Archived or retired work is not equivalent to deleted history; preserve traceability.

## Engineering quality gate per task

1. Verify the live baseline (files, Git status, routing, data access, and actual code contracts).
2. Record task IDs, scenario, permissions, expected outcome, test levels, and dependencies.
3. Implement the smallest safe change; keep the existing feature alive.
4. Verify success, denial, boundary, error, stale-state, device-width, and rollback scenarios relevant to the change.
5. The main agent reviews delegated changes and traces tests to the acceptance criteria.
6. Update only one canonical task-status source and report DONE/PARTIAL/BLOCKED truthfully.
