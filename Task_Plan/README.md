# HORUS — V3 Detailed Task Plan (English)

**Planning package date:** 2026-10-29  
**Scope:** HORUS only. NOOR branding and files are outside this package.  
**Includes:** 10 organized execution tracks, 37 existing phases, 173 existing work packages, **2,368 original atomic tasks** in separate source-preserving files, and **99 separately detailed V3 proposals**.  
**Status:** Planning archive and proposed changes; **NO live source review or implementation**.

## How to use
1. Open `INDEX.md` and choose a V3 execution track.
2. Open the track's `WORKSTREAM_INDEX.md`, then a main workstream directory and an individual detailed atomic task in its `tasks/` directory.
3. Browse existing legacy tasks under `02_ORIGINAL_TASKS_BY_PACKAGE/<PACKAGE_ID>/tasks/<ORIGINAL_ID>.md`. Every original record includes a byte-equivalent textual copy of its source task record.
4. Use `ORIGINAL_TASK_INDEX.csv` and `V3_PROPOSALS_INDEX.csv` for searching. The 10-track map is **not** a replacement for the canonical 37-phase plan.
5. Before inserting any proposal into the live register, check its V3 task's overlap with the 2,368 source IDs and actual implementation. Record the decision in the duplicate review template.
6. Treat the checked-out live repository's `planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md` as the **only** mutable task-status authority after verified reconciliation. Never copy old statuses onto newer live work.
7. Apply approved policies from `00_GOVERNANCE/APPROVED_POLICIES.md`.

## Specifically included
- Authentication, identity verification, biometric/OS fingerprint/face unlock, optional PIN app lock, secure sessions and role/RLS security.
- Camera permission, timetable image capture/AI import with manual review, QR/document scans and secure media processing.
- Source-backed push/local notification scheduling, timezone, preferences, delivery evidence and deep-link privacy.
- Direct/group real-time messaging, attachments, voice notes, read receipts, presence, protected offline cache.
- Discord-style communities, categories, text channels, voice channels, roles, invite moderation, bans/reports and discovery safeguards.
- Offline-first synchronization, integrated live classes, practice-offline vs regulated-official exams and one-building 3D map pilot.

## Critical limitations
- New tasks are **candidate specifications**, not a verified statement that all features are absent; overlapping features MUST be reconciled before adding canonical task IDs.
- No task status or checkbox is changed by this ZIP. Included `SOURCE_BASELINE/` is a historical planning snapshot.
- No code/hosted DB, Git checkout, connected accounts, physical devices, biometric sensors or camera have been tested in this packaging step.
- No external service purchases, commits, pushes, deployments, hosted DB mutations or destructive changes are authorized.

## Folder structure
`00_GOVERNANCE/` — policy and evidence rules.  
`01_.../` through `10_.../` — main workstream folders, proposed subtask files, original task files, and test plans.  
`SOURCE_BASELINE/` — original saved reference documents, preserved without modification.  
`*_INDEX.csv` — read-only navigation snapshots, never competing task-status trackers.
