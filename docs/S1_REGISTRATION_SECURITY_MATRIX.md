# S1 Registration Security Matrix

| Operation | Caller | Database enforcement | Adversarial/negative evidence | Status |
|---|---|---|---|---|
| Read active course catalog and prerequisite details | Authenticated eligible student/staff | RLS and semester/course read scope | Existing guest boundary checks plus typed API projection checks | Local contract PASS; CPH2239 local catalog/prerequisite journey observed |
| Read registration status and own priority snapshot | Authenticated student | `auth.uid()` owner lookup; published server snapshot | SQL tests check no client-supplied GPA/tier and stable published snapshot | PASS in local pgTAP |
| Configure college GPA bands / publish snapshot | Dean with matching college | permission + college scope inside RPC; publication is immutable | SQL role/scope and duplicate-publication assertions | PASS in local pgTAP |
| Configure registration window | Dean, Department Head, assigned Professor | RPC validates college/department/course scope and assignment | Wrong-scope and unassigned-professor negatives | PASS in local pgTAP |
| Create/edit group and section capacity | Scoped academic manager | RPC validates scope, balanced split and occupied capacity; direct grants revoked | Capacity distribution and unsafe-capacity checks | PASS in local pgTAP |
| Preview/save schedule | Dean, Department Head, assigned Professor | scoped RPC; TA validation; group/section/professor/TA/room conflict engine | All five conflicts, adjacent interval, wrong scope, direct student-write denial | PASS in local pgTAP |
| Confirm own registration | Authenticated active student | `auth.uid()`, active profile/role, server clock, official GPA snapshot, server credits, prerequisites, current window, tier start, cohort IDs, capacity, schedule, duplicate/locked checks, atomic write | forged identity/clock/GPA paths denied; multi-course rollback; direct mutation denied; concurrent final-seat script | Local DB tests PASS |
| Mutate another student's registration | Student | RLS and no direct student write grants; RPC ignores caller-provided student ID | Cross-user tests and direct table write denial | PASS in local pgTAP |
| Alter GPA/tier/open time/client capacity | Student or Professor | Values are not accepted by confirmation RPC; snapshots are server-generated; priority admin RPC is scoped | SQL tests exercise unsupported/forged paths | PASS in local pgTAP |
| Read capacity updates | Authenticated college member | RLS on `registration_capacity_events`; table published to Realtime | CPH2239 changed 29/30 → 30/30 after a second local client registered; no refresh/restart | PASS for realtime propagation |

Flutter route guards and disabled controls are UX only. PostgreSQL RLS, RPC validation, row locks/advisory locks, and transaction rollback are the security boundary. No test in this matrix used production credentials or production data.

## Runtime closure status — 2026-10-02

The two-client live capacity update passed on CPH2239 and a second local authenticated client. The losing-path server outcome was separately verified as `section_full` for a genuinely full local section; `RegistrationRepository` maps the simulated RPC error to the safe typed message in a focused Flutter test. The manual synchronized UI race was not validly synchronized because the clients initially targeted different logical sections. The phone's full-section state disables review, so the losing UI message remains unverified. A final `adb devices -l` check showed CPH2239 disconnected; Flutter listed Linux only. No production access was intentionally used for tests and no DDL/DML was run against production. An earlier isolated IDE launch used remote `.env` config; no credentials or write actions were entered, but an automatic existing-session refresh cannot be ruled out. This package is not represented as having zero remote Auth traffic.
