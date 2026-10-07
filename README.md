# HORUS

<div align="center">

<img src="assets/images/Logo_light.png" width="170" alt="Horus logo">

# University Operating Platform

### One academic ecosystem. One authoritative backend. Multiple institutional domains.

**Horus App** — Flutter client  
**Horus Backend** — Supabase Auth · PostgreSQL · RLS · Storage · Realtime · RPCs · Versioned migrations

</div>

---

## Executive Overview

**Horus is a large-scale university operating platform, not a single-purpose student app.**

It is designed to unify the digital surface of a university across academic operations, student services, institutional data, communication, identity, authorization, finance, and administrative workflows.

The platform is built around a strict architectural separation:

```text
Horus App
Flutter / Dart
        │
        │ typed client contracts
        ▼
Horus Backend
Supabase / PostgreSQL
        │
        ├── Authentication
        ├── Authorization
        ├── Academic data
        ├── Institutional data
        ├── Registration
        ├── Grades
        ├── Messaging
        ├── Finance
        ├── Storage
        ├── Realtime
        └── System services
```

The Flutter application presents workflows.

The backend remains authoritative for identity, data integrity, permissions, privileged operations, academic state, and financial state.

---

# Platform Scale

At the repository level, Horus currently contains:

| Dimension | Current repository |
| --- | ---: |
| Flutter feature domains | **15** |
| Supabase migrations | **23** |
| Storage buckets with explicit contracts | **4** |
| GitHub Actions workflows | **3** |
| Supported Flutter platform scaffolds | **6** |
| Engineering constitution sections | **60** |
| Backend model | PostgreSQL + RLS + RBAC + RPC |
| Product reference | `docs/PROJECT_GOALS.md` |
| Engineering reference | `AGENTS.md` |

Current feature domains:

```text
academic
auth
colleges
enrollment
feed
home
institutional
messaging
onboarding
profiles
settings
shared
splash
students
welcome
```

This structure reflects a platform with multiple bounded domains rather than a collection of disconnected screens.

---

# Product Surface

Horus brings together several university systems inside one application architecture.

## Identity & Account

- authentication;
- session restoration;
- password recovery;
- private profile access;
- self-service profile updates;
- account preferences;
- user session visibility;
- Digital ID foundation.

## Academic Operations

- course catalog;
- course enrollment state;
- schedules;
- exam schedules;
- attendance;
- grades;
- transcript;
- academic progress;
- prerequisites;
- office hours;
- professor relationships;
- teaching-assistant relationships;
- virtual-class backend foundation.

## Registration & Advising

- course selection;
- prerequisite validation;
- section and subsection selection;
- registration requests;
- advisor review;
- advisor assignment;
- scoped approval workflows;
- registration state tracking.

## University & Institutional Data

- colleges;
- departments;
- deans and department leadership;
- academic staff;
- institutional directories;
- department projects;
- university information;
- college and department navigation.

## Community & Communication

- university social feed;
- posts;
- comments;
- likes;
- announcements;
- forums;
- direct/group conversation foundations;
- conversation membership;
- message history;
- notifications.

## Student Finance

- invoices;
- payment-related records;
- installment schedules;
- scholarship data;
- scholarship application foundations.

Authoritative settlement is intentionally not controlled by Flutter. Payment completion belongs to trusted backend workflows.

## Library

The backend includes foundations for:

- library catalog;
- borrowing;
- reservations;
- reading history.

Client exposure remains governed by product readiness and authorization.

## Online Exams

The backend contains restricted foundations for:

- exams;
- exam questions;
- answer options;
- attempts;
- answers;
- anti-cheat events;
- similarity reports.

These backend capabilities are not automatically exposed in the client. Secure frontend activation requires an explicit workflow and security design.

---

# System Architecture

## Client Architecture — Horus App

The Flutter client is organized around feature ownership.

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

The client is responsible for:

- responsive presentation;
- navigation;
- localization;
- typed application state;
- user interaction;
- client-side validation;
- calling authorized backend contracts;
- presenting permission-aware workflows.

The client is **not** trusted to decide security-sensitive state.

Examples:

- hiding a button is not authorization;
- route visibility is not database security;
- a client cannot assign itself a privileged role;
- a client cannot mark an invoice as paid;
- a client cannot bypass RLS because a screen expects more data;
- a client cannot turn private institutional data into public data.

---

## Backend Architecture — Supabase

Supabase provides the authoritative platform backend.

### Authentication

Supabase Auth owns identity and sessions.

Authentication is centralized across:

- sign-in;
- sign-out;
- session restoration;
- password recovery;
- token lifecycle;
- identity state.

Authentication answers:

> **Who is this user?**

Authorization answers:

> **What is this user allowed to do?**

Those concerns remain deliberately separate.

### PostgreSQL

The schema is versioned through:

```text
supabase/migrations/
```

Current migration history covers:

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

The ordered migrations are the schema authority.

Historical migrations are not rewritten casually. Corrections are introduced through forward migrations.

---

# Authorization Model

Horus uses a canonical RBAC foundation:

```text
role_definitions
user_roles
permissions
role_permissions
```

Roles group capabilities.

Permissions authorize actions.

Examples of capability-oriented permissions include:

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

The application should not rely on hard-coded role assumptions when a permission contract can express the capability directly.

---

# Row Level Security

Client-side permissions are UX.

**RLS is security.**

Client-accessible database operations are governed by PostgreSQL/Supabase authorization rules.

Policies consider boundaries such as:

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

A modified client must still fail when attempting an unauthorized read or write.

---

# Storage Architecture

Horus defines explicit storage contracts.

| Bucket | Visibility | Primary use |
| --- | --- | --- |
| `avatars` | Public read | User profile images |
| `post_media` | Private | Social post media |
| `chat_media` | Private | Conversation attachments |
| `course_files` | Private | Course and academic files |

Private storage uses scoped access rules based on ownership, membership, course authorization, metadata, and signed URLs where appropriate.

Storage access is documented separately in:

[`docs/STORAGE_ACCESS.md`](docs/STORAGE_ACCESS.md)

---

# State Management

**Riverpod is the approved application state-management system.**

The project uses:

- `flutter_riverpod`;
- `hooks_riverpod`;
- `riverpod_annotation`;
- `riverpod_generator`;
- `riverpod_lint`;
- `flutter_hooks` for widget-local lifecycle concerns.

The architecture intentionally avoids mixing multiple competing application state-management systems.

---

# Navigation

Horus uses **GoRouter** for navigation.

Navigation is treated as a contract, not only a screen transition mechanism.

Sensitive routes must remain:

- permission-aware;
- fail-closed;
- deep-link safe where required;
- compatible with reload/restoration;
- backed by server-side authorization.

The backend remains authoritative even when the route guard allows entry.

---

# Localization

Horus uses **Slang** as its localization system.

Current localization infrastructure includes:

- Arabic;
- English;
- German;
- Chinese.

The UI is designed to account for:

- RTL;
- longer translated text;
- pluralization;
- interpolation;
- layout expansion;
- language-specific word order.

Language support is not considered complete merely because a locale file exists; translation parity remains a quality requirement.

---

# Design System

Horus has a dedicated design system rather than screen-by-screen visual styling.

It defines:

- brand identity;
- light and dark behavior;
- color tokens;
- typography;
- spacing;
- radii;
- shadows/elevation;
- interaction states;
- motion guidance;
- responsive behavior;
- accessibility expectations;
- component foundations.

Reference:

[`docs/DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md)

The goal is consistency without forcing every feature into the same layout.

---

# Responsive Strategy

The interface is designed around adaptive behavior rather than one fixed viewport.

Primary form factors:

```text
Compact   → phone
Medium    → tablet
Expanded  → desktop / wide web
```

Responsive decisions consider:

- content density;
- master/detail layouts;
- touch vs pointer interaction;
- keyboard navigation;
- bounded forms;
- data-heavy academic screens;
- feed layouts;
- app-shell behavior.

---

# Platform Targets

The repository contains Flutter targets for:

- Android;
- iOS;
- Web;
- Windows;
- macOS;
- Linux.

A platform directory does **not** automatically imply production readiness.

Current automated build validation focuses primarily on Android and Web, while the remaining platforms still require their own release configuration, identifiers, signing, packaging, and target-specific verification.

---

# Technology Stack

| Responsibility | Technology |
| --- | --- |
| Application | Flutter |
| Language | Dart |
| State management | Riverpod |
| Widget-local lifecycle | Flutter Hooks |
| Navigation | GoRouter |
| Backend platform | Supabase |
| Database | PostgreSQL |
| Authentication | Supabase Auth |
| Authorization | RBAC + PostgreSQL RLS |
| Storage | Supabase Storage |
| Realtime | Supabase Realtime |
| Localization | Slang |
| Code generation | build_runner |
| Riverpod generation | riverpod_generator |
| UI motion | flutter_animate |
| Image caching | cached_network_image |
| Video | video_player + Chewie |
| Preferences | shared_preferences |
| Static analysis | flutter_lints + custom_lint + riverpod_lint |
| CI/CD | GitHub Actions |

---

# Repository Structure

```text
Horus/
├── AGENTS.md
├── README.md
├── pubspec.yaml
├── lib/
│   ├── core/
│   ├── features/
│   │   ├── academic/
│   │   ├── auth/
│   │   ├── colleges/
│   │   ├── enrollment/
│   │   ├── feed/
│   │   ├── home/
│   │   ├── institutional/
│   │   ├── messaging/
│   │   ├── onboarding/
│   │   ├── profiles/
│   │   ├── settings/
│   │   ├── shared/
│   │   ├── splash/
│   │   ├── students/
│   │   └── welcome/
│   └── main.dart
│
├── supabase/
│   ├── migrations/
│   ├── tests/
│   ├── config.toml
│   └── README.md
│
├── test/
├── tool/
├── scripts/
├── docs/
├── .github/
│   └── workflows/
│       ├── ci.yml
│       ├── security.yml
│       └── release.yml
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

Horus maintains a dedicated engineering constitution:

[`AGENTS.md`](AGENTS.md)

It contains **60 durable engineering rules** covering:

- task scope;
- architecture;
- code ownership;
- large-file refactoring;
- state management;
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
- validation;
- dependencies;
- definition of done;
- truthful completion reporting.

The constitution is deliberately not a backlog.

It defines **how work must be performed**, not **what task should be started next**.

---

# CI/CD

Horus currently includes three GitHub Actions workflows:

```text
.github/workflows/
├── ci.yml
├── security.yml
└── release.yml
```

The repository validation pipeline covers relevant combinations of:

- lockfile-enforced dependency installation;
- generated-code verification;
- formatting;
- Flutter analyzer;
- custom lint;
- Flutter tests;
- coverage output;
- local Supabase startup/reset;
- pgTAP/database tests;
- database lint;
- Android debug build;
- Web release build;
- secret scanning;
- vulnerability scanning;
- configuration scanning;
- tagged Web release artifacts.

Detailed behavior:

[`docs/CI_CD.md`](docs/CI_CD.md)

---

# Local Development

## Requirements

Use versions compatible with the checked-in lockfile and CI configuration.

Primary tooling:

- Flutter;
- Dart;
- Git;
- Node/npm;
- Docker-compatible runtime for local Supabase.

## Clone

```bash
git clone https://github.com/AXE-Hex/Horus.git
cd Horus
```

## Install dependencies

```bash
flutter pub get --enforce-lockfile
```

## Configure environment

```bash
cp .env.example .env
```

At minimum configure:

```env
SUPABASE_URL=...
SUPABASE_PUBLISHABLE_KEY=...
```

Never place a Supabase secret or `service_role` key in Flutter.

## Generate code

```bash
dart run build_runner build
dart run slang
```

## Run

```bash
flutter run --dart-define-from-file=.env
```

---

# Local Supabase

The local database is reconstructed from versioned migrations.

Typical local flow:

```bash
npx supabase start
npx supabase db reset --local
npx supabase test db --local
npx supabase db lint --local
```

Development identities and expected access are documented in:

[`docs/DEVELOPMENT_ACCOUNTS.md`](docs/DEVELOPMENT_ACCOUNTS.md)

Those credentials are local fixtures only.

---

# Full Repository Verification

The repository includes a verification entry point:

```bash
bash tool/verify.sh
```

The checked-in script and CI workflow are authoritative for current verification behavior.

The project deliberately avoids documenting stale command lists as permanent truth when tooling evolves.

---

# Documentation Map

| Document | Responsibility |
| --- | --- |
| [`AGENTS.md`](AGENTS.md) | Engineering constitution |
| [`PROJECT_GOALS.md`](docs/PROJECT_GOALS.md) | Canonical product scope, decisions, status, and future direction |
| [`DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md) | Product design system |
| [`DATABASE_CONTRACT.md`](docs/DATABASE_CONTRACT.md) | Flutter ↔ Supabase data contract |
| [`DATABASE_INVENTORY.md`](docs/DATABASE_INVENTORY.md) | Generated database catalog snapshot |
| [`RLS_MATRIX.md`](docs/RLS_MATRIX.md) | Database authorization matrix |
| [`STORAGE_ACCESS.md`](docs/STORAGE_ACCESS.md) | Storage access contract |
| [`CI_CD.md`](docs/CI_CD.md) | CI/CD and release behavior |
| [`DEVELOPMENT_ACCOUNTS.md`](docs/DEVELOPMENT_ACCOUNTS.md) | Local development identities |
| [`SCREEN_INVENTORY.md`](docs/SCREEN_INVENTORY.md) | Screen and route inventory |

Historical evidence may also exist under `docs/archive/`.

Archived reports are historical records, not current product requirements.

---

# Strategic Direction

The current repository is one Flutter application backed by one authoritative Supabase backend.

The approved long-term direction may evolve into:

```text
Horus Platform
├── Horus Campus
└── Horus Control
```

### Horus Campus

Primary users:

- students;
- professors;
- lecturers;
- teaching assistants;
- academic advisors.

### Horus Control

Primary users:

- rector;
- deans;
- department leadership;
- registrars;
- finance roles;
- library administration;
- security/operations roles.

This is a strategic architecture direction, not an instruction to split the current codebase prematurely.

No duplicate clients, monorepo migration, or speculative package extraction should happen unless that phase is explicitly approved.

---

# Product Truth vs Implementation Truth

Horus deliberately distinguishes between:

| State | Meaning |
| --- | --- |
| **Implemented** | Backed by real application and data behavior |
| **Partial** | Existing flow requires further product or technical completion |
| **Backend foundation** | Schema/contracts exist while frontend exposure remains intentionally incomplete |
| **Future** | Approved direction that must not be fabricated in UI |

The canonical feature-by-feature state lives in:

[`docs/PROJECT_GOALS.md`](docs/PROJECT_GOALS.md)

This separation prevents the platform from presenting a database table, placeholder screen, or future concept as a finished product feature.

---

# Production Readiness

Horus already contains substantial production-oriented engineering:

- centralized authentication;
- canonical RBAC;
- database-enforced RLS;
- forward-only migration discipline;
- typed repository boundaries;
- scoped RPC/database functions;
- private Storage contracts;
- structured state management;
- feature-oriented architecture;
- automated CI;
- security workflows;
- application tests;
- database tests;
- local verification tooling;
- responsive Flutter architecture;
- design-system documentation;
- product-goal documentation;
- explicit engineering governance.

The repository still avoids claiming universal production completeness.

Examples requiring further explicit completion include:

- final production application identifiers;
- signing and store release configuration;
- full release validation for every desktop/mobile target;
- selected product flows still marked partial in `PROJECT_GOALS.md`;
- provider-verified payment settlement;
- safe client activation of backend-only domains such as online exams;
- complete localization parity;
- finalized production deployment ownership and environment design.

This distinction is intentional.

**Horus documents what exists, what is partial, and what remains future work separately.**

---

# Security Principles

```text
Correctness before convenience
Backend authority before UI assumptions
Permissions before hard-coded roles
RLS before client trust
Least privilege before broad access
Typed contracts before raw maps
Forward migrations before manual database drift
Validation before completion claims
```

These are enforced in detail through `AGENTS.md` and the database contracts.

---

# Ownership

Horus is a proprietary project.

Project architecture, implementation, documentation, branding, and protected assets are reserved according to the project's ownership terms.

**GT** retains company rights associated with the project and its deliverables unless superseded by a separate written agreement.

Development and technical direction are led under **Axe**.

Unauthorized redistribution, resale, publication, or reuse of protected project material is not permitted without explicit authorization.

---

<div align="center">

# HORUS

### A university platform engineered as a system, not assembled as a collection of screens.

**Flutter at the edge. Supabase at the core.  
Typed contracts between them. Security underneath them.**

</div>
