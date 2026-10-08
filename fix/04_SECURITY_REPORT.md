# P0 — Security controls

STATUS: IMPLEMENTED; focused widget tests PASS. Global analyze/lint delegated to the coordinating agent and not claimed here.

Task: إخفاء Biometrics و2FA غير المنفذين مع الحفاظ على التنقل للجلسات وكلمة المرور.

Impact level: LEVEL 1 — local UI. Domain: Profile / More. Branch: `feat/s1-student-registration`. HEAD before/after this subtask: `626b5fa67ade7a4510691f4d35a5ec3598c886d9`؛ no commit/push by this subtask.

## التغيير

حُذف قسم Authentication الذي لم يضم سوى مفتاحين disabled بقيمة false من [security_screen.dart](../lib/features/shared/presentation/screens/security_screen.dart). لم تكن القيمة مرتبطة بحالة إعداد الحساب؛ لم يعد المستخدم يرى مفاتيح تبدو إعدادات حقيقية. بقيت روابط `/sessions` و`/change-password` كما هي. القائمة القديمة كانت غير دقيقة في أن callback فارغ وأن تغيير كلمة المرور لا يفتح؛ المصدر قبل الإصلاح كان `onChanged: null` والnavigation موجودًا بالفعل.

Architecture impact: no domains, routes, providers, repository paths, permissions, or state-management changes. S1/S2/S3 unchanged. Attendance S3 postponed per coordinating agent's user update.

Design System: existing HorusPageScaffold/HorusCard/HorusAppBar and DS1 spacing/theme retained; no new visual tokens or translations. Existing responsive max width and directional page padding retained.

Security impact: no biometric/MFA workflow introduced or claimed; no auth guard, RBAC, RLS, identity, or credential logic changes. Session revocation debt remains as previously documented.

Database/Production: unchanged and not accessed by this subtask.

## التحقق

- `dart format` via direct SDK Dart binary: PASS, 2 files formatted, new test adjusted only. Wrapper first attempt could not write SDK cache; direct binary succeeded.
- `flutter test --no-pub test/features/settings/security_screen_test.dart`: PASS, 14/14, exit 0 in the final run.
- New [security_screen_test.dart](../test/features/settings/security_screen_test.dart) covers 390/768/1440 logical pixels × Arabic RTL/English LTR × Light/Dark with 1.5 text scaling; unsupported labels/switches absent, supported actions present, no layout exception; tapping each action reaches its matching destination through GoRouter.
- First test attempt failed due to deferred locale fixture race and an incorrect routeInformationProvider assertion for push despite destination rendering. Fixture now awaits locale loading through `tester.runAsync`; observable destination assertion retained. An intermediate awaited-deferred run was interrupted while hung in Flutter fake async. Final run passed all scenarios without suppression or skipped tests.
- Analyze/Lint: NOT RUN by this subtask; coordinator runs combined validation.
- Builds: NOT RUN by this subtask; no target/build wiring change.
- Runtime verification level: source/widget only; no device/browser/OS deep-link certification. Navigation test uses destination fixture pages, so it proves Security link wiring, not backend session/password workflows.
- Guards: clean-code-guard clean; test-guard found no remaining issues; docs-guard checked report claims against source/test output.
- `git diff --check`: PASS, exit 0 after writing the final report. Scoped `dart format --output=none --set-exit-if-changed` also passed, 2 files/0 changed.

## الخطوة التالية: deep links

ابدأ بحل required ProfessorProfile payload للروابط القائمة مع إبقاء guard قبل fetch. `professorProfileProvider` و`professorProfileByIdProvider` موجودان في professor_repository.dart؛ Manage TAs يستخدم self provider فعليًا. استخدم self fallback فقط للمديرين حيث يثبت عقدهم self؛ Professor Profile العام يحتاج ID محددًا ومصرحًا بدل افتراض أن غياب ID يعني current user. أبق recovery للطلب الذي لا يحدد هوية أو للمرفوض، وأضف loading/notFound/error/identity-switch tests. College Portal يعتمد StaticCollegeData ولا يجوز استبداله بـ backend CollegeModel دون mapping صريح. لا schema/RLS/S2/S3 work مطلوب أو مأذون ضمن التوصية. تفاصيل 11 required extras موثقة في [02_P0_AUDIT.md](02_P0_AUDIT.md).
