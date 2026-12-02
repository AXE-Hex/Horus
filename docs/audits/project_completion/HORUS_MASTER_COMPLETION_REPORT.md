# HORUS — التقرير الرئيسي لاكتمال المشروع والتحقق

لقطة التدقيق بتاريخ 27 نوفمبر 2026، Africa/Cairo. مرجع الحالة هو [المتتبع الرسمي](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md). راجعت المسارات الحالية، الربط بين الشاشة والمستودع والخادم للرحلات المحورية، ملفات الترحيل وتعدادات قاعدة معزولة، وأعدت التحليل و247 اختبارًا مركّزًا. تشير الأدلة السابقة إلى البيئة والنسخة التي شغّلتها.


## 1. الخلاصة التنفيذية

HORUS تطبيق Alpha متعدد الأدوار. توجد رحلات مثبتة للتسجيل والإرشاد وحضور الجلسات وبعض إجراءات التقييم والمواد. يعمل مخزن المسودات ومعاينة الصور والفيديو في النطاق المختبر. مسارات الاعتماد النهائي، وحقوق النشر، ومعظم المكاتب الأكاديمية، والقبول الإنتاجي الكامل ما زالت مفتوحة. لا يوجد دور أكاديمي أو وحدة كاملة مصدّق عبر كل الأدوار والأجهزة والإجراءات. نقطة العمل AFM-VIDEO-001 بعد رفع MP4 خاص وإيقافه واستئنافه داخل الحوار عبر Chromium.

## 2. البنية وتاريخ المشروع

أول التزام في سلالة HEAD هو 3253d72 في 21 فبراير 2026. تحتوي السلالة على 222 التزامًا، وآخرها في نوفمبر. تغييرات H13 والأكاديميات الحالية محلية وأحدث من HEAD. يستخدم المشروع Flutter وDart، Riverpod 3، GoRouter، Slang وMaterial 3. يربط مُنظِّم GoRouter حالة التنقل بالهوية ويستخدم StatefulShellRoute.indexedStack. تعمل المستودعات فوق Supabase Auth وPostgREST/RPC وStorage وRealtime. قرار الوصول للبيانات ينفذ في PostgreSQL أو العقد الخادمي. [مواصفات التبعيات](../../../pubspec.yaml) · [التوجيه](../../../lib/core/router/app_router.dart) · [حدود التنقل](../../../lib/core/router/route_guard.dart)

| المجلد | ملفات Dart أولية | ملفات مستودعات | مواضع تركيب Provider | مواضع ربط تفاعل |
| --- | --- | --- | --- | --- |
| [academic](../../../lib/features/academic) | 72 | 7 | 37 | 167 |
| [auth](../../../lib/features/auth) | 5 | 0 | 1 | 14 |
| [colleges](../../../lib/features/colleges) | 13 | 0 | 6 | 17 |
| [enrollment](../../../lib/features/enrollment) | 23 | 3 | 16 | 34 |
| [feed](../../../lib/features/feed) | 22 | 1 | 4 | 49 |
| [institutional](../../../lib/features/institutional) | 5 | 1 | 5 | 0 |
| [messaging](../../../lib/features/messaging) | 74 | 3 | 35 | 198 |
| [navigation](../../../lib/features/navigation) | 1 | 0 | 0 | 3 |
| [onboarding](../../../lib/features/onboarding) | 13 | 1 | 1 | 25 |
| [profiles](../../../lib/features/profiles) | 7 | 2 | 3 | 0 |
| [settings](../../../lib/features/settings) | 16 | 1 | 2 | 42 |
| [shared](../../../lib/features/shared) | 20 | 1 | 3 | 13 |
| [splash](../../../lib/features/splash) | 1 | 0 | 0 | 0 |
| [students](../../../lib/features/students) | 9 | 0 | 0 | 5 |
| [university](../../../lib/features/university) | 2 | 0 | 0 | 2 |
| [welcome](../../../lib/features/welcome) | 1 | 0 | 0 | 2 |

يشمل النطاق المتقاطع الهوية والثيم والتوطين والتخطيط المشترك وSupabase وCI. الأعداد تحت ملفات Dart الأولى تستبعد الملفات المولدة ذات اللاحقتين g.dart وfreezed.dart، والمواضع النحوية تساعد على توجيه فحص كل إجراء.

## 3. المقامات ونسب الإنجاز

| مجموعة القياس | المقام | محقق في نطاقه | باقٍ | طريقة القراءة |
| --- | --- | --- | --- | --- |
| المتطلبات الذرية الأصلية F/T/V | 2,368 | 4 | 2,364 | 2,337 غير محققة و27 محجوبة. الإغلاق في السجل 0.17% |
| المهام الذرية في فئات الأدوار العشر | 702 | 4 | 698 | 671 غير محققة و27 محجوبة. 0.57% من المقام المخصص للأدوار |
| حالات STU/ADV وAFM وخمس حالات TAS | 20 | 15 | 5 | 3 محجوبة، 1 قيد التنفيذ، 1 غير مبدوء. 75.00% لهذه الحالات |
| حالات الملفات AFM | 8 | 4 | 4 | 2 محجوبتان، 1 قيد التنفيذ، 1 غير مبدوء. 50.00% للحالات |
| H13 بحالة صريحة في الجداول | 84 | 57 | 27 | 12 قيد التنفيذ، 13 غير مبدوءة، 2 محجوبتان. 67.86% إغلاق بنود، مع تداخل مراتب أب وابن |
| قرارات السلطة المؤسسية H13 | 21 | 0 | 21 | 0.00% موثقة رسميًا |
| V4 بحالة صريحة | 280 | 69 | 211 | 4 قيد التنفيذ، 207 غير مبدوءة. البرنامج متوقف وقابل للاستئناف |

إعادة العد تعتمد معرفات F/T/V الفريدة في سجل Complete task register. تُقرأ جداول الحالات الملحقة حسب آخر صف يحمل تصنيفًا صريحًا لكل معرف، وتعود حالات TAS إلى السجل الذري نفسه. القسمة هي عدد VERIFIED_DONE على عدد عناصر المجموعة. توجد مستويات أب وابن وتداخل بين حزم العمل والمصدر. [المقامات والجرد القابل للمعالجة](HORUS_IMPLEMENTATION_INVENTORY.csv)

**النسبة الإجمالية لاكتمال التطبيق غير قابلة للإثبات.** 173 حزمة تخطيط و35 فئة تشمل المتطلبات والقبول، ولم تتوافر مطابقة شاملة بين المتطلبات الجوهرية والمنتج الحالي. نسبة الإغلاق الإداري في المتتبع لا تقيس نسبة عمل التطبيق. UI/UX وBackend والتغطية الآلية لا تملك مقام قبول شاملًا؛ البدائل هي تعداد المصدر، حالة كل رحلة واختبارات مستقلة.


التصنيفات المعتمدة: VERIFIED_DONE تنفيذ محقق داخل نطاق الحالة. IMPLEMENTED_UNVERIFIED يوجد تنفيذ ولم تكتمل أدلة القبول. PARTIALLY_IMPLEMENTED توجد خطوات قابلة للاستخدام مع أجزاء غائبة. IN_PROGRESS عمل نشط مفتوح. BLOCKED حجب موثق. NOT_STARTED متطلب محدد لم يبدأ. NOT_APPLICABLE خارج النطاق الموثق. تظل خانة التنفيذ في CSV فارغة للحالات التي يسجلها المتتبع UNVERIFIED ولم يثبت لها ربط كافٍ بالمصدر. يبقى وصف المتطلبات الأصلي باللغة التي سجل بها، لتسهيل المطابقة الحرفية.


## 4. الأدوار

21 معرف دور في المصدر، بينها تشغيلية وخارجية. ترتبط القدرات فعليًا بالتكليف والكلية والمقرر والشعبة، مع حالات مُشاهدة لطالب ومستجد وطالب منتظم ومعيد وأستاذ ومرشد وعميد بحسب العملية. لا يوجد دليل قبول كامل لأي دور. [معرّفات التشغيل](../../../lib/core/auth/role_types.dart) · [تقرير الأدوار](HORUS_ROLE_COMPLETION_MATRIX.md)

## 5. الوحدات

16 حزمة فعلية تحت lib/features و35 فئة منتجية وتشغيلية في الخطة. لكل فئة نتيجة مختلفة بين وجود الكود، نجاح حالة محددة، وبقاء اعتماد أو إجراء مفقود. [مصفوفة الوحدات](HORUS_MODULE_COMPLETION_MATRIX.md)

## 6. جرد المسارات

65 تعريفًا مصدرًا في تسعة ملفات و64 مسارًا فريدًا فعالًا بعد استبعاد تعريف /colleges-selection القديم. توجد تحويلات توافق ضمن العدد. وُجد 75 تصريح Widget عامًا مطابقًا للواحق Screen وPage وWorkspace وView وDialog وSheet وLanding في lib/features. يشمل ذلك نوافذ وعروضًا مضمّنة. جرد H13 السابق يحتوي 76 مرشح شاشة و781 عنصر تحكم و37 نافذة و65 تعريف مسار. لا يوجد مقام دقيق للشاشات المطلوبة أو المفقودة؛ لم يثبت قبول شاشة كاملة وفق البنود العشرة لجميع حالاتها. [جرد الإجراءات السابق](../../../docs/audits/academic_authorization/UI_SCREEN_ACTION_COVERAGE.csv) · [تصريحات الواجهات الحالية](HORUS_IMPLEMENTATION_INVENTORY.csv)

| المسار | عناصر بناء الشاشة المرصودة | المجموعة | بوابة المصدر | الدليل | المصدر |
| --- | --- | --- | --- | --- | --- |
| /grades | GradesScreen | academic | viewGrades | دليل حالة محدودة | [academic_routes.dart:22](../../../lib/core/router/routes/academic_routes.dart) |
| /transcript | TranscriptScreen | academic | viewGrades | دليل دخول مرئي مؤرخ | [academic_routes.dart:24](../../../lib/core/router/routes/academic_routes.dart) |
| /progress | AcademicProgressScreen | academic | viewGrades, viewStudentProgress | دليل دخول مرئي مؤرخ | [academic_routes.dart:28](../../../lib/core/router/routes/academic_routes.dart) |
| /subject-result | SubjectResultsScreen | academic | viewGrades | دليل حالة محدودة | [academic_routes.dart:32](../../../lib/core/router/routes/academic_routes.dart) |
| /specialization-projects | SpecializationProjectsScreen | academic | viewProfile | جرد مصدر | [academic_routes.dart:36](../../../lib/core/router/routes/academic_routes.dart) |
| /action-plan | ActionPlanScreen | academic | viewGrades | دليل حالة محدودة | [academic_routes.dart:40](../../../lib/core/router/routes/academic_routes.dart) |
| /schedule | DailyScheduleScreen | academic | viewSchedule, manageSchedules, manageGrades, manageAttendance | دليل دخول مرئي مؤرخ | [academic_routes.dart:44](../../../lib/core/router/routes/academic_routes.dart) |
| /schedule-builder | ScheduleBuilderScreen | academic | manageSchedules | دليل دخول مرئي مؤرخ | [academic_routes.dart:48](../../../lib/core/router/routes/academic_routes.dart) |
| /exam-schedule | ExamScheduleScreen | academic | viewSchedule, manageSchedules | دليل دخول مرئي مؤرخ | [academic_routes.dart:52](../../../lib/core/router/routes/academic_routes.dart) |
| /attendance | AttendanceReferenceScreen | academic | viewAttendance, manageAttendance | دليل حالة محدودة | [academic_routes.dart:56](../../../lib/core/router/routes/academic_routes.dart) |
| /professor-profile | RouteArgumentRecoveryScreen, ProfessorProfileScreen | academic | viewProfile, manageGrades, manageCourses | جرد مصدر | [academic_routes.dart:60](../../../lib/core/router/routes/academic_routes.dart) |
| /professor-dashboard | Redirect | academic | manageGrades, manageCourses | جرد مصدر / تحويل | [academic_routes.dart:75](../../../lib/core/router/routes/academic_routes.dart) |
| /manage-tas | RouteArgumentRecoveryScreen, ManageTasScreen | academic | manageTAs | جرد مصدر | [academic_routes.dart:80](../../../lib/core/router/routes/academic_routes.dart) |
| /manage-groups | RouteArgumentRecoveryScreen, ManageGroupsScreen | academic | manageGroups | جرد مصدر | [academic_routes.dart:96](../../../lib/core/router/routes/academic_routes.dart) |
| /professor-chat | RouteArgumentRecoveryScreen, ProfessorChatScreen | academic | accessMessaging | جرد مصدر | [academic_routes.dart:110](../../../lib/core/router/routes/academic_routes.dart) |
| /login | LoginScreen | auth | Public entry | دليل حالة محدودة | [auth_routes.dart:8](../../../lib/core/router/routes/auth_routes.dart) |
| /forgot-password | ForgotPasswordScreen | auth | Public entry | دليل دخول مرئي مؤرخ | [auth_routes.dart:10](../../../lib/core/router/routes/auth_routes.dart) |
| /guest-registration | GuestRegistrationScreen | auth | Public entry | دليل دخول مرئي مؤرخ | [auth_routes.dart:14](../../../lib/core/router/routes/auth_routes.dart) |
| /access-pending | AccessPendingScreen | auth | Auth / scoped resolver | جرد مصدر | [auth_routes.dart:18](../../../lib/core/router/routes/auth_routes.dart) |
| /registration | RegistrationScreen | enrollment | enrollCourses, manageEnrollments | دليل حالة محدودة | [enrollment_routes.dart:11](../../../lib/core/router/routes/enrollment_routes.dart) |
| /payment | PaymentScreen | enrollment | viewFinance | دليل دخول مرئي مؤرخ | [enrollment_routes.dart:14](../../../lib/core/router/routes/enrollment_routes.dart) |
| /invoices | InvoicesScreen | enrollment | viewFinance | دليل دخول مرئي مؤرخ | [enrollment_routes.dart:16](../../../lib/core/router/routes/enrollment_routes.dart) |
| /advisor-approval | AdvisorApprovalScreen | enrollment | approveEnrollments, adviseStudents | دليل حالة محدودة | [enrollment_routes.dart:20](../../../lib/core/router/routes/enrollment_routes.dart) |
| /dean-assignment | DeanAdvisorAssignmentScreen | enrollment | assignAdvisors | دليل حالة محدودة | [enrollment_routes.dart:24](../../../lib/core/router/routes/enrollment_routes.dart) |
| /create-post | CreatePostScreen | feed | createPost | جرد مصدر | [feed_routes.dart:9](../../../lib/core/router/routes/feed_routes.dart) |
| /control | Redirect | home | manageSchedules, manageCourses, manageEnrollments, approveEnrollments, adviseStudents, assignAdvisors | جرد مصدر / تحويل | [home_routes.dart:12](../../../lib/core/router/routes/home_routes.dart) |
| /dashboard | Redirect | home | viewGrades, manageGrades, viewStudentProgress | دليل دخول مرئي مؤرخ / تحويل | [home_routes.dart:13](../../../lib/core/router/routes/home_routes.dart) |
| /home | Redirect | home | viewProfile | جرد مصدر / تحويل | [home_routes.dart:14](../../../lib/core/router/routes/home_routes.dart) |
| /digital-id | DigitalIDScreen | home | viewProfile | دليل دخول مرئي مؤرخ | [home_routes.dart:16](../../../lib/core/router/routes/home_routes.dart) |
| /college-portal | RouteArgumentRecoveryScreen, AcademicEntryRouteScreen, AcademicProgramsScreen, CollegePortalScreen | home | viewProfile | جرد مصدر | [home_routes.dart:23](../../../lib/core/router/routes/home_routes.dart) |
| /language-selection | LanguageScreen | onboarding | Public entry | جرد مصدر | [onboarding_routes.dart:34](../../../lib/core/router/routes/onboarding_routes.dart) |
| /ui-style-selection | Resolver / builder | onboarding | Public entry | جرد مصدر | [onboarding_routes.dart:38](../../../lib/core/router/routes/onboarding_routes.dart) |
| /theme-selection | ThemeScreen | onboarding | Public entry | جرد مصدر | [onboarding_routes.dart:44](../../../lib/core/router/routes/onboarding_routes.dart) |
| /splash | SplashScreen | onboarding | Public entry | جرد مصدر | [onboarding_routes.dart:47](../../../lib/core/router/routes/onboarding_routes.dart) |
| /colleges-selection | CollegesScreen | onboarding | viewProfile | تعريف مستبعد | [onboarding_routes.dart:49](../../../lib/core/router/routes/onboarding_routes.dart) |
| / | WelcomeScreen | onboarding | Public entry | جرد مصدر | [onboarding_routes.dart:52](../../../lib/core/router/routes/onboarding_routes.dart) |
| /welcome | WelcomeScreen | onboarding | Public entry | دليل دخول مرئي مؤرخ | [onboarding_routes.dart:53](../../../lib/core/router/routes/onboarding_routes.dart) |
| /transition | TransitionScreen | onboarding | Public entry | جرد مصدر | [onboarding_routes.dart:55](../../../lib/core/router/routes/onboarding_routes.dart) |
| /staff-rating-detail | RouteArgumentRecoveryScreen, StaffRatingDetailScreen | onboarding | submitRatings, viewGrades | جرد مصدر | [onboarding_routes.dart:74](../../../lib/core/router/routes/onboarding_routes.dart) |
| /submit-rating | RouteArgumentRecoveryScreen, SubmitRatingScreen | onboarding | submitRatings, viewGrades | جرد مصدر | [onboarding_routes.dart:91](../../../lib/core/router/routes/onboarding_routes.dart) |
| /department-detail | RouteArgumentRecoveryScreen, AcademicEntryRouteScreen, DepartmentDetailScreen | onboarding | viewProfile | جرد مصدر | [onboarding_routes.dart:108](../../../lib/core/router/routes/onboarding_routes.dart) |
| /academic-staff | RouteArgumentRecoveryScreen, AcademicStaffScreen | onboarding | viewProfile | جرد مصدر | [onboarding_routes.dart:139](../../../lib/core/router/routes/onboarding_routes.dart) |
| /college-details | RouteArgumentRecoveryScreen, CollegeDetailsScreen | onboarding | viewProfile | جرد مصدر | [onboarding_routes.dart:156](../../../lib/core/router/routes/onboarding_routes.dart) |
| /college-departments | RouteArgumentRecoveryScreen, AcademicDepartmentsScreen, CollegeDepartmentsScreen | onboarding | viewProfile | جرد مصدر | [onboarding_routes.dart:173](../../../lib/core/router/routes/onboarding_routes.dart) |
| /feed | FeedScreen | primary | viewProfile, accessForums | دليل دخول مرئي مؤرخ | [primary_routes.dart:17](../../../lib/core/router/routes/primary_routes.dart) |
| /conversations | ConversationListScreen | primary | accessMessaging | دليل حالة محدودة | [primary_routes.dart:25](../../../lib/core/router/routes/primary_routes.dart) |
| /conversations/:conversationId | ConversationThreadScreen | primary | Parent route + resource check | جرد مصدر | [primary_routes.dart:29](../../../lib/core/router/routes/primary_routes.dart) |
| /courses | CoursesScreen | primary | enrollCourses, manageCourses, manageGrades, manageAttendance | دليل دخول مرئي مؤرخ | [primary_routes.dart:43](../../../lib/core/router/routes/primary_routes.dart) |
| /courses/:courseId | CourseWorkspaceScreen | primary | Parent route + resource check | دليل حالة محدودة | [primary_routes.dart:47](../../../lib/core/router/routes/primary_routes.dart) |
| /courses/:courseId/:section | CourseWorkspaceScreen | primary | Parent route + resource check | دليل حالة محدودة | [primary_routes.dart:53](../../../lib/core/router/routes/primary_routes.dart) |
| /university | UniversityHomeScreen | primary | Auth / scoped resolver | جرد مصدر | [primary_routes.dart:84](../../../lib/core/router/routes/primary_routes.dart) |
| /more | ProfileMoreLandingScreen | primary | Auth / scoped resolver | جرد مصدر | [primary_routes.dart:94](../../../lib/core/router/routes/primary_routes.dart) |
| /colleges-selection | CollegesScreen | primary | viewProfile | دليل دخول مرئي مؤرخ | [primary_routes.dart:103](../../../lib/core/router/routes/primary_routes.dart) |
| /settings | SettingsScreen | settings | editOwnProfile | دليل دخول مرئي مؤرخ | [settings_routes.dart:12](../../../lib/core/router/routes/settings_routes.dart) |
| /my-access | MyAccessScreen | settings | Auth / scoped resolver | دليل حالة محدودة | [settings_routes.dart:16](../../../lib/core/router/routes/settings_routes.dart) |
| /profile | ProfileScreen | settings | editOwnProfile | دليل دخول مرئي مؤرخ | [settings_routes.dart:19](../../../lib/core/router/routes/settings_routes.dart) |
| /change-password | ChangePasswordScreen | settings | editOwnProfile | دليل حالة محدودة | [settings_routes.dart:21](../../../lib/core/router/routes/settings_routes.dart) |
| /about | AboutScreen | settings | viewProfile | جرد مصدر | [settings_routes.dart:24](../../../lib/core/router/routes/settings_routes.dart) |
| /privacy-policy | PrivacyPolicyScreen | settings | viewProfile | جرد مصدر | [settings_routes.dart:26](../../../lib/core/router/routes/settings_routes.dart) |
| /biometrics | SecurityScreen | shared | editOwnProfile | جرد مصدر | [shared_routes.dart:11](../../../lib/core/router/routes/shared_routes.dart) |
| /sessions | SessionsScreen | shared | editOwnProfile | جرد مصدر | [shared_routes.dart:15](../../../lib/core/router/routes/shared_routes.dart) |
| /notifications | NotificationsScreen | shared | viewNotifications | دليل دخول مرئي مؤرخ | [shared_routes.dart:19](../../../lib/core/router/routes/shared_routes.dart) |
| /forums | ForumsScreen | shared | accessForums | جرد مصدر | [shared_routes.dart:22](../../../lib/core/router/routes/shared_routes.dart) |
| /support | SupportScreen | shared | Auth / scoped resolver | جرد مصدر | [shared_routes.dart:23](../../../lib/core/router/routes/shared_routes.dart) |
| /tutorials | TutorialsScreen | shared | viewProfile | جرد مصدر | [shared_routes.dart:25](../../../lib/core/router/routes/shared_routes.dart) |

أعاد التدقيق تحليل AST لـ382 ملف Dart أوليًا في lib، فأنتج 1,062 مرشحًا حاليًا (878 control_candidate، 81 screen_candidate، 65 route_declaration، 38 overlay_entry). تُدرج صفوف CURRENT-AST في CSV المصدر والسطر وبصمة الملف، واسم handler عندما يظهر بصيغة قابلة للاستخراج. يظهر التكرار بين هذه الصفوف وجرد Route وتعريفات الشاشة بسبب اختلاف المنظور. الشواهد السابقة لازالت تحتفظ بحالتها.

يشمل /courses/:courseId/:section عشرة مفاتيح. assignments يعرض عدم التوافر. groups يشارك فرع People. files تحويل قديم إلى materials. [أقسام المقرر](../../../lib/features/academic/presentation/screens/course_workspace_screen.dart)

## 7. حالات مكتملة موثقة

كل صف يقتصر على العملية المشار إليها. تتضمن أدلة H13 وUI/UX أيضًا تكليف المرشد، تصحيح الحضور، مسودة الدرجات والمنشور، دون جمع ذلك مع المقام أعلاه. [رحلات D1 وR1 وT1 وT2](../../../docs/audits/academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) · [أدلة الواجهة](../../../docs/audits/ui_ux/2026-11-11/REPORT.md)

| الدور | المسار | النتيجة المثبتة | الدليل |
| --- | --- | --- | --- |
| طالب | /action-plan | قراءة خطة الطالب، والتحقق من الملكية وحالة الخطأ وإعادة المحاولة | [STU-ACTION-PLAN-001](../../../docs/audits/academic_roles/cases/STU-ACTION-PLAN-001.md) |
| طالب منتظم | /registration | اختيار ومراجعة وتأكيد ثم قراءة التسجيل بجلسة مستقلة ورفض القراءة الأجنبية | [STU-REGISTRATION-001](../../../docs/audits/academic_roles/cases/STU-REGISTRATION-001.md) |
| مستجد | /registration | عرض غياب الإعداد وحجب اختيار أو مراجعة غير متاحين | [STU-FRESHMAN-EMPTY-001](../../../docs/audits/academic_roles/cases/STU-FRESHMAN-EMPTY-001.md) |
| مستجد | /registration | فصل المعدل الرسمي عن بديل تخصيص أول فصل | [STU-FRESHMAN-FIRST-TERM-001](../../../docs/audits/academic_roles/cases/STU-FRESHMAN-FIRST-TERM-001.md) |
| مستجد | /registration | تأكيد ثلاثة تسجيلات عبر Chromium والتحقق المستقل ورفض التكرار | [STU-FRESHMAN-CONFIRM-001](../../../docs/audits/academic_roles/cases/STU-FRESHMAN-CONFIRM-001.md) |
| مرشد | /advisor-approval | قراءة خطة طالب معيّن ضمن الكلية والتكليف الساريين | [ADV-ACTION-PLAN-001](../../../docs/audits/academic_roles/cases/ADV-ACTION-PLAN-001.md) |
| مرشد | /advisor-approval | حفظ ملاحظة للطالب وإعادة قراءتها بشكل مستقل وحسم طلبين متزامنين | [ADV-ACTION-PLAN-WRITE-001](../../../docs/audits/academic_roles/cases/ADV-ACTION-PLAN-WRITE-001.md) |
| معيد | /courses/:courseId/schedule | حل الفصل النشط بالمعرّف وعرض المجموعة والشعبة معًا | [TAS-02-F01](../../../docs/audits/academic_roles/cases/TAS-02-F01.md) |
| معيد | /courses/:courseId/schedule | عرض غرفة ومبنى وطلاب الجلسة المعينة عند تبديل الشعبة | [TAS-02-F03](../../../docs/audits/academic_roles/cases/TAS-02-F03.md) |
| معيد | /courses/:courseId/attendance | فتح محادثة مصرح بها مع أستاذ الجلسة | [TAS-02-F04](../../../docs/audits/academic_roles/cases/TAS-02-F04.md) |
| معيد | /courses/:courseId/materials | رفع ورقة عمل وقراءة الطالب المسجل ورفض توقيعها خارج المقرر | [TAS-04-F01](../../../docs/audits/academic_roles/cases/TAS-04-F01.md) |
| طالب مقيد | /courses/:courseId/materials | معاينة PNG محمية ورفض خارج المقرر | [AFM-IMAGE-PREVIEW-001](../../../docs/audits/academic_roles/cases/AFM-IMAGE-PREVIEW-001.md) |
| طاقم معيّن | /courses/:courseId/materials | إنشاء مجلد خاص وجذر وفرع وإعادة قراءة | [AFM-DRAFT-FOLDERS-001](../../../docs/audits/academic_roles/cases/AFM-DRAFT-FOLDERS-001.md) |
| طاقم معيّن | /courses/:courseId/materials | رفع PNG/JPEG إلى المجلد والتحقق من البايتات والمعاينة | [AFM-FOLDER-FILE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-FILE-001.md) |
| طاقم معيّن | /courses/:courseId/materials | إعادة تسمية ونقل ونسخ وأرشفة واستعادة خاصة | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |

## 8. حالات جزئية

إنشاء ونشر وتسليم وتقييم التكليف ليست رحلة مستخدم كلية. تمر مسودات خاصة بعقود محلية. ثبت تقديم الدرجات وقراءة نتائج منشورة في عينة، وبقي اعتماد DEC-004. المالية تعرض الرصيد والفواتير بحسب البيانات المتاحة، بينما التحصيل والتسوية والاسترداد غير مثبتة. Messaging يملك اتصالًا وإرسالًا ووسائط خاصة، ويعرض بعض المكالمات والأدوات المستقبلية بوصفها مؤجلة. [تفصيل التغطية](HORUS_MODULE_COMPLETION_MATRIX.md)

## 9. العمل المفقود أو غير المؤكد

لا يظهر تدفق اعتماد مؤسسي كامل، أو إصدار رسمي للدرجات، أو لوحة خاصة لكل نائب ورئيس مكتب ولجنة. لم يثبت وجود دورة مكتملة للمكتبة والإسكان والبحث والتوظيف. الحالات ذات الجرد المصدري تحتاج تفاعلات قبول مستقلة. [خريطة الفجوات](HORUS_REMAINING_WORK_ROADMAP.md)

## 10. H13

قُيِّدت الحالات المرشحة بالرفض. ثبتت محليًا حواجز المراجع والكلية والجلسة والإصدار الحالي والمقترح وبعض الأدلة والطلبات والتدقيق. الحالات المؤسسية الـ21 كلها OPEN_REQUIRES_EXTERNAL_VERIFICATION. [حالة H13](HORUS_H13_AUTHORIZATION_STATUS.md)

## 11. الملفات والوسائط

ثبتت مجلدات متداخلة ونقل ونسخ وأرشفة واستعادة ورفع PNG/JPEG. أُثبت تشغيل WebM خاص بالمقرر ورفع MP4 H.264 خاص في ثلاث دفعات مع استئناف 18.5 MB من 6 MiB وتشغيله. الاستئناف بعد إعادة التشغيل والإلغاء الدائم والتنظيف والصيغ الإضافية تحتاج تنفيذًا أو تحققًا. يفتح PDF خارجيًا بحسب الإذن، ويبقى العارض الداخلي المرتبط بـ iOS 13 محجوبًا. [تدقيق الوسائط](HORUS_FILE_MEDIA_AUDIT.md)

## 12. UI/UX

توجد أدلة فعلية محدودة للدخول والخروج واستعادة جلسة المتصفح، والتصفح، وتحديد النتائج والجدول، وضوابط العربية والإنجليزية والفاتح والداكن. رُصدت أحجام هاتف ولوحي وسطح مكتب لحالات منتقاة. تكافؤ اللغات الأربع والاتجاهات والمقياس 200% والأخطاء ولوحة المفاتيح والأجهزة الأصلية على كامل التطبيق مفتوح. [التقرير واللقطات](../../../docs/audits/ui_ux/2026-11-11/REPORT.md) · [آخر أدلة الفيديو](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md)

## 13. الخادم وقاعدة البيانات

103 ترحيلات SQL مصدرية و51 ملف pgTAP. قرأ التدقيق في معاملة READ ONLY من HorusVideoStagingFresh تاريخ 103 ترحيلات من 001 إلى 20261126202248. عُدت 129 علاقة public و40 academic_authz و16 private و10 storage من الجداول والعروض، و240 سياسة public و30 storage و141 دالة public. يشمل عد الدوال تواقيع متعددة للأسماء نفسها ولا يحسب قابلية الاستدعاء. مداخل Edge الثلاثة هي password-recovery وchat-media وacademic-draft-upload. أثبتت قراءة سجل الترحيلات وإدارة Edge يوم التدقيق أن المضيف الافتراضي يسجل **42 ترحيلًا**، آخرها 20261102084713، ويحتوي **chat-media فقط**، ACTIVE بالإصدار 1 مع verify_jwt=true. يختلف السجل المحلي والمستضاف. المقارنة خاصة بالتاريخ ومخزون الوظائف، دون ادعاء تطابق شفرات SQL المتطابقة بالاسم. [إدارة مشروع Supabase](https://supabase.com/dashboard/project/reyvrbvdgojpnbecvzwn)

## 14. الاختبارات والبناء

أعاد التدقيق 247 اختبار Flutter في الأكاديميات ومسار استرجاع تشغيل المحادثات. نجح التحليل وcustom lint وفحص الموارد. الدفعة السابقة نجحت في 1,746 assertion على 51 ملف SQL، وستة اختبارات Deno وثلاثة عمليات بناء محلية. آخر اختبار Flutter شامل على الشجرة المحلية موثق توقف عند outbox. فرع GitHub عند الالتزام نفسه، وفشل CI رقم 99 عند انتظار actual video picker، ما أفشل Verification Gate. [نتيجة Horus CI على GitHub](https://github.com/AXE-Hex/Horus/actions/runs/41348446897) [الأوامر والأدلة](HORUS_TEST_AND_BUILD_EVIDENCE.md)

## 15. الأمن

تتركز المخاطر المتبقية في تحقق السلطة المؤسسية، وعزل البيانات لكل فعل، وإثبات حالة المضيف، واستعادة التخزين الخاص وتنظيفه. تُراجع السياسات من الخادم. تعريف Trivy في CI لا يثبت مسح الشجرة المحلية. [حدود H13](HORUS_H13_AUTHORIZATION_STATUS.md) · [مسار التحقق الأمني](../../../.github/workflows/security.yml)

## 16. Git والنشر والاستعادة

الفرع feat/messaging-presence-media-ci والرأس 4bc8236e4e06a288cb9282c2d504d60d840d9bf5 يطابقان مرجع التتبع المحلي وقت الفحص. قبل إضافة حزمة التدقيق كانت 230 ملفات متتبعة معدلة، و1 ملفًا متتبعًا محذوفًا سابقًا، و3330 مسارًا غير متتبع. حفظ التدقيق الكود والمتتبع، ولم ينشئ التزامًا أو رفعًا أو نشرًا. تحققت مطابقة الالتزام 4bc8236 لفرع GitHub البعيد. يشير سجل المضيف إلى نشر Messaging تاريخيًا، وتظهر القراءة الحالية غياب سجل H13/AFM ووظيفة academic-draft-upload. يستدعي التطبيق password-recovery من الخادم، ولا تظهر هذه الوظيفة في مخزون Edge للمشروع الافتراضي. لم يُختبر إرسال أو تغيير كلمة مرور على المضيف. لم يثبت نشر فرق التطبيق المحلي أو قبول إصدار إنتاج. [مقارنة فرع GitHub](https://github.com/AXE-Hex/Horus/compare/4bc8236e4e06a288cb9282c2d504d60d840d9bf5...feat/messaging-presence-media-ci) · [إدارة مشروع Supabase](https://supabase.com/dashboard/project/reyvrbvdgojpnbecvzwn) يوجد أرشيف تطوير محلي قديم من 3 نوفمبر، واستعادة نقطة اليوم غير مثبتة. [تفصيل حالة الإصدار](HORUS_TEST_AND_BUILD_EVIDENCE.md)

## 17. العوائق

مصادر المؤسسة ومراجعوها، صلاحية النشر والحقوق، عارض PDF الموافق iOS 13، بوابة Flutter الشاملة، فشل CI في منتقي الفيديو، واتساق المضيف واختبار الأجهزة الأصلية. تبقى قيود V4 للرسائل منفصلة.

## 18. المسار إلى القبول

التالي الإلغاء الدائم للمسودة المعلقة وتنظيف staging بحدود ملكية وعمر. ثم تحقق الاستعادة عبر إعادة التشغيل والأجهزة وتوسيع التنسيقات. يوازي ذلك إصلاح سبب تعليق outbox واستكمال H13 بالرفض الافتراضي. [الاعتماديات ومعايير القبول](HORUS_REMAINING_WORK_ROADMAP.md)

## 19. نقطة الاستئناف الدقيقة

AFM-VIDEO-001 بحالة IN_PROGRESS. آخر عملية مؤكدة هي رفع MP4 خاص والتحقق وتشغيل Chromium. H13 الأعلى AUTH-H13-04-001 في H13-04/H13-05، وهندسة V4 PAUSED_RESUMABLE. [نقطة التنفيذ](../../../docs/audits/academic_authorization/RUN_STATE.json) · [نقطة V4](../../../docs/audits/preauth_architecture/RUN_STATE.json)

## 20. النتيجة

يشمل الجرد النهائي **4,353 صفًا** تشمل أصل الخطة، والمسارات، والأدوار، والحالات، والواجهات ومرشحي عناصر التحكم. تتداخل المناظير في الصفوف. الحالات المثبتة محدودة بنطاق وتاريخ الدليل. اكتمال التطبيق وإطلاقه الإنتاجي الشامل دون دليل كافٍ. يمكن تتبع كل حالة من [الجرد](HORUS_IMPLEMENTATION_INVENTORY.csv) إلى المتطلب أو المصدر أو دليل القبول، ومقارنة تفاصيل [الأدوار](HORUS_ROLE_COMPLETION_MATRIX.md) و[الوحدات](HORUS_MODULE_COMPLETION_MATRIX.md) و[الوسائط](HORUS_FILE_MEDIA_AUDIT.md) و[H13](HORUS_H13_AUTHORIZATION_STATUS.md) و[الاختبارات](HORUS_TEST_AND_BUILD_EVIDENCE.md) و[العمل المتبقي](HORUS_REMAINING_WORK_ROADMAP.md).
