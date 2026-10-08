# تدقيق P0 بعد CI

تاريخ الفحص: 2026-10-04. هذا تقرير مصدر فقط قبل إصلاح البنود؛ لا يثبت نجاح runtime أو إعداد Supabase Cloud. اتُّبع ترتيب `Backlog.md`: Attendance ثم Password ثم Security ثم Deep links.

## نطاق الفحص

- الفرع عند بدء الفحص: `feat/s1-student-registration`؛ HEAD: `626b5fa67ade7a4510691f4d35a5ec3598c886d9`.
- قُرئ `AGENTS.md` كاملًا، وقُرئت عقود ARCH1/ARCH5/S2/S3 وتقارير ARCH7 وPOST-ARCH وU-POLISH ذات الصلة. مرجع التصميم هو [DESIGN_SYSTEM.md](../docs/DESIGN_SYSTEM.md).
- حالة worktree عند البدء شملت تعديلات مستخدم في `AGENTS.md` و`docs/S2_BLOCKING_DECISIONS.md` و`lib/core/auth/auth_provider.g.dart` وملفات غير متتبعة. لم تُعدّل هذه الملفات بواسطة هذا الفحص.
- الملكية: Attendance في Courses؛ Password وSecurity في Profile / More مع Auth/System؛ deep links في shared navigation وdomains الحالية.
- تأثير هذا التقرير LEVEL 0. لم يتغير source أو schema؛ لم يُستخدم backend أو production ولم يحدث commit أو push بواسطة هذا الفحص.

## 1. Attendance — مانع مرحلة، وليس إصلاح Flutter محليًا

الحالات الأربع المذكورة في القائمة موجودة فعلًا: `public.attendance_status` في [003_types.sql](../supabase/migrations/003_types.sql) و`AttendanceStatus` في [academic_records.dart](../lib/features/academic/data/models/academic_records.dart). حالة `unknown` في Dart تحمي قراءة قيمة غير معروفة ولا يجوز كتابتها.

المسار الحالي هو `AttendanceScreen` → `studentAttendanceProvider` → `AcademicRepository.getStudentAttendanceRecords` → `public.attendance`، مع هوية المستخدم الحالي وpage size 50 وتصفية course اختيارية. عقد [ARCH5_COURSE_WORKSPACE_CONTRACT.md](../docs/ARCH5_COURSE_WORKSPACE_CONTRACT.md) يحدد هذه الواجهة قراءة طالب فقط؛ الموظف يتلقى unavailable في workspace.

جدول `attendance` في [006_academic.sql](../supabase/migrations/006_academic.sql) يرتبط بـ student/course/date ويملك unique لهذه الثلاثة. لا يملك `session_id` أو حقول إلغاء جلسة في هذا العقد. سياسات الكتابة في [20260928222244_close_audit_authorization_findings.sql](../supabase/migrations/20260928222244_close_audit_authorization_findings.sql) تتطلب recorder الحالي وصلاحية `attendance.manage` وعلاقة تدريس course وapproved enrollment؛ هذا لا يثبت تكليف المدرس بالجلسة ذاتها أو نافذة زمنية بخادم.

المطلوب: Present/Absent فقط، نافذة البداية وحتى end−15m، استثناء cancelled من denominator، 20% At Limit و>20% Deprived وتأثير F؛ كلها S3 صراحةً وفق `AGENTS.md` §59 و[ARCH5_S2_S3_BOUNDARY.md](../docs/ARCH5_S2_S3_BOUNDARY.md). S3 حالة NOT_STARTED. لا يُنفذ ذلك ضمن إصلاح P0 عام؛ يتطلب بدء S3 صراحةً وعقد جلسات/migration وتصميم حفظ التاريخ وتفويض اختبارات محلية. لا تحذف late/excused أو تعيد تفسير البيانات القديمة من العميل.

أقل إجراء آمن الآن: تسجيل المانع والحفاظ على القراءة الحالية. خطة S3 المستقبلية يجب أن تغطي server clock وحدود start/end−15m، المدرس المكلف مقابل غير المكلف، TA وhead غير المكلفين، الطالب/anonymous الممنوعين، cancelled denominator، 20% بالضبط وفوقه، تعديل التسجيل وتدقيقه، وحماية S1 cohort/semester integrity. علاقة F يجب أن تتفق مع S2 المعتمد دون بدء S2-3/4 ضمن هذا الفحص.

دين مستقل ظهر في المصدر ولم يُصلح: `AttendanceScreen` يسمي النسبة `overall_attendance` لكنه يحسبها من الصفحة الحالية فقط؛ و`_SparklinePainter` يقسم على `data.length - 1` مع معالجة empty فقط، مما يستدعي فحص حالة سجل واحد. يمكن معالجة صدق عرض الصفحة وrender edge case في مهمة منفصلة دون تطبيق قواعد S3.

## 2. Password — تعارض policy حقيقي، raw exception ادعاء قديم

[change_password_screen.dart](../lib/features/settings/presentation/screens/change_password_screen.dart) يرفض أقل من 6 ويعرض مفتاح `password_must_be_at_least_6_ch`. [supabase/config.toml](../supabase/config.toml) يحدد `minimum_password_length = 12` و`password_requirements = "lower_upper_letters_digits_symbols"`. تسجيل guest يتحقق من 12 فقط في [guest_registration_screen.dart](../lib/features/auth/presentation/screens/guest_registration_screen.dart)، دون فحص المكونات المطلوبة. هذه فجوة حقيقية في validation/copy بين شاشات إنشاء كلمة المرور وعقد auth المحلي.

ادعاء عرض `AuthException.message` مباشرة ليس صحيحًا للمصدر الحالي: الشاشة تستخدم `AppErrorMapper.safeMessage`، و`authControllerProvider.updatePassword` يحوّل الخطأ عبر `AppErrorMapper.map` بعد استدعاء Supabase `updateUser`. المشكلة المتبقية أن `_message` في [app_error_mapper.dart](../lib/core/error/app_error_mapper.dart) ينتج نصًا إنجليزيًا ثابتًا، لا localization. mapper يعرف `weak_password` ولكنه يرجعه كرسالة validation عامة.

أقل إصلاح: policy مشتركة في Auth/System تطابق العقد المحلي (12 + lowercase/uppercase/digit/symbol) تُستخدم لإنشاء كلمة المرور في Change Password وGuest؛ رسائل وحالة weak password localized للأربع لغات، مع backend مرجعًا نهائيًا للقبول. لا تفرض policy إنشاء جديدة على Login كي لا تمنع كلمات مرور تاريخية قبل أن يقرر الخادم ذلك، ولا تغيّر production config.

الاختبار المقترح: طول 11/12، كل مكون مفقود، صحيح ومتطابق/غير متطابق، عدم استدعاء updateUser للقيمة المرفوضة، نجاح فقط بعد تأكيد backend، عدم ظهور raw exception، network/rate-limit/weak-password، العربية RTL واللغات الأخرى وLight/Dark والمقاسات الثلاثة. توجد بداية coverage في [app_error_mapper_test.dart](../test/core/error/app_error_mapper_test.dart)، ولا توجد من البحث الموجه اختبارات Change Password أو policy متخصصة.

## 3. Security — الادعاءات التنفيذية قديمة، الصدق البصري قابل للتحسين

في [security_screen.dart](../lib/features/shared/presentation/screens/security_screen.dart) المفتاحان Biometrics و2FA قيمتهما false و`onChanged: null`، أي disabled فعلًا وليس callback فارغًا. زر Change Password يفتح `/change-password` بالفعل، وSessions يفتح `/sessions`.

لا توجد في الشاشة حالة backend أو enrollment للمفتاحين؛ عرض false قد يوحي بأن هذا يعكس إعداد الحساب. أقل إصلاح صادق في نطاق P0 هو إزالة القسم/التحكمين غير المدعومين، أو استخدام unavailable واضحة localized إذا كان استمرار عرضها مطلوبًا. لا تنفذ MFA أو biometrics افتراضيًا ولا تصف الخيارين بأنهما مكتملان. حافظ على navigation العامل لكلمة المرور والجلسات وpermission guard.

الاختبار المقترح: غياب المفاتيح الشكلية أو دلالة unavailable، فتح Password/Sessions من الشاشة، Light/Dark وRTL/LTR وCompact/Medium/Expanded وtext scaling. لا حاجة schema لهذا الإصلاح العرضي.

## 4. Deep links — limitation مؤكدة لكن محمية من crash

[route_arguments.dart](../lib/core/router/route_arguments.dart) يتحقق من نوع extra، ويعرض `RouteArgumentRecoveryScreen` عند فقد required payload. [route_arguments_test.dart](../test/core/router/route_arguments_test.dart) يثبت recovery لروابط professor/institution/onboarding ومثال wrong type. لا يصح وصف هذا crash عام؛ لكنه لا يعيد بناء بيانات الوجهة عند direct URL/restore.

الرابطان `academicRoutes` و`homeRoutes` و`onboardingRoutes` يحتفظون بـ 11 required extras موثقة في [ARCH1_ROUTE_DOMAIN_MAP.md](../docs/ARCH1_ROUTE_DOMAIN_MAP.md). Professor Profile وManage TAs/Groups/Chat تعتمد `ProfessorProfile`؛ College Portal يعتمد `StaticCollegeData`؛ Department Detail يعتمد `DepartmentModel` مع `Color`. `/professor-dashboard` و`/dashboard` و`/control` و`/home` أصبحت redirects إلى primary domains، وليس dashboard مفقود profile كما توحي القائمة القديمة. Course Workspace الحالي يعتمد `courseId` في path ولا يحتاج extra.

إمكانية إعادة الاستخدام: [professor_repository.dart](../lib/features/academic/data/repositories/professor_repository.dart) يملك `getFullProfessorProfile(id)` و`professorProfileProvider` للهوية الحالية و`professorProfileByIdProvider`. Manage TAs يعيد جلب current profile فعلًا رغم required constructor payload. [institutional_repository.dart](../lib/features/institutional/data/repositories/institutional_repository.dart) يملك قراءات typed colleges/departments. College Portal يستخدم catalog type مختلفًا؛ لا تفترض أن backend UUID يساوي static catalog ID أو أن اللون هو authorization context.

أقل إصلاح متماسك: resolver في domain يستخدم ID موثوقًا في URL حين يتوفر، وprovider/repository الموجود، ويعرض loading/notFound/denied/retry؛ يحتفظ بالعناوين القديمة والpayload producers والguards. لمديري professor يمكن تعويض extra بهوية الحالي حيث يثبت source أن هذه وجهة self؛ لا تخمّن هوية professor عام من عدم وجود ID ولا تعرض بيانات شخص آخر. المسارات المؤسسية تحتاج mapping صريحًا بين route ID والعقد الحقيقي قبل تحويلها، دون schema أو توسيع RLS.

حدود الأمان: client guard يستمر قبل أي resolve؛ backend RLS يبقى مرجعًا؛ invalid ID وdenied وidentity switch تمسح/تعزل state. تغيير route behavior يحتاج LEVEL 2 على الأقل، وLEVEL 3 إذا تبدل identity/data flow. لا تضف domain أو route primary أو تشغيل S2/S3 من أجل حل الرابط.

الاختبار المقترح: فتح مباشر دون extra، typed extra القديم، ID صحيح/مجهول/غير مصرح، retry بعد network error، signed out ثم recovery حيث يسمح auth contract، تبديل الحساب، back navigation، deep-link permission denial، redirects التاريخية، selected primary shell. شمل route map/guards الحالية وbuild web/Android عند تغيير platform wiring؛ اختبارات widget لا تثبت OS link registration أو بريد account recovery.

## تحقق هذا التدقيق

تمت مقارنة الادعاءات بالمصدر باستخدام docs-guard. هذا التقرير LEVEL 0: application tests/analyze/lint/builds NOT RUN أثناء الفحص، database/production NOT ACCESSED، source/runtime execution NOT RUN أثناء الفحص. `git diff --check` نجح exit 0 بعد كتابة التقرير. لم ينفذ هذا الفحص Attendance/Password/Security/Deep-link behavior ولم يعدّل backlog التاريخي. تنفيذ Security اللاحق ونتائج اختباره مسجلة منفصلة في [04_SECURITY_REPORT.md](04_SECURITY_REPORT.md).
