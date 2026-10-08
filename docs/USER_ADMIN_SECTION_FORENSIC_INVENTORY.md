# Horus Legacy User Administration — Forensic Inventory

## Scope and finding

Read-only inspection of source and local Git history. No application files, routes, tests, database objects, migrations, or Supabase projects were changed or queried. Only this report and the three requested JSON evidence files are created.

The legacy account-management section is identifiable historically. It included account directory, create/edit form, account status/moderation actions, category user lists, and an administration dashboard entry. The feature source is absent from the audited tree. The user-admin feature files were deleted by commit ed130f315f41f0f74155b77c39139b1df6466a59 on 2026-05-31, before the EDIT UI commit b6b8a4c373ad04e52496cb963454023435e318a6 on 2026-10-01. The detailed implementation inspected is commit 350a71411bdae1006fd34c34e3c9a011cee796f6 (2026-03-03); initial feature lineage is visible in b032bcb705f9f41e4362b7f960f453c43e4a9ba6 (2026-02-26).

At current HEAD 580eb750c566983679ef50827ec60f23cd4172c8, branch feat/s1-student-registration:

- Dedicated account-management screens: 0.
- Dedicated account-management routes/navigation entries: 0.
- lib/features/admin is absent.
- Current 21-role client contract has no generic admin, super_admin, or it_support role. The current Dart permission enum has no users.manage_roles capability.
- Current migrations do not define the old account RPCs; supabase/migrations/001_reset.sql explicitly drops their old names.
- Remaining strings, security objects/tests, and cleanup references are not a live account-management feature.

## Starting repository state

git status --short:

    D docs/DESIGN_SYSTEM.md
    ?? DESIGN_SYSTEM.md
    ?? assets/images/Logo.png
    ?? assets/images/Logo_dark_1.png
    ?? assets/images/Logo_light_1.png
    ?? flutter run.md

git branch --show-current: feat/s1-student-registration
git rev-parse HEAD: 580eb750c566983679ef50827ec60f23cd4172c8

git log -5 --oneline:

    580eb75 docs(ui): close Horus forensic source audit
    556d3c1 docs(ui): complete forensic Horus screen audit
    67d2498 docs(registration): close S1 runtime verification
    772ac73 docs(ui): inventory all Horus screens and workflows
    23ddb9d docs(registration): clarify remaining S1 UI race verification

These six pre-existing worktree items were not touched, staged, or committed.

## Search result classification

| Match | Classification | Meaning |
|---|---|---|
| Historical UsersListScreen, UserFormScreen, five category user lists, and /admin/users routes | USER_ADMIN_SECTION | Real manual account listing/create/edit/status/ban/delete UI, removed before current HEAD. |
| Historical UsersRepository, UsersController, UserProfileModel, and old admin_* RPCs | USER_ADMIN_SECTION | Legacy account data path; current migrations no longer implement these RPCs. |
| Historical RolePermission.manageUsers and RoleCategory.adminIT | USER_ADMIN_SECTION | Old client route/category model, superseded by current canonical RBAC. |
| Current users.manage_roles string in secure_guest_signup_and_permissions.sql | SHARED_SECURITY | Appears in guest permission cleanup SQL only; no current route or Dart capability mapping. Preserve as RBAC/security history. |
| Current profiles.is_active/is_banned/deleted_at; user_roles; role helpers; profile RLS | SHARED_SECURITY | Global authentication, authorization, and data-access enforcement. |
| Auth tests containing administrator metadata, unknown_admin, root_admin, or unknown admin-like route | SHARED_SECURITY | Negative tests against role spoofing and fail-open routing. Preserve. |
| conversation_members.is_admin / SharedRecords.isAdmin | UNRELATED | Conversation moderation/ownership flag, not platform account administration. |
| Business Admin, Health Admin, health_administration labels | ACADEMIC_ADMINISTRATION | College/department names and digital-ID theme metadata. |
| Historic college/department staff assignment screens consuming UserProfileModel/UsersController | ACADEMIC_ADMINISTRATION | Identity records used for academic staff assignment/display, not account lifecycle. |
| Commented admin_email in Supabase config | UNRELATED | Mail configuration example. |
| Old admin_* function drops in 001_reset.sql | SHARED_SECURITY / legacy cleanup | Historical cleanup names; not active implementations. Do not remove casually. |
| General administration prose in docs | UNCERTAIN or UNRELATED by context | Documentation only; no executable account operation. |

An admin substring alone was not treated as evidence of this feature.

## Historical navigation and routes

No dedicated drawer or settings entry was found. The historical home navigation added an Administration tab when legacy role.isAdmin was true. That screen linked to the user directory and five category lists. The routes were top-level GoRouter paths and thus directly addressable in the historical app.

| Visible entry | Historical file | Route | Legacy condition/permission | Destination |
|---|---|---|---|---|
| Admin Portal / Administration tab | lib/features/home/presentation/screens/home_screen.dart | /admin | role.isAdmin conditional; old route guard admitted RoleCategory.adminIT | AdministrationScreen |
| Users / Manage all accounts | lib/features/admin/presentation/screens/administration_screen.dart | /admin/users | Dashboard module; old guard admitted RoleCategory.adminIT | UsersListScreen |
| Students statistic/card | Same | /admin/management/students | Old guard did not list this route, and unknown paths defaulted to allowed for authenticated users | StudentManagementScreen |
| Staff statistic/card | Same | /admin/management/staff | Same missing explicit route map entry | StaffManagementScreen |
| Academic Staff statistic/card | Same | /admin/management/faculty | Same missing explicit route map entry | FacultyManagementScreen |
| Leadership statistic/card | Same | /admin/management/leadership | Same missing explicit route map entry | LeadershipManagementScreen |
| Admin IT statistic/card | Same | /admin/management/admin-it | Same missing explicit route map entry | AdminITManagementScreen |
| Add account | UsersListScreen and category lists | /admin/users/new | Old guard admitted RoleCategory.adminIT; category/role passed in state.extra | UserFormScreen create mode |
| Open account row | UsersListScreen/category row | /admin/users/details | Old guard admitted RoleCategory.adminIT; required UserProfileModel passed in state.extra | UserFormScreen edit mode |
| Students Management placeholder | Old app router | /students-mgmt | Authenticated; old role map admitted adminIT/studentAffairs | PlaceholderScreen, not the implemented account list |

Historical route contract:

| Route | State extra | Producer | Classification |
|---|---|---|---|
| /admin | None | Conditional home navigation | SHARED administration shell |
| /admin/users | Optional category, role, title map; defaults to all users / User Management | Dashboard users module or direct link | EXCLUSIVE_TO_USER_ADMIN |
| /admin/users/new | Optional category/role map | Add buttons on directory/category lists | EXCLUSIVE_TO_USER_ADMIN |
| /admin/users/details | Required UserProfileModel; unsafe cast if missing/wrong type | User row tap only | EXCLUSIVE_TO_USER_ADMIN; unsafe deep link |
| /admin/management/students | None | Dashboard statistics/card | EXCLUSIVE list surface; historical guard gap |
| /admin/management/staff | None | Dashboard statistics/card | EXCLUSIVE list surface; historical guard gap |
| /admin/management/faculty | None | Dashboard statistics/card | EXCLUSIVE list surface; historical guard gap |
| /admin/management/leadership | None | Dashboard statistics/card | EXCLUSIVE list surface; historical guard gap |
| /admin/management/admin-it | None | Dashboard statistics/card | EXCLUSIVE list surface; historical guard gap |
| /students-mgmt | None | No feature producer found | UNCERTAIN placeholder |

Current branch declares none of these account routes. Current /control is a separate academic operations dashboard and has no user-management destination. Current route guard denies unknown routes by default.

## Historical screens and structure

No current UI-A0 Screen ID exists for these removed screens. The current UI-A0 inventory catalogs current production screens and contains no UsersListScreen, UserFormScreen, /admin/users, or admin_create_user entry.

| Screen | Class/file at 350a714 | Route | Title | Purpose |
|---|---|---|---|---|
| User directory | UsersListScreen — lib/features/admin/presentation/screens/users_list_screen.dart | /admin/users | Passed title; default literal User Management; optional Students/Staff tabs | Search/filter/select directory and open/create accounts |
| Account create/edit | UserFormScreen — lib/features/admin/presentation/screens/user_form_screen.dart | /admin/users/new, /admin/users/details | Add New User / Edit User | Identity fields, legacy role selection, status and moderation controls |
| Student list | StudentManagementScreen — .../student_management_screen.dart | /admin/management/students | Student Management | Student-category directory and add-account shortcut |
| Staff list | StaffManagementScreen — .../staff_management_screen.dart | /admin/management/staff | Staff Management | Student-affairs category directory |
| Faculty list | FacultyManagementScreen — .../faculty_management_screen.dart | /admin/management/faculty | Faculty Management | Teaching-staff category directory |
| Leadership list | LeadershipManagementScreen — .../leadership_management_screen.dart | /admin/management/leadership | Academic Leadership | Leadership-category directory |
| Admin IT list | AdminITManagementScreen — .../admin_it_management_screen.dart | /admin/management/admin-it | Admin IT | Legacy adminIT-category directory |
| Administration shell | AdministrationScreen — .../administration_screen.dart | /admin | Admin Portal | Shared module dashboard; only user module/stat shortcuts are in scope |

Actual source structure:

    UsersListScreen
    ├── GlassScaffold / AppBar
    │   ├── selection mode: select-all (empty callback), bulk delete (local-only), clear selection
    │   ├── normal mode: add account
    │   └── optional Students / Staff tabs
    ├── search field: name, email, student ID, phone, tags (local filtering)
    ├── filter button / bottom sheet
    │   ├── account status: all, active, deactivated, banned
    │   ├── verification: all, verified, unverified
    │   └── apply filters
    └── async list
        ├── empty state
        ├── loading indicator
        ├── error text interpolating raw exception
        └── user row: avatar, full name, email, status dot
            ├── tap: details/edit
            └── long press: local selection

    UserFormScreen
    ├── AppBar: Add New User / Edit User
    ├── full name (required)
    ├── nationality (optional)
    ├── national ID (optional)
    ├── phone (optional)
    ├── student ID (shown for student role category; no validator)
    ├── email (required; contains @; disabled in edit)
    ├── password (create only; minimum 6 characters)
    ├── legacy role chips (guest excluded; at least one retained)
    ├── edit only: active switch
    ├── edit only: verification switch, ban switch, tags, warning level 0-4, delete
    └── save / save changes (disabled while saving)

The AdministrationScreen also contains academic/institutional modules, role management, audit, settings, and performance features. Those are not account CRUD. College and department detail pages consumed the old user model/provider for academic assignment and are not account-lifecycle screens.

## Historical action traces

No current production UI action belongs to this feature. All traces below describe 350a714 source and compare its backend contract to current migrations.

| Action | UI → provider/controller → repository → backend | Confirmation/result | Classification now |
|---|---|---|---|
| Open account directory | Home Admin tab → AdministrationScreen → users module → /admin/users | Navigation only; old category UX gate | NAVIGATION_ONLY |
| Search/filter | TextField/chips → setState; usersController stream supplies profiles | Local-only filter; list error printed raw | LOCAL_ONLY |
| Add account | Form save → UsersController.createUser → UsersRepository.createAccount → RPC admin_create_user | Name non-empty, email contains @, password >=6; success snackbar/pop; current RPC dropped | UI_PRESENT_BACKEND_MISSING |
| Edit profile | Form save → UsersRepository.updateProfile → UPDATE profiles | Direct name/roles/identity/status write; current grants/RLS deny privileged fields and canonical roles use user_roles | BROKEN_SOURCE |
| Change legacy roles | Role chips → local selection → direct profiles.roles write on save | Guest omitted; cannot remove last role; incompatible with current RBAC | BROKEN_SOURCE |
| Activate/deactivate | Switch → local _isActive → save → UPDATE profiles.is_active | No confirmation; current status is server-owned | BROKEN_SOURCE |
| Verify/unverify | Switch → UsersController.toggleVerification → RPC admin_toggle_verification for old admin, else audit request insert | No approval/review UI found; RPC dropped now | UI_PRESENT_BACKEND_MISSING |
| Ban/unban | Switch → UsersController.toggleBan → RPC admin_toggle_ban or pending audit row | No confirmation; ban enforcement itself remains global security | UI_PRESENT_BACKEND_MISSING |
| Manage tags | Button/dialog → UsersController.updateTags → RPC admin_update_tags or pending audit row | Comma splitting only; RPC dropped | UI_PRESENT_BACKEND_MISSING |
| Warning level | 0-4 icon buttons → UsersController.updateWarningLevel → RPC admin_update_warning_level or pending audit row | Direct click, no confirmation; RPC dropped | UI_PRESENT_BACKEND_MISSING |
| Delete account | Button → confirm dialog → UsersController.deleteUser → RPC admin_delete_user or pending audit row | Dialog exists, but future is not awaited before pop; RPC dropped | UI_PRESENT_BACKEND_MISSING |
| Select row / long press / cancel | User row → screen setState | Local only | LOCAL_ONLY |
| Select all | Toolbar callback body empty | No effect | NO_OP |
| Bulk delete | Toolbar → _handleBulkAction('delete') clears selection only | No deletion or confirmation | NO_OP |
| Category add shortcuts | Five category screens → /admin/users/new with category in extra | Navigation only | NAVIGATION_ONLY |
| Category count/list | Category screen → UsersController / UsersRepository.getCategoryCount or watchUsers → profiles | Historical profile RLS; current feature gone | UI_PRESENT_BACKEND_MISSING |

Historical non-admin modifications were only inserted as audit_logs notes marked pending approval; no approval path was found in the user-admin screens. Notes included data.toString(). Both list and form surfaced raw exception text as “Error: ...”. These are historical defects, not live paths.

The historical supporting APIs also contained unbound operations: UsersController.toggleUserStatus called admin_toggle_user_status, but the account form used a local is_active switch and direct updateProfile instead; UsersController.updateUserRoles wrote profiles.roles but the form also bypassed it and wrote directly; UsersRepository.enableMFA directly updated mfa_enabled; UsersRepository.trackLogin directly updated last_login; and UsersController.refresh had an empty body. No UI callsite for these methods was located in the inspected feature. Treat status/role methods as unreachable legacy paths, MFA as uncertain security-related code, trackLogin as auth/session infrastructure rather than account-admin UI, and refresh as a no-op.

## Forms and data fields

| Field | Type/default/validation | Historical backend |
|---|---|---|
| full_name | Text, required, non-empty | create RPC / direct profile update |
| nationality | Text, optional, no validator | create RPC / profile update |
| national_id | Numeric keyboard text, optional, no length/format validation | create RPC / profile update |
| phone | Phone keyboard text, optional | create RPC / profile update |
| student_id | Text, conditional on student role, no validator | create RPC / profile update |
| email | Email keyboard, required, must contain @; disabled in edit | create RPC only |
| password | Obscured, create only, minimum 6; no strength/confirm | old SQL RPC parameter |
| roles | Multi-select legacy roles, guest excluded, at least one selected | create RPC or obsolete profiles.roles field |
| is_active | Boolean switch, defaults true for new local form state | direct profiles update |
| is_verified | Boolean switch in edit | old RPC / audit request |
| is_banned | Boolean switch in edit | old RPC / audit request |
| tags | comma-separated dialog text | old RPC / audit request |
| warning_level | five buttons, values 0-4 | old RPC / audit request |
| deletion | confirm/cancel dialog | old soft-delete RPC by default |

The form did not provide a college/department picker even though repository arguments existed; that form call did not supply those optional arguments.

Historical UserProfileModel parsed/displayed contract fields: id, email, full_name, full_name_ar, avatar_url, roles (fallback to obsolete role), student_id, national_id, nationality, phone, college_id, department_id, warning_level, is_verified, tags, is_banned, is_active, mfa_enabled, last_login, created_at, deleted_at. The main list visibly showed only avatar, name, email, and a status dot. Email, national ID, roles, status, ban, MFA and login metadata are sensitive/security-relevant. The old model's mfa_enabled and last_login were not verified as current profile columns.

The old repository used profiles.select() broadly and filtered client-side. Current profile grants and safe directory/private profile contracts restrict this; the old broad-select contract should not be reinstated.

## Providers, repositories, models and data flow

Historical graph:

    HomeScreen role.isAdmin
      → AdministrationScreen
        → UsersListScreen / five category list screens
          → usersControllerProvider(category, role)
            → UsersController
              → UsersRepository
                ├── getUsers/watchUsers/getCategoryCount → public.profiles
                ├── createAccount → admin_create_user RPC
                ├── toggleUserStatus → admin_toggle_user_status RPC
                ├── updateProfile → UPDATE public.profiles
                ├── deleteUser → admin_delete_user RPC
                ├── toggleVerification → admin_toggle_verification RPC
                ├── toggleBan → admin_toggle_ban RPC
                ├── updateTags → admin_update_tags RPC
                └── updateWarningLevel → admin_update_warning_level RPC

The old UsersController also had _handleModification(), inserting an audit_logs row instead of applying a request for non-admin callers. UserProfileModel and provider were also consumed by old college/department academic detail pages. Current source has none of these account-specific providers/repositories.

Current global identity flow uses AuthController and canonical role_definitions/user_roles/permissions/role_permissions. Current security RPCs include get_my_role(), has_permission(text), get_my_profile_private(), and update_my_profile(...). They are global auth/profile contracts, not administration CRUD.

## Supabase Auth administration

- No current Flutter auth.admin, createUser, deleteUser, updateUserById, or ban-duration call was found.
- Current env_config.dart rejects service-role/secret keys in the Flutter client; preserve this.
- Historical UsersRepository called a Postgres RPC, not Supabase Auth Admin SDK/API.
- Historical admin_create_user inserted directly into auth.users inside SECURITY DEFINER SQL and used crypt(password, gen_salt('bf', 10)); it set metadata and then updated profiles. Its old body had no fixed search_path clause.
- Historical admin_delete_user could delete auth.users for hard delete, or soft-delete profiles by setting deleted_at and is_active.
- Current 001_reset.sql drops the seven old account RPC names. Current migration files do not recreate them.
- SQL fixtures that insert synthetic auth.users rows protect auth/RLS tests; they are not an account-admin feature.

No remote Supabase metadata was queried; deployed function existence is not asserted.

## Database objects and admin_* inventory

| Object | Purpose/current use | Classification/removal boundary |
|---|---|---|
| public.profiles | Identity/profile; active/banned/deleted state; used by auth, settings, RLS, directory | SECURITY_INFRASTRUCTURE; preserve |
| auth.users | Supabase Auth identity | SECURITY_INFRASTRUCTURE; preserve |
| public.user_roles | Canonical user-role assignments | SECURITY_INFRASTRUCTURE; client mutation denied; preserve |
| public.role_definitions, public.permissions, public.role_permissions | Canonical RBAC catalog/grants | SECURITY_INFRASTRUCTURE; preserve |
| public.audit_logs | Shared audit trail; old RPCs/pending path were one consumer | SHARED_SECURITY; preserve policies and tests |
| public.colleges, public.departments | Profile scope and academic relationships | ACADEMIC_ADMINISTRATION; not owned by account UI |
| public.handle_new_user() + on_auth_user_created | Create profile, least-privilege guest role, preferences after signup | GLOBAL_SECURITY; preserve |
| public.get_my_role() | Resolve current canonical role | GLOBAL_SECURITY; current version differs from old roles-array helper; preserve |
| public.has_permission(text) | Active caller permission lookup | GLOBAL_SECURITY; preserve |
| public.get_my_profile_private() | Self private profile read | GLOBAL_SECURITY; preserve |
| public.update_my_profile(...) | Constrained self-service edit | GLOBAL_SECURITY; preserve |
| public.profile_directory | Safe profile projection | SHARED_SECURITY; preserve scope |
| profiles/user_roles/role catalog/audit RLS and column grants | Prevent disclosure, self-elevation, unauthorized changes/log access | GLOBAL_SECURITY; preserve |
| idx_profiles_* / idx_user_roles_* / idx_audit_target_user | Shared lookup/security support | SHARED; not feature-exclusive |
| legacy profiles.roles/user_role array | Obsolete old UI role representation | REQUIRES_REVIEW; do not restore as authority |
| profiles.is_active/is_banned/deleted_at | Current lifecycle/security enforcement | GLOBAL_SECURITY; preserve |
| profiles.is_verified/tags/warning_level | Legacy moderation metadata | UNCERTAIN; review consumers/data before any schema cleanup |
| old model mfa_enabled/last_login | Historic Dart-only field claims | UNCERTAIN; current schema not established here |

| Legacy function | Legacy caller and purpose | Current state | Later removal safety |
|---|---|---|---|
| admin_create_user | UsersRepository.createAccount; create auth/profile | Explicitly dropped by 001_reset.sql; not currently defined | Do not resurrect; old implementation unsafe/outdated |
| admin_toggle_user_status | Set profiles.is_active | Dropped; not currently defined | Function obsolete; active-state enforcement must remain |
| admin_delete_user | Soft profile delete or hard auth.users delete | Dropped; not currently defined | Function obsolete; auth/profile deletion boundary is security critical |
| admin_toggle_verification | Set profiles.is_verified | Dropped; not currently defined | Function obsolete; field lifecycle requires review |
| admin_toggle_ban | Set profiles.is_banned | Dropped; not currently defined | Function obsolete; ban enforcement/tests must remain |
| admin_update_tags | Set profiles.tags | Dropped; not currently defined | Function obsolete; field/data cleanup needs review |
| admin_update_warning_level | Set profiles.warning_level | Dropped; not currently defined | Function obsolete; field/data cleanup needs review |
| legacy get_my_role() | Old roles-array priority/default helper used by old RPCs | Superseded by current canonical helper | Shared RBAC; never remove current implementation |

Historical SQL definitions were in documentation/deploy artifacts at 350a714: docs/schema/migrations/01_multi_role_migration.sql, docs/schema/migrations/02_user_management_fixes.sql, docs/schema/supabase_deploy.sql. These are not current Supabase migrations.

## RBAC, RLS and shared-security requirements

| Permission/role | Consumer | Classification |
|---|---|---|
| Historical RolePermission.manageUsers | Old user-admin role registry and controller intent | USER_ADMIN_SECTION, obsolete client model |
| Historical adminIT category / super_admin, admin, it_support, financial_auditor roles | Old user directory category and route guard | Historical only; current roles have no generic admin role |
| Current users.manage_roles string | Mentioned in guest permission cleanup SQL | SHARED_SECURITY/catalog history; no Dart capability or route; preserve and separately verify before future RBAC changes |
| profiles.read / profiles.self_edit | Current profile/directory and self-edit paths | SHARED; preserve |
| user_roles and role_permissions controls | Current route/profile authorization | GLOBAL_SECURITY; preserve |

Current profile RLS, column grants, profile_directory and private-profile RPC protect profile privacy. Current user_roles and role-permission tables are not client-mutable. Current auth/RBAC resolvers fail closed for inactive, banned, deleted, expired, or missing assignments. handle_new_user ignores supplied role metadata and grants the guest role. Flutter route guards remain a UX layer; RLS/RPC is authoritative. The old missing route-map entries are retired defects and do not justify changing current routes. Audit log policies and the Flutter service-role prohibition are shared security boundaries.

## Tests

There are no current or inspected legacy tests for UsersListScreen, UserFormScreen, or the old account RPC workflow.

| Test | What it protects | Classification |
|---|---|---|
| test/core/auth/authorization_test.dart | Unknown roles, auth phases, inactive/banned states, permissions | SHARED_SECURITY |
| test/core/router/route_guard_test.dart | Protected and unknown admin-like route denial | SHARED_SECURITY |
| test/features/auth/startup_identity_test.dart | Auth/profile bootstrap | SHARED_SECURITY |
| test/features/auth/login_screen_test.dart and sign_in_failure_test.dart | Auth behavior/error handling | SHARED_SECURITY |
| test/features/profiles/data/directory_profile_model_test.dart | Safe profile projection | SHARED_SECURITY |
| test/features/shared/data/models/audit_typed_records_test.dart | Audit record parsing | SHARED_SECURITY |
| supabase/tests/phase3_profile_security.test.sql | Guest bounds, profile privacy/write grants | GLOBAL_SECURITY |
| supabase/tests/phase4_rls_authorization.test.sql | Role spoofing, role/profile mutation denial | GLOBAL_SECURITY |
| supabase/tests/complete_hardening.test.sql | Administrator metadata spoofing; inactive/banned/deleted fail-closed checks | GLOBAL_SECURITY |
| supabase/tests/guest_access_regressions.test.sql | Guest spoofing and role-assignment denial | GLOBAL_SECURITY |
| supabase/tests/audit_remediation_regressions.test.sql | Profile scope and audit security | SHARED_SECURITY |
| supabase/tests/storage_hardening.test.sql and phase5_storage_authorization.test.sql | Ban/profile state effects on Storage | GLOBAL_SECURITY |

These tests must not be marked removable because they mention administration, roles, banned users, or audit logs.

## Localization and components

Historical screens referenced 67 distinct t.admin.* keys across seven user-list/form/category screens; 43 key references (42 unique keys) were directly used by UsersListScreen and UserFormScreen. The Arabic partial translation file at the historical source had no admin namespace, so these labels fell back to English. Current generated/assets retain some old extracted strings but have no screen callers. The complete 67-key inventory, with English, historical Arabic fallback, current Arabic source if present, historical source files, current reuse files, and EXCLUSIVE/SHARED classification, is recorded in files.json.

| Current residual key | English | Arabic | Classification |
|---|---|---|---|
| ban_user | Ban User | حظر المستخدم | Legacy exclusive; no current caller |
| unban_user | Unban User | إلغاء الحظر | Legacy exclusive; no current caller |
| ban_userfullname_they_will_lose_system_access | Ban {user_fullName}? They will lose system access. | هل تريد حظر {user_fullName}؟ لن يتمكن من الوصول للنظام. | Legacy exclusive; no current caller |
| unban_userfullname | Unban {user_fullName}? | هل تريد إلغاء حظر {user_fullName}؟ | Legacy exclusive; no current caller |
| deactivate_userfullname | Deactivate {user_fullName} | هل تريد تعطيل حساب {user_fullName}؟ | Legacy exclusive; no current caller |
| manage_users | Manage Users | Manage Users | Legacy exclusive; Arabic bundle still English |
| account_status | Account Status | حالة الحساب | SHARED; also used by own-profile UI |
| business_administration / health_administration* | Academic faculty/department labels | Localized academic names | ACADEMIC_ADMINISTRATION, unrelated |

Other legacy exclusive translation names appear in evidence/files.json. Localization source/generated files are shared and generated; do not bulk-delete them. Components exclusive to old code were _UserTile, _FilterChip, form field/role/management builders, and category tiles/stat widgets. GlassScaffold/GlassContainer and ResponsiveHelper were shared components, not safe targets based only on this feature.

## Current UI-A0 cross-reference

Current docs/evidence/ui_a0/screens.json and UI-A0 screen/route/action matrices contain no user-admin Screen ID, Action ID, route, or future-domain mapping. The current audit does include profile self-edit, conversation membership is_admin, teaching-assistant management, and academic/control workflows; these do not belong to the legacy account lifecycle section.

## Proposed future boundary (nothing deleted)

Counts refer to current-HEAD candidates, not historical source files.

| Category | Count | Boundary |
|---|---:|---|
| SAFE_UI_REMOVAL_CANDIDATE | 0 present | Old account screens/routes are already absent. |
| SAFE_CODE_REMOVAL_CANDIDATE | 0 present | Old provider/repository/model/RPC implementations are absent. |
| MUST_PRESERVE | 15 grouped dependencies | Auth state/controller; canonical roles/permissions; route guard; profile RLS/grants; user_roles; role_definitions; permissions; role_permissions; has_permission; get_my_role; private-profile/self-update RPCs; signup trigger; active/ban/deleted enforcement; audit policies; relevant security/Auth/Storage tests and secret-key guard. |
| REQUIRES_REVIEW | 8 grouped items | Translation/generated locale residue; seven old RPC drop references; users.manage_roles SQL string/catalog provenance; moderation metadata fields; lifecycle status/data retention; historical SQL docs; academic screens' old user model/provider consumers; generic dashboard/conversation admin-like symbols. |

No deletion is recommended by this audit. Removing admin strings by name, status fields, role tables, auth tests, ban checks, or migration cleanup could cross into shared security or historical migration semantics.

## Limitations and validation plan

This is repository/local Git history only. No remote database was queried, so deployed function metadata is not asserted. Historical behavior is traced from source and does not claim every operation succeeded against a live historical DB. Current profile fields were checked against repository migrations only; mfa_enabled and last_login remain unverified.

After creating the four allowed audit outputs, validation is limited to JSON parsing, git diff --check, and confirming only those four paths changed. No tests, formatter, reset, remote query, commit, or push is part of the read-only task.
