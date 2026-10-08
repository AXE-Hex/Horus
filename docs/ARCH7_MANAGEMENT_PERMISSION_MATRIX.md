# ARCH-7 Management Permission Matrix

The five-domain shell is shared by all 21 roles. Role names do not authorize work. The route capabilities below are UX admission contracts; repositories/RPC/RLS enforce action permission and data scope. Existing permission grants are unchanged.

| Current role | Current task placement / scope | Route/action/backend authority |
|---|---|---|
| rector | University Operations and scoped Courses management only where existing action grants/scope allow; no dashboard. | Existing route/action permissions and server scope; no role-only grant added. |
| dean | College-scoped advisor assignment and schedule operations when route permission and backend college scope permit. | Existing route/action permissions and server scope; no role-only grant added. |
| department_head | Department-scoped operational/course tasks only where current grants and backend scope allow. | Existing route/action permissions and server scope; no role-only grant added. |
| assistant_hod | No role-name blanket access; same domain entry, task-level permission and data scope required. | Existing route/action permissions and server scope; no role-only grant added. |
| academic_coordinator | Current academic operations only when its existing permission is granted; same University/Courses domains. | Existing route/action permissions and server scope; no role-only grant added. |
| professor | Assigned/scoped Courses, group/TA management routes under existing grants, and shared Messages; no professor dashboard. | Existing route/action permissions and server scope; no role-only grant added. |
| lecturer | Assigned/scoped Courses and current teaching actions only where grants permit. | Existing route/action permissions and server scope; no role-only grant added. |
| teaching_assistant | No default Courses permission is added; access remains limited to explicit grants and assigned course/group scope. | Existing route/action permissions and server scope; no role-only grant added. |
| registrar_officer | University registration services/operations only where existing route/action permissions permit. | Existing route/action permissions and server scope; no role-only grant added. |
| academic_advisor | Existing advisor approval/advising route; server enforces student/advisor scope. Action Plan remains S2. | Existing route/action permissions and server scope; no role-only grant added. |
| librarian | No current Library workflow screen exists; not present in current UI-A1 capability inventory. | Existing route/action permissions and server scope; no role-only grant added. |
| freshman | Same student product domains; only current route permissions and scoped data. | Existing route/action permissions and server scope; no role-only grant added. |
| regular_student | University registration/records and Courses only under current grants and student scope. | Existing route/action permissions and server scope; no role-only grant added. |
| student | Same five-domain shell; no role-specific destination. | Existing route/action permissions and server scope; no role-only grant added. |
| class_representative | No management authority inferred from role name; current grants determine available course/social actions. | Existing route/action permissions and server scope; no role-only grant added. |
| alumni | No additional academic/management access inferred; existing grants only. | Existing route/action permissions and server scope; no role-only grant added. |
| dorm_supervisor | No current dormitory workflow screen exists; no service invented. | Existing route/action permissions and server scope; no role-only grant added. |
| security_officer | No current campus-security workflow screen exists; no service invented. | Existing route/action permissions and server scope; no role-only grant added. |
| guest | Access remains restricted by AuthState and current guest route grants; no operations. | Existing route/action permissions and server scope; no role-only grant added. |
| parent | No additional student/management access inferred from role name. | Existing route/action permissions and server scope; no role-only grant added. |
| recruiter | No current University operations workflow inferred; current route grants only. | Existing route/action permissions and server scope; no role-only grant added. |

## Current University Operations

| Workflow | Route permission | Scope / backend authority |
|---|---|---|
| Schedule Builder | schedules.manage | Existing S1 manager RPCs and s1_can_manage_academic_scope enforce role, college/department scope, overlaps and conflict constraints. |
| Registration review | registration.review OR students.advise | Advisor repository/approval operation and request scope remain unchanged. |
| Advisor assignment | students.assign_advisor | Existing assignment RPC checks permission, active role and college scope. |
| Course group management | courses.manage / existing groups permission contract | Legacy profile payload and scope limitation retained; not made course-scoped by the UI link. |
| TA management | manage TAs route capability | Existing Manager and server scope retained; workspace does not grant TA management. |
| Attendance | attendance.read OR attendance.manage / Courses route context | Existing read-only course behavior; S3 mutation/time/absence rules are not present. |
| Professor Chat | forums.access | Shared Messages thread, existing conversation membership RLS remains authority. |

No permissions, grants, RLS policies, RPC security, account-state checks, or role definitions changed in ARCH-7.
