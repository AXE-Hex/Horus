
## Current local implementation plan — 2026-10-26

The owner authorized local setup and the start of the 37-phase implementation plan. Existing content below includes historical product/build snapshots; verify source and tests before treating those snapshots as current. No commit, push, deployment or hosted Supabase change is authorized.

- [Sole live Markdown task register](planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md).
- [Historical detailed 37-phase plan](Task_Plan/SOURCE_BASELINE/HORUS_DETAILED_37_PHASE_MASTER_PLAN_EN.md) and [source provenance](Task_Plan/SOURCE_BASELINE/SOURCE_PROVENANCE.md).
- [Planning archive and its limitations](Task_Plan/README.md), [engineering contract](AGENTS.md), and [data governance rules](docs/ai/security/SECURE_DEVELOPMENT.md).

Current source distinguishes historical five-domain ownership, six router branch identities and five visible primary destinations: Home / My Workspace / Courses / Colleges / Messages. Account/settings/notifications are utilities. This documentation integration does not change routes or application behavior.

<!--
  HORUS README
  Product entry point for the Horus University Operating Platform.
  Keep implementation status in planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md and engineering rules in AGENTS.md.
-->

<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&height=220&color=0:071426,45:0B2545,75:B58D3B,100:E0B75B&text=HORUS&fontColor=FFFFFF&fontSize=64&fontAlignY=38&desc=University%20Operating%20Platform&descAlignY=58&descSize=20&animation=fadeIn" width="100%" alt="Horus banner">
</p>

<div align="center">

<img src="assets/images/Logo_light.png" width="155" alt="Horus logo">

<br>

<img src="https://readme-typing-svg.demolab.com?font=Inter&weight=700&size=22&duration=2800&pause=900&color=B58D3B&center=true&vCenter=true&width=900&lines=One+academic+ecosystem.;One+authoritative+backend.;Multiple+institutional+domains.;Built+as+a+platform%2C+not+a+collection+of+screens." alt="Horus animated description">

<br><br>

<a href="https://flutter.dev">
  <img src="https://img.shields.io/badge/Flutter-Client-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
</a>
<a href="https://supabase.com">
  <img src="https://img.shields.io/badge/Supabase-Backend-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase">
</a>
<a href="https://www.postgresql.org">
  <img src="https://img.shields.io/badge/PostgreSQL-Database-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL">
</a>
<a href="https://riverpod.dev">
  <img src="https://img.shields.io/badge/Riverpod-State-0EA5E9?style=for-the-badge&logo=dart&logoColor=white" alt="Riverpod">
</a>

<br>

<img src="https://img.shields.io/badge/Primary%20Domains-5-0B2545?style=flat-square" alt="5 primary product domains">
<img src="https://img.shields.io/badge/DB%20Migrations-27-0B2545?style=flat-square" alt="27 database migrations">
<img src="https://img.shields.io/badge/Storage%20Buckets-4-0B2545?style=flat-square" alt="4 storage buckets">
<img src="https://img.shields.io/badge/CI%2FCD%20Workflows-3-0B2545?style=flat-square" alt="3 CI/CD workflows">
<img src="https://img.shields.io/badge/Engineering%20Rules-60-B58D3B?style=flat-square" alt="Engineering rules">

<br><br>

<img src="https://cdn.simpleicons.org/flutter/02569B" height="34" alt="Flutter">
&nbsp;&nbsp;
<img src="https://cdn.simpleicons.org/dart/0175C2" height="34" alt="Dart">
&nbsp;&nbsp;
<img src="https://cdn.simpleicons.org/supabase/3FCF8E" height="34" alt="Supabase">
&nbsp;&nbsp;
<img src="https://cdn.simpleicons.org/postgresql/4169E1" height="34" alt="PostgreSQL">
&nbsp;&nbsp;
<img src="https://cdn.simpleicons.org/githubactions/2088FF" height="34" alt="GitHub Actions">

<br><br>

<strong>Horus App</strong> · Flutter / Dart<br>
<strong>Horus Backend</strong> · Supabase Auth / PostgreSQL / RLS / Storage / Realtime / RPCs

</div>

---

<div align="center">

### Explore Horus

[**Platform**](#platform-at-a-glance) ·
[**Product Domains**](#product-domains) ·
[**Architecture**](#system-architecture) ·
[**Security**](#security-architecture) ·
[**Backend**](#supabase-backend) ·
[**CI/CD**](#cicd) ·
[**Development**](#local-development) ·
[**Docs**](#documentation-map)

</div>

---

# Platform at a Glance

> [!IMPORTANT]
> **Horus is not a single-purpose student application.**
> It is a university operating platform spanning academic operations, identity, authorization, institutional data, registration, communication, finance, storage, and administrative workflows.

<table>
<tr>
<td width="50%" valign="top">

### 📱 Horus App

The user-facing Flutter client.

- Responsive product UI
- Riverpod application state
- GoRouter navigation
- Slang localization
- Feature-oriented architecture
- Typed repository boundaries
- Permission-aware workflows
- Android / iOS / Web / Desktop scaffolding

</td>
<td width="50%" valign="top">

### 🟩 Horus Backend

The authoritative Supabase backend.

- Supabase Auth
- PostgreSQL
- Canonical RBAC
- Row Level Security
- RPCs / database functions
- Storage access contracts
- Realtime foundations
- Versioned migrations

</td>
</tr>
</table>

The core architectural rule is simple:

> **The app presents workflows. The backend decides truth.**

Identity, data integrity, permissions, privileged operations, academic state, and financial state remain backend-authoritative.

---

# Platform Scale

| Dimension | Repository state |
| :--- | ---: |
| 🧩 Flutter feature domains | **15** |
| 🗃️ Supabase migrations | **23** |
| 📦 Storage buckets with explicit contracts | **4** |
| ⚙️ GitHub Actions workflows | **3** |
| 🖥️ Flutter platform scaffolds | **6** |
| 📜 Engineering constitution sections | **60** |
| 🔐 Authorization model | **RBAC + RLS + scoped RPCs** |
| 🎯 Product source of truth | **docs/PROJECT_GOALS.md** |
| 🧭 Engineering source of truth | **AGENTS.md** |

### Feature domains

<div align="center">

`academic` ·
`auth` ·
`colleges` ·
`enrollment` ·
`feed` ·
`home` ·
`institutional` ·
`messaging` ·
`onboarding` ·
`profiles` ·
`settings` ·
`shared` ·
`splash` ·
`students` ·
`welcome`

</div>

---

# Product Domains

> **Current application:** The active Horus client uses five primary destinations:
> **Feed · Messages · Courses · University · Profile / More**.
> Permissions control available actions and data within those areas. Existing
> dashboard/control URLs are compatibility paths, not separate current products.
> This current five-domain information architecture should not be confused with
> the separately documented, **future-only** Campus/Control application split.
> See `docs/ARCH1_ROUTE_DOMAIN_MAP.md`, `docs/DESIGN_SYSTEM.md`, and the current
> router for the implementation actually present on this branch.

<table>
<tr>
<td width="33%" valign="top">

### 🎓 Academic

- Course catalog
- Enrollment state
- Schedules
- Exam schedules
- Attendance
- Grades
- Transcript
- Academic progress
- Prerequisites
- Office hours

</td>
<td width="33%" valign="top">

### 🪪 Identity

- Authentication
- Session restoration
- Password recovery
- Profile access
- Account preferences
- Session visibility
- Digital ID foundation

</td>
<td width="33%" valign="top">

### 🧭 Registration

- Course selection
- Prerequisite validation
- Section selection
- Registration requests
- Advisor review
- Advisor assignment
- Approval workflows

</td>
</tr>
<tr>
<td width="33%" valign="top">

### 🏛️ Institutional

- Colleges
- Departments
- Leadership
- Academic staff
- Institutional directory
- Department projects
- University information

</td>
<td width="33%" valign="top">

### 💬 Community

- University feed
- Posts
- Comments
- Likes
- Announcements
- Forums
- Conversations
- Notifications

</td>
<td width="33%" valign="top">

### 💳 Finance

- Invoices
- Payment records
- Installment schedules
- Scholarships
- Scholarship applications
- Trusted-backend settlement boundary

</td>
</tr>
<tr>
<td width="33%" valign="top">

### 📚 Library

- Catalog foundations
- Borrowing
- Reservations
- Reading history

</td>
<td width="33%" valign="top">

### 🧪 Online Exams

- Exams
- Questions
- Attempts
- Answers
- Anti-cheat events
- Similarity reports

</td>
<td width="33%" valign="top">

### 🛡️ Platform Services

- RBAC
- RLS
- Storage
- Realtime
- Audit foundations
- CI/CD
- Validation tooling

</td>
</tr>
</table>

> [!NOTE]
> A backend table or migration does **not** automatically mean a complete client feature exists.
> Horus distinguishes between implemented flows, partial flows, backend foundations, and future work in [Canonical task register](planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md).

---

# System Architecture

```mermaid
flowchart TB
    U["Users<br/>Students · Faculty · Leadership · Operations"]

    subgraph APP["HORUS APP · Flutter / Dart"]
        UI["Presentation<br/>Responsive UI · Localization · Accessibility"]
        STATE["Application State<br/>Riverpod · Controllers · Typed State"]
        DOMAIN["Application / Domain Logic<br/>Rules · Validation · Orchestration"]
        REPO["Repositories<br/>Typed Data Contracts"]
        UI --> STATE --> DOMAIN --> REPO
    end

    subgraph BACKEND["HORUS BACKEND · Supabase"]
        AUTH["Auth<br/>Identity · Sessions"]
        DB["PostgreSQL<br/>Academic · Social · Finance · Messaging"]
        SEC["Authorization<br/>RBAC · RLS · Scoped RPCs"]
        STORAGE["Storage<br/>Private + Public Buckets"]
        RT["Realtime<br/>Scoped Subscriptions"]
    end

    U --> UI
    REPO --> AUTH
    REPO --> DB
    REPO --> STORAGE
    REPO --> RT
    SEC --> DB
    AUTH --> SEC
```

### Preferred dependency direction

```text
UI
↓
Riverpod state / controller
↓
Application / domain logic
↓
Repository
↓
Supabase / API / Storage
```

The client is responsible for presentation, interaction, and orchestration.

It is **not** trusted to decide security-sensitive or authoritative institutional state.

---

# Horus App

<div align="center">

<img src="https://img.shields.io/badge/Flutter-Application-02569B?style=for-the-badge&logo=flutter&logoColor=white">
<img src="https://img.shields.io/badge/Dart-Language-0175C2?style=for-the-badge&logo=dart&logoColor=white">
<img src="https://img.shields.io/badge/Riverpod-State-0EA5E9?style=for-the-badge">
<img src="https://img.shields.io/badge/GoRouter-Navigation-5C2D91?style=for-the-badge">

</div>

The Flutter application owns:

- adaptive and responsive presentation;
- navigation;
- localization;
- typed state management;
- client-side validation;
- feature orchestration;
- loading / empty / error UX;
- permission-aware presentation;
- authorized backend calls.

It does **not** own backend truth.

> [!WARNING]
> - Hiding a button is not authorization.
> - Route visibility is not database security.
> - A client cannot grant itself a role, mark an invoice as paid, or widen its own data access.

---

# Supabase Backend

<div align="center">

<img src="https://img.shields.io/badge/Supabase-Platform-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white">
<img src="https://img.shields.io/badge/PostgreSQL-Database-4169E1?style=for-the-badge&logo=postgresql&logoColor=white">
<img src="https://img.shields.io/badge/RLS-Enforced-B58D3B?style=for-the-badge">
<img src="https://img.shields.io/badge/RBAC-Canonical-0B2545?style=for-the-badge">

</div>

Supabase is the authoritative backend foundation for Horus.

## Authentication

Supabase Auth owns identity and session lifecycle:

- sign in;
- sign out;
- session restoration;
- password recovery;
- token lifecycle;
- identity state.

Authentication answers:

> **Who is this user?**

Authorization answers:

> **What is this user allowed to do?**

Horus treats these as separate responsibilities.

## PostgreSQL

The schema is versioned under:

```text
supabase/migrations/
```

The migration history currently covers:

```text
identity
institution
academic
registration
grading
social
messaging
finance
exams
library
system services
functions
triggers
RLS
RBAC hardening
storage access
security remediation
```

The ordered migrations are the database source of truth.

---

# Security Architecture

```mermaid
flowchart LR
    CLIENT["Flutter Client"] --> AUTH["Supabase Auth"]
    CLIENT --> API["Typed Repository Calls"]
    AUTH --> ID["Authenticated Identity"]
    ID --> RBAC["Canonical RBAC"]
    RBAC --> PERM["Permissions"]
    API --> RLS["PostgreSQL RLS"]
    PERM --> RLS
    RLS --> DATA["Authorized Rows / Operations"]
    CLIENT -. never trusted for .-> DATA
```

## Canonical RBAC

```text
role_definitions
user_roles
permissions
role_permissions
```

Roles group capabilities. Permissions authorize actions.

Examples:

```text
grades.read
grades.manage
attendance.manage
courses.manage
finance.read
students.advise
students.assign_advisor
users.manage_roles
```

## Row Level Security

**Client-side permissions are UX. RLS is security.**

Policies may enforce:

- ownership;
- institutional scope;
- college scope;
- department scope;
- course scope;
- student/staff relationships;
- operation type;
- canonical permissions;
- account state;
- guest restrictions.

A modified or malicious client must still fail when attempting unauthorized access.

---

# Storage Architecture

| Bucket | Visibility | Purpose |
| :--- | :---: | :--- |
| 👤 `avatars` | Public read | Profile images |
| 🖼️ `post_media` | Private | Social post media |
| 💬 `chat_media` | Private | Conversation attachments |
| 📚 `course_files` | Private | Course and academic files |

Private access is controlled through ownership, membership, course authorization, metadata contracts, and signed URLs where appropriate.

Full contract:

**[Storage and Realtime rules](docs/ai/backend/STORAGE_REALTIME.md)**

---

# Application Architecture

<details open>
<summary><strong>🧠 State Management — Riverpod</strong></summary>

<br>

Riverpod is the approved application state-management system.

The project uses:

- `flutter_riverpod`;
- `hooks_riverpod`;
- `riverpod_annotation`;
- `riverpod_generator`;
- `riverpod_lint`;
- `flutter_hooks` for widget-local lifecycle concerns.

Horus intentionally avoids mixing multiple competing application state-management systems.

</details>

<details>
<summary><strong>🧭 Navigation — GoRouter</strong></summary>

<br>

Navigation is treated as a contract, not only a screen transition mechanism.

Sensitive routes are expected to remain:

- permission-aware;
- fail-closed;
- deep-link-safe where required;
- compatible with reload/restoration;
- backed by server-side authorization.

</details>

<details>
<summary><strong>🌍 Localization — Slang</strong></summary>

<br>

Localization infrastructure includes:

- Arabic;
- English;
- German;
- Chinese.

Layouts are designed to tolerate RTL, text expansion, interpolation, pluralization, and different language ordering.

Language availability does not imply complete translation parity.

</details>

<details>
<summary><strong>🎨 Design System</strong></summary>

<br>

The design system defines:

- brand identity;
- theme behavior;
- color tokens;
- typography;
- spacing;
- radii;
- elevation;
- semantic states;
- responsive behavior;
- accessibility expectations;
- component foundations;
- motion guidance.

See **[Design rules](docs/ai/frontend/DESIGN.md)**.

</details>

---

# Responsive Product Strategy

<div align="center">

| Compact | Medium | Expanded |
| :---: | :---: | :---: |
| 📱 Phone | 📲 Tablet | 🖥️ Desktop / Wide Web |
| Focused navigation | Adaptive two-pane | Dense institutional workspace |
| Touch-first | Hybrid | Keyboard / pointer aware |

</div>

Horus does not treat responsiveness as scaling one phone screen up and down.

Layouts may change hierarchy, density, panes, navigation, and interaction model according to the form factor.

---

# Platform Targets

<div align="center">

<img src="https://img.shields.io/badge/Android-Target-3DDC84?style=flat-square&logo=android&logoColor=white">
<img src="https://img.shields.io/badge/iOS-Target-000000?style=flat-square&logo=apple&logoColor=white">
<img src="https://img.shields.io/badge/Web-Target-4285F4?style=flat-square&logo=googlechrome&logoColor=white">
<img src="https://img.shields.io/badge/Windows-Target-0078D4?style=flat-square&logo=windows&logoColor=white">
<img src="https://img.shields.io/badge/macOS-Target-000000?style=flat-square&logo=apple&logoColor=white">
<img src="https://img.shields.io/badge/Linux-Target-FCC624?style=flat-square&logo=linux&logoColor=black">

</div>

The repository contains Flutter scaffolding for all six targets.

> [!CAUTION]
> A platform directory does **not** mean that target is production-ready. Current automated build validation is focused primarily on Android and Web; other targets still require target-specific release validation, signing, packaging, and identifiers.

---

# Technology Stack

<div align="center">

| Layer | Technology |
| :--- | :--- |
| 📱 Application | Flutter |
| 🎯 Language | Dart |
| 🧠 State | Riverpod |
| 🪝 Local lifecycle | Flutter Hooks |
| 🧭 Routing | GoRouter |
| 🟩 Backend | Supabase |
| 🐘 Database | PostgreSQL |
| 🔑 Identity | Supabase Auth |
| 🛡️ Authorization | RBAC + PostgreSQL RLS |
| 📦 Storage | Supabase Storage |
| ⚡ Realtime | Supabase Realtime |
| 🌍 Localization | Slang |
| 🧬 Code generation | build_runner + Riverpod Generator |
| ✨ Motion | flutter_animate |
| 🧪 Quality | flutter_lints + custom_lint + riverpod_lint |
| ⚙️ Automation | GitHub Actions |

</div>

---

# Repository Structure

```text
Horus/
├── AGENTS.md                    # 60-rule engineering constitution
├── README.md                    # Platform entry point
├── pubspec.yaml
│
├── lib/
│   ├── core/                    # App-wide infrastructure
│   └── features/                # 15 feature domains
│       ├── academic/
│       ├── auth/
│       ├── colleges/
│       ├── enrollment/
│       ├── feed/
│       ├── home/
│       ├── institutional/
│       ├── messaging/
│       ├── onboarding/
│       ├── profiles/
│       ├── settings/
│       ├── shared/
│       ├── splash/
│       ├── students/
│       └── welcome/
│
├── supabase/
│   ├── migrations/              # 23 versioned migrations
│   ├── tests/                   # Database / authorization validation
│   ├── config.toml
│   └── README.md
│
├── test/                        # Flutter/Dart tests
├── tool/                        # Repository verification tooling
├── scripts/                     # Database / repository utilities
├── docs/                        # Product + architecture references
│
├── .github/workflows/
│   ├── ci.yml
│   ├── security.yml
│   └── release.yml
│
├── android/
├── ios/
├── web/
├── windows/
├── macos/
└── linux/
```

---

# Engineering Constitution

<div align="center">

<img src="https://img.shields.io/badge/AGENTS.md-Engineering%20Rules-B58D3B?style=for-the-badge" alt="Engineering rules">

</div>

[`AGENTS.md`](AGENTS.md) is the engineering constitution of Horus.

It defines how engineering work must be performed across:

- task scope;
- architecture;
- ownership;
- refactoring;
- Riverpod;
- database contracts;
- migrations;
- RLS;
- RBAC;
- authentication;
- privileged operations;
- typing;
- testing;
- performance;
- accessibility;
- localization;
- navigation;
- logging;
- dependencies;
- validation;
- definition of done.

> [!IMPORTANT]
> `AGENTS.md` is **not a backlog**.
> It defines engineering behavior and constraints, not which task should be started next.

---

# CI/CD

<div align="center">

<img src="https://github.com/AXE-Hex/Horus/actions/workflows/ci.yml/badge.svg" alt="CI">
<img src="https://github.com/AXE-Hex/Horus/actions/workflows/security.yml/badge.svg" alt="Security">
<img src="https://github.com/AXE-Hex/Horus/actions/workflows/release.yml/badge.svg" alt="Release">

</div>

The repository includes:

```text
.github/workflows/
├── ci.yml
├── security.yml
└── release.yml
```

Validation covers relevant combinations of:

- lockfile-enforced dependency installation;
- generated-code verification;
- formatting;
- Flutter analysis;
- custom lint;
- Flutter tests;
- coverage output;
- local Supabase startup/reset;
- pgTAP/database tests;
- database lint;
- Android debug build;
- Web release build;
- secret scanning;
- vulnerability/configuration scanning;
- tagged Web release artifacts.

See **[Current CI workflow](.github/workflows/ci.yml)**.

---

# Local Development

## Requirements

Use versions compatible with the checked-in lockfile and CI configuration.

- Flutter
- Dart
- Git
- Node / npm
- Docker-compatible runtime for local Supabase

### 1. Clone

```bash
git clone https://github.com/AXE-Hex/Horus.git
cd Horus
```

### 2. Install dependencies

```bash
flutter pub get --enforce-lockfile
```

### 3. Configure environment

```bash
cp .env.example .env
```

Set at minimum:

```env
SUPABASE_URL=...
SUPABASE_PUBLISHABLE_KEY=...
```

> [!WARNING]
> Never use a Supabase secret or `service_role` key in the Flutter client.

### 4. Generate code

```bash
dart run build_runner build
dart run slang
```

### 5. Run Horus

```bash
flutter run --dart-define-from-file=.env
```

---

# Local Supabase

```bash
npx supabase start
npx supabase db reset --local
npx supabase test db --local
npx supabase db lint --local
```

Local identities and expected access are documented in:

**[Isolated test fixture creation](.github/scripts/prepare_chat_fixtures.py)**

Development credentials are fixtures only and must never be reused in production.

---

# Repository Verification

<div align="center">

<img src="https://img.shields.io/badge/Verification-tool%2Fverify.sh-0B2545?style=for-the-badge&logo=gnubash&logoColor=white">

</div>

Run the repository verification entry point:

```bash
bash tool/verify.sh \
  --database-workdir /absolute/path/to/existing-isolated-backend \
  --client-defines /absolute/path/to/client-safe-loopback-defines.json
```

The local runner requires installed Flutter 3.47.6 and Supabase CLI 2.121.0, an already-running `HorusCI` or `HorusReadinessReplay` workspace, and loopback client defines containing only a publishable/anon key. It does not install tools or start, stop, reset, or deploy a backend. Generated-code checks compare current bytes before and after generation, preserving unrelated uncommitted work. Fresh migration replay remains a separate isolated CI gate.


The checked-in verification script and CI workflows are authoritative for the current validation sequence.

---

# Documentation Map

| Reference | Purpose |
| :--- | :--- |
| 🧭 [`AGENTS.md`](AGENTS.md) | Engineering constitution |
| 🎯 [Canonical task register](planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) | Verified implementation status and historical evidence |
| 🎨 [Design rules](docs/ai/frontend/DESIGN.md) | Product design language |
| 🔗 [Supabase integration rules](docs/ai/backend/SUPABASE.md) | Flutter ↔ Supabase contract |
| 🗃️ [Versioned database definitions](supabase/migrations/) | Current migration definitions; deployed state requires separate verification |
| 🛡️ [Existing role and route verification](scripts/database/verify_role_route_matrix.py) | Read-only role/permission/route matrix verifier |
| 📦 [Storage and Realtime rules](docs/ai/backend/STORAGE_REALTIME.md) | Storage contract |
| ⚙️ [Current CI workflow](.github/workflows/ci.yml) | CI/CD and release behavior |
| 🧪 [Isolated test fixture creation](.github/scripts/prepare_chat_fixtures.py) | Disposable local Auth/API fixtures |
| 🖥️ [Canonical application router](lib/core/router/app_router.dart) | Current route declarations |

Historical evidence may exist under `docs/archive/`. Archived reports are historical records, not current requirements.

---

# Strategic Direction

```mermaid
flowchart TB
    P["Horus Platform"]
    P --> C["Horus Campus"]
    P --> O["Horus Control"]

    C --> C1["Students"]
    C --> C2["Professors"]
    C --> C3["Lecturers / TAs"]
    C --> C4["Academic Advisors"]

    O --> O1["Rector / Deans"]
    O --> O2["Department Leadership"]
    O --> O3["Registrar / Finance"]
    O --> O4["Library / Operations"]

    P --> B["One authoritative backend"]
```

### Horus Campus

Academic-facing client direction for students and teaching roles.

### Horus Control

Institutional and operational client direction for privileged administrative roles.

> [!NOTE]
> This is a strategic direction, **not** an instruction to split the repository prematurely. No duplicate client, monorepo migration, or speculative package extraction should happen without an explicitly approved migration phase.

---

# Product Truth vs Implementation Truth

> **Current phase context:** The pre-merge local branch recorded S1 registration and
> Schedule Builder as completed (subject to the specific outstanding manual test),
> S2-1/S2-2 as implemented, and S2-3 onward/S3 as not started. These are
> **historical local-branch assertions**, not fresh post-merge validation results.
> Reconcile with the S1/S2/S3 canonical specifications and the merged source
> before reporting completion or scheduling later-phase work. The named historical phase-reference document is absent from this checkout;
> use the live task register and current source for verified status.

| State | Meaning |
| :--- | :--- |
| ✅ **Implemented** | Backed by real application and data behavior |
| 🟡 **Partial** | Existing flow still needs product or technical completion |
| 🧱 **Backend foundation** | Schema/contracts exist while frontend exposure remains intentionally incomplete |
| 🔭 **Future** | Approved direction that must not be fabricated in UI |

Canonical status:

**[Canonical task register](planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md)**

Horus intentionally separates implemented capability from future ambition.

---

# Production Readiness

<table>
<tr>
<td width="50%" valign="top">

### ✅ Production-oriented foundations

- Centralized authentication
- Canonical RBAC
- Database-enforced RLS
- Forward migration discipline
- Typed repository boundaries
- Scoped RPCs/functions
- Private storage contracts
- Automated CI
- Security workflows
- Application tests
- Database tests
- Verification tooling
- Design system
- Product documentation
- Engineering governance

</td>
<td width="50%" valign="top">

### 🚧 Explicitly not overclaimed

- Final production identifiers
- Signing / store release configuration
- Full validation for every platform
- Partial product flows
- Provider-verified payment settlement
- Secure frontend activation of online exams
- Full localization parity
- Final production deployment ownership

</td>
</tr>
</table>

> Horus documents **what exists**, **what is partial**, and **what is future** separately.

---

# Engineering Principles

<div align="center">

```text
Correctness        > Convenience
Backend authority  > UI assumptions
Permissions        > Hard-coded roles
RLS                > Client trust
Least privilege    > Broad access
Typed contracts    > Raw maps
Forward migrations > Manual drift
Validation         > Optimistic claims
```

</div>

---

# License

<div align="center">

<img src="https://img.shields.io/badge/License-Proprietary-B58D3B?style=for-the-badge" alt="Proprietary license">
<img src="https://img.shields.io/badge/All%20Rights-Reserved-0B2545?style=for-the-badge" alt="All rights reserved">
<img src="https://img.shields.io/badge/Open%20Source-No-7A1F1F?style=for-the-badge" alt="Not open source">

</div>

Horus is **proprietary, closed-source software**.

Viewing or possessing the source code does not grant permission to copy,
modify, redistribute, republish, reuse, sublicense, commercialize, or create
derivative works from Horus or its protected project materials.

See the full **[LICENSE](LICENSE)**.

> [!IMPORTANT]
> Public repository visibility is not a software license. If this repository is public,
> GitHub users may still be able to view or fork it under GitHub's platform terms.
> Repository privacy and software licensing are separate controls.

---

# Ownership

Horus is a proprietary project.

Project architecture, implementation, documentation, branding, and protected assets are reserved according to the project's ownership terms.

**GT** retains company rights associated with the project and its deliverables unless superseded by a separate written agreement.

**Developed and led by Axe under GT.**

Unauthorized redistribution, resale, publication, or reuse of protected project material is not permitted without explicit authorization.

---

<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&height=150&section=footer&color=0:071426,55:0B2545,100:B58D3B" width="100%" alt="">
</p>

<div align="center">

## HORUS

### A university platform engineered as a system — not assembled as a collection of screens.

**Flutter at the edge · Supabase at the core**<br>
**Typed contracts between them · Security underneath them**

</div>
