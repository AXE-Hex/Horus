# P0 — Deep-link recovery

STATUS: IMPLEMENTED for the bounded routes listed below; focused regression tests PASS. Other payload-only routes remain documented debt.

Task: إصلاح الدخول المباشر للمديرين ثم Professor Profile ثم College Portal/College Departments/Department Detail ضمن العقود الحالية.

Impact level: LEVEL 3 — identity-aware route data flow. Branch: `feat/s1-student-registration`; HEAD before/after this subtask: `626b5fa67ade7a4510691f4d35a5ec3598c886d9`. No commit/push by this subtask. Existing unrelated user/team changes preserved.

## السلوك الحالي

| رابط الدخول المباشر | مصدر السياق عند غياب extra | النتيجة |
|---|---|---|
| `/manage-tas` | `professorProfileProvider` للهوية الحالية بعد capability check | المدير الحالي؛ لا target professor جديد |
| `/manage-groups` | نفس provider الحالي | نفس profile-wide scope الحالي، دون course-scope migration |
| `/professor-profile?professorId=<uuid>` | `professorProfileByIdProvider` | الأستاذ المحدد صراحةً؛ لا default self |
| `/department-detail?departmentId=<uuid>` | `departmentByIdProvider` → `InstitutionalRepository.getDepartmentById` | department active مُعاد typed من العقد الحالي |
| `/college-departments?collegeId=<uuid>` | existing `legacyCollegeProvider` | CollegeModel صحيح ثم قراءات departments مقيدة بنفس college ID |
| `/college-portal?collegeKey=<catalog-key>` | exact match ضمن `allColleges` | static catalog محفوظ؛ إحصاءات ودليل الأشخاص تستعمل mapping الحالي إلى backend ID/code |

مع extra قديم صحيح، تبقى precedence ومكونات الشاشة الأصلية. wrong payload للمديرين يبقى recovery؛ Professor/Institution routes يمكنها استخدام ID صحيح مستقل حين يتوفر. missing/malformed identity في روابط profile/institution يبقى recovery ولا يُجرى query؛ record غير visible يعرض no-data، والفشل يعرض safe error مع retry. producers لـ Colleges وAcademic Staff وCollege Departments وCollege Details→Departments تضيف query ID وتحتفظ بالextra.

## المصدر والأمان

- ملكية المديرين في Courses؛ Professor Profile ضمن More حسب route map؛ College/Department ضمن University Directory. لا domains أو paths جديدة أو shell/state-management changes.
- `route_guard.dart` لم يُعدل. الـ global guard يبقى قبل builder؛ resolvers تتحقق أيضًا من `AuthState` وcapability قبل fetch. هوية signed-out/loading/inactive/banned/no-role لا تحصل على resolved record عبر resolver.
- `routeUuidQueryParameter` يتحقق من شكل UUID فقط؛ ليس authorization. backend RLS يقرر visibility. query IDs لا توسع scope ولا تعطي صلاحية جديدة.
- مسار professor يعيد استخدام `getFullProfessorProfile`: profile projection محصورة في `id,full_name,full_name_ar,avatar_url,college_id,department_id,created_at,updated_at`. هذه الأعمدة توافق column grants في `20260928160000_rbac_profile_security.sql`. لا email/national_id/phone/tokens/private academic records مطلوبة؛ email/bio في هذا النموذج تبقيان empty كما كان المصدر.
- `profiles_select_active` في `20260929192617_secure_guest_signup_and_permissions.sql` يسمح self أو صاحب `profiles.read` للسجل active/unbanned/not-deleted. professor_details وteaching_assistants وstudent_groups وshared_files وoffice_hours تحافظ على RLS المستقلة. لم يُعدل query professor projection أو أي policy/grant.
- `getDepartmentById` يستعمل نفس typed department projection القائمة مع ID و`is_active=true` و`maybeSingle`. schema/types/nullable fields/FK مأخوذة من `005_institution.sql`؛ policies colleges/departments في `20260928170000_rls_database_authorization.sql` تمنح قراءة active للهوية ذات role.
- College mapping لم يُخترع: `legacyCollegeProvider` موجود مسبقًا، يطابق CollegeModel.id أو unique code مع المفتاح الحالي. no-match يوقف scoped dependent queries. Portal URL يقبل known catalog key فقط ولا يحول UUID عشوائيًا إلى artwork/static metadata.
- professor-by-ID وlegacy-college وdepartment-by-ID providers تتبع account ID؛ تغير الهوية يعيد قراءة المورد. `RouteDataScreen` يخفي البيانات السابقة أثناء refresh/reload بدل إبقائها في loading. الاختبار يثبت إزالة هوية الأستاذ السابق حين تُبدل الهوية وتصبح response غير visible.
- back navigation يظل `backToHorus`: pop عند وجود history وإلا primary domain الحالي عبر guard. لا تغيير S1/S2/S3، ولا schema/migration/production access.

## تحقق فعلي

- Scoped Dart analyze للمResolvers الجديدة وshared route state/new deep-link test: PASS، `No issues found!`، exit 0.
- Final focused regression run: PASS **85/85**، exit 0. الأمر:

```bash
flutter test --no-pub test/core/router/deep_link_resolution_test.dart test/core/router/route_arguments_test.dart test/core/router/route_guard_test.dart test/core/router/legacy_dashboard_routes_test.dart test/core/router/back_navigation_test.dart test/core/navigation/primary_shell_test.dart test/features/academic/professor_repository_compatibility_test.dart test/features/university/college_directory_responsive_test.dart test/features/academic/course_workspace_screen_test.dart
```

- New test covers manager direct load, explicit professor ID, absent/malformed targets, capability denied before reads, backend-hidden/denied result and safe retry, account switch, department/college typed restoration, static portal restoration, legacy payload compatibility, domain back fallback, and signed-out denial to login. Existing route/shell/workspace/directory coverage also ran.
- Fixtures use real ProfessorRepository/InstitutionalRepository and Supabase SDK with MockClient at HTTP boundary; AuthState/ProfileModel are real values. This tests frontend response handling and query integration, **not real PostgreSQL RLS**. Initial test run revealed missing `Response.request` in fixture; it was corrected to the installed Postgrest SDK contract. No production code exception was swallowed or test skipped to obtain the pass.
- Format: changed Dart formatted with direct SDK binary. Final scoped `dart format --output=none --set-exit-if-changed`: PASS, 16 files/0 changed, exit 0. `git diff --check`: PASS, exit 0 after writing the report.
- Lint/full Analyze/Builds: NOT RUN by this subtask; coordinating agent performs combined checks/builds. No native platform wiring changed.
- Runtime verification level: source/widget only. No browser/device/OS app-link test, no email recovery verification, no real local DB/RLS execution. Database/production NOT ACCESSED and unchanged by this subtask.
- clean-code-guard/test-guard/docs-guard applied to the bounded diff. No new dependency, authentication mechanism, secret, or raw exception UI introduced.

## الحدود المتبقية

`/professor-chat`, `/staff-rating-detail`, `/submit-rating`, `/academic-staff`, and `/college-details` retain required legacy payload recovery; their map/callback or messaging contracts were not replaced by speculative data. Naked profile/institution links without identifying query parameters still cannot identify an arbitrary target and recover safely. Legacy extras retain their existing snapshot behavior; this change does not rewrite those screens into universal live-profile subscriptions.

Signed-out deep links follow existing login redirect; preserving the intended URL across login is not claimed or changed. Portal static catalog identity and backend UUID remain distinct. The historical ARCH1 evidence JSON stays a phase snapshot; [ARCH1_ROUTE_DOMAIN_MAP.md](../docs/ARCH1_ROUTE_DOMAIN_MAP.md) now includes the current P0 overlay instead of altering archived evidence.
