# Database ↔ UI Gap Matrix

Read-only snapshot of the connected Horus Supabase project on 2026-10-01, cross-referenced with production Flutter screens, providers, and repository calls. RLS metadata was enabled for inspected public tables/partitions; that means policies exist as the security boundary, not that a given UI flow is complete. No user rows were read. A table alone is not evidence of a working feature.

Priority: **P0** security/financial integrity or required critical path; **P1** domain capability already modeled but has no working UI/action; **P2** substantial product capability or incomplete shared workflow; **P3** static/operational completeness.

| DB capability | Tables/RPCs | Existing UI | Missing piece | Priority |
|---|---|---|---|---|
| Library catalog | `library_items` | none | browse/search/detail, availability and metadata | P1 |
| Borrowing and returns | `library_borrows` | none | issue/return/renew workflow, due dates/fines, role UI | P1 |
| Reservations and history | `library_reservations`, `library_reading_history` | none | student reservation queue, status/history and librarian actions | P1 |
| Online examinations | `online_exams`, `exam_questions`, `question_options`, `exam_attempts`, `attempt_answers`, `exam_cheat_events`, `exam_similarity_reports` | exam timetable only | exam authoring, eligibility, timed attempt, autosave, submit/scoring, integrity review and results | P0 |
| Exam schedules | `exam_schedules` | `ExamScheduleScreen` | schedule screen does not provide online attempt lifecycle; end-to-end schedule verification absent | P1 |
| Virtual classes | `virtual_classes` | no dedicated screen | create/join/session lifecycle, join link/privacy and attendance integration | P1 |
| Virtual class attendance | `virtual_class_attendance` | ordinary attendance screen | class-session-specific attendance UI and class scope | P1 |
| Scholarships | `scholarships`, `scholarship_applications` | none | discovery, eligibility, application, document upload, decision/admin workflow | P1 |
| Notification preferences | `notification_preferences` | notification list only | preference editor and durable save/read controls | P1 |
| Notification delivery | `notifications`, `notification_deliveries` | `NotificationsScreen` | delivery status/errors/retry and preference-driven behavior not exposed | P2 |
| User sessions | `user_sessions` | `SessionsScreen` | prove revocation invalidates auth tokens; device inventory and expiry flow | P0 |
| Payment transactions | `payment_transactions`; `enforce_payment_integrity` | `PaymentScreen`, invoices | provider/payment intent, secure confirmation/webhook/refund/reconciliation contract and UI | P0 |
| Invoices and schedules | `invoices`, `invoice_schedules` | `InvoicesScreen`, payment | installment and transaction linkage/status workflow incomplete | P1 |
| Office hours | `office_hours` | professor profile section | professor create/edit/publish and student booking/cancellation UI; conflict policy tests | P1 |
| Shared files | `shared_files`; `course_files` storage; `can_upload_storage_course_file`, `course_file_path_matches` | professor upload/list fragments; generic file read helpers | reliable download/open actions, progress/errors, student course-file browser, access-denial tests | P1 |
| Announcements | `announcements` | professor profile display; some shared repository reads | distinct role-authorized create/edit/publish/archive screen; audience targeting | P1 |
| Groups | `student_groups`, `group_members` | professor group management | member lifecycle + student/class-representative group experience; some row tap is no-op | P1 |
| Forums | `forums`, `forum_posts` | `ForumsScreen` | forum list tap, topic create/reply/moderation/search; current list tap empty | P1 |
| Social posts | `posts`, `post_comments`, `post_likes`, `message_reactions` (separate message reaction table) | feed/create post | empty feed/card controls; comment/like identity and error UX need end-to-end verification | P1 |
| Ratings | no confirmed rating table/view/RPC in live public schema | staff rating/detail/submit screens | durable contract, validation/aggregation/moderation and RLS; UI currently has nowhere verified to persist | P1 |
| Support tickets | no confirmed support-ticket table/RPC | `SupportScreen` | persistent ticket contract, status/assignment/history UI | P2 |
| Jobs | no confirmed jobs table/view/RPC | no jobs UI; alumni/recruiter have `jobs.read` | job listing source and recruiter create/manage contract or remove unused permission through reviewed migration | P2 |
| Parent/dependent academic access | no verified relationship/link table or RPC | no parent portal | consented dependent relationship and scope-safe read-only UI; parent live grant is notifications only | P0 |
| Student advising and action plans | `registration_requests`, `action_plan_items`, `assign_student_advisor`, `get_advisor_directory` | advisor approval, assignment, action plan | assigned advisee lifecycle and student-visible plan flow; role/RLS integration tests | P1 |
| Registration | `student_registrations`, `student_course_registrations`, `registration_groups`, `registration_sections`, `registration_windows`, `registration_priority_bands`, `registration_priority_publications`, `registration_priority_snapshots`, `registration_capacity_events`; `confirm_student_registration`, `get_my_registration_status`, scoped management RPCs | registration and schedule-builder screens | Core atomic confirmation and server checks remain locally tested. CPH2239 completed the catalog-to-confirmed-lock journey; GPA priority, credits, prerequisites, cohort selection, timetable metadata, and live two-client Realtime capacity were observed. A synchronized losing-client UI `SectionFull` response remains unverified; advisor approval is separate and unchanged. | P0 verification gap |
| Academic grades | `grades`, `grade_scales`, `semester_gpa` | grades/transcript/progress/dashboard | professor mark/review/publish lifecycle, immutable audit and student visibility integration | P1 |
| Attendance | `attendance` | `AttendanceScreen` | validate professor/TA create/edit and student/advisor views end-to-end | P1 |
| Course catalog and prerequisites | `courses`, `course_prerequisites`, `semesters`, `course_sections`, `course_sub_sections`, `schedules`; catalog/status/timetable RPCs | courses and registration | S1 live catalog, prerequisite lock, global group/section and timetable were exercised on CPH2239 against local Supabase; final atomic RPC remains the authority. | P1 verification gap |
| Schedule construction | `registration_groups`, `registration_sections`, `schedules`, `course_sections`, `course_sub_sections`; `preview_schedule_time_slots`, `save_schedule_slot`, `delete_schedule_slot` | `/schedule-builder` | Builder, scoped RPC checks, balanced capacities and five-way conflict logic are locally tested; Dean/HOD/Professor scopes and red/locked conflict slots were exercised on CPH2239. A group-only conflict was not isolated visually. | P1 verification gap |
| Messaging | `conversations`, `conversation_members`, partitioned `messages`, `message_reactions`; `is_conversation_member`, `is_conversation_creator`, `enforce_message_reply_scope` | conversation list/thread and professor chat | prove create/send/reply/react/read states end-to-end; professor chat send button is empty | P1 |
| Profile private fields | `profiles`; `get_my_profile_private`, `update_my_profile`; `profile_directory` view | profile/settings/digital ID/directory | reconcile all fields and verify private-column exposure for each role; avatar write/public-read distinction | P0 |
| RBAC | `role_definitions`, `user_roles`, `permissions`, `role_permissions`; `get_my_role`, `has_permission` | route guard/auth state | automated UI ↔ live role grant coverage for all 21 roles; reconcile live grants from seed migration | P0 |
| Security/audit telemetry | `audit_logs` partitions, `analytics_events` partitions, `encrypted_data`, `encryption_keys` | no user-facing audit/analytics UI | operational access review, retention/export and admin UI only if product requires; avoid exposing secrets | P2 |
| College/department directory | `colleges`, `departments`, `department_projects`, `profile_directory` | college/dept/staff screens | cold-link data reconstruction (extras), stronger directory search/filter and role visibility tests | P2 |
| Settings/preferences | `user_preferences` | settings/theme/language/style | identify which settings persist vs local-only; consistent save, reset, cross-device and error state | P2 |
| Authentication/profile activation | auth.users, `profiles`, `user_roles`, profile RPCs, `handle_new_user` | login, guest signup, access pending, splash | signup/confirmation/activation/ban/recovery and role-assignment E2E; no production credentials exposed | P0 |

## UI → DB contract gaps

| UI surface/control | Claimed/expected operation | Verified backend contract | Gap / status |
|---|---|---|---|
| `PaymentScreen` submit/pay | charge or settle an invoice | payment transaction table and integrity function exist, but no Flutter transaction repository/provider path was found | **UI_ONLY** until provider/transaction lifecycle is implemented and independently verified |
| `SubmitRatingScreen` | save staff rating | no matching public relation/RPC confirmed | **UI_ONLY**; role permission alone does not create a persistence API |
| `SupportScreen` submit | create support ticket | no support ticket relation/function found | **UI_ONLY** |
| `ForumsScreen` row tap | open a forum/topic | forums/forum_posts exist | **DEAD_ACTION** callback has no route/repository call |
| professor chat send | insert message | conversations/messages repo and tables exist | **DEAD_ACTION** empty callback blocks UI-to-backend path |
| feed toolbar/card buttons | refresh/filter/share/profile/like interactions | some actions have PostRepository methods; others have no callback body | **DEAD_ACTION/PARTIAL**; visual controls do not guarantee the repository path is called |
| `SecurityScreen` biometric toggle | protect account/actions with biometrics | client/platform preference only identified; no server-enforced biometric contract | **PARTIAL**; local toggle is not server authentication |
| `SessionsScreen` revoke | invalidate an active device session | user_sessions row operation exists | **PARTIAL**; deleting metadata is not equivalent to revoking Supabase JWT/refresh token |
| `NotificationsScreen` preferences | enable/disable categories/channels | notification_preferences table exists | no UI/repository preference contract |
| `ProfessorProfile` office hour controls | publish/modify/allow booking | office_hours relation exists | no complete action flow verified |
| Digital ID share/export | issue externally verifiable credential | profile data/theme are used; no dedicated signed ID verification contract found | UI presentation does not establish authenticity or revocation |
| Onboarding rating/staff-detail routes | public discovery and rating | route extras plus profile directory; no rating persistence | cold-link state absent; UI feature exceeds backend capability |
| College/detail routes | browse content from extras | institutional tables/repositories exist | direct/deep-link state depends on in-memory `extra`; not reconstructible on cold link |

## Storage and security observations

- Live buckets: `avatars` is public; `post_media`, `course_files`, and `chat_media` are private. Signed URLs are used for private post/course media paths in the inspected code.
- `shared_files` and `course_files` have course ownership/path checks. An upload or file-list screen is not evidence that all matching reads/downloads enforce the current viewer's course relationship; storage SQL test suites exist but this audit did not execute them.
- Inspected public base tables and partitions report RLS enabled. `profile_directory` is a security-invoker-disabled view, not a table; its projection and predicate need continued scrutiny when directory features change.
- Client `route_guard` uses any required permission in a route set. It is a usability gate only; all direct API access must remain protected by RLS/RPC authorization.

## Live/repository migration drift

Remote migration history includes `003_types_completion` with no matching file under `supabase/migrations`. Live history timestamps differ from the source filenames for multiple migrations. This audit did not compare/alter production definitions beyond read-only schema/security metadata; future `OPS1` should resolve the drift before migration automation or additional schema work.
