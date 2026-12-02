# HORUS — مصفوفة اكتمال الوحدات

لقطة التدقيق بتاريخ 27 نوفمبر 2026، Africa/Cairo. مرجع الحالة هو [المتتبع الرسمي](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md). راجعت المسارات الحالية، الربط بين الشاشة والمستودع والخادم للرحلات المحورية، ملفات الترحيل وتعدادات قاعدة معزولة، وأعدت التحليل و247 اختبارًا مركّزًا. تشير الأدلة السابقة إلى البيئة والنسخة التي شغّلتها.


## قراءة نسب الوحدات

النسب التالية إغلاق بنود ذرية في فئة المتتبع القابلة لإعادة العد. صفر بالمئة في العمود العددي يعني غياب إغلاق مسجل لهذا المقام؛ توجد وحدات لها حالات تشغيل أخرى بأدلة مرفقة. التحقق الوظيفي المشاهد ومساحة المتطلبات مختلفان. هذه الفئات تغطي الفروع المنتجية والعمل التشغيلي. تحققت بعض الرحلات دون اعتماد وحدة كاملة.

| الفئة | الوحدة | الحالة الوظيفية | التنفيذ والحدود | المحقق في F/T/V | وجهة الدليل |
| --- | --- | --- | --- | --- | --- |
| 1 | Dashboard الطالب، الشاشات الذاتية وAction Plan | PARTIALLY_IMPLEMENTED | خطة الطالب، النتائج المنشورة والحضور الذاتي لها أدلة. ترتيب المحتوى والواجبات والقبول الكلي مفتوح. | 0/130 (0.00%) | [STU-ACTION-PLAN-001](../../../docs/audits/academic_roles/cases/STU-ACTION-PLAN-001.md) |
| 2 | Faculty وLecturer وأعضاء التدريس | PARTIALLY_IMPLEMENTED | S2 حفظ وتقديم وتدقيق ضمن السياق. دورة الواجبات وتكليفات كل رتبة والاعتماد الرسمي مفتوحة. | 0/91 (0.00%) | [H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md](../../../docs/audits/academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| 3 | TA وطاقم الجلسة | PARTIALLY_IMPLEMENTED | جدول وشعبة وغرفة وRoster ومواد وفتح محادثة محققة. التسليمات والنشر والتفويض الكامل قيد المراجعة. | 4/65 (6.15%) | [TAS-02-F03](../../../docs/audits/academic_roles/cases/TAS-02-F03.md) |
| 4 | الإرشاد الأكاديمي | PARTIALLY_IMPLEMENTED | مراجعة واعتماد/رفض وخطة وملاحظة محفوظة؛ قائمة شاملة وتحقق المكاتب غير مكتمل. | 0/52 (0.00%) | [ADV-ACTION-PLAN-WRITE-001](../../../docs/audits/academic_roles/cases/ADV-ACTION-PLAN-WRITE-001.md) |
| 5 | العمداء والقيادة | PARTIALLY_IMPLEMENTED | تعيين مرشد وإزالته ضمن الكلية مثبت محليًا. الاعتمادات والمكاتب المستقلة محجوبة. | 0/65 (0.00%) | [REPORT.md](../../../docs/audits/ui_ux/2026-11-11/REPORT.md) |
| 6 | الأقسام والتنسيق | PARTIALLY_IMPLEMENTED | مسارات المقرر والأقسام المشتركة. لا قبول مؤسسي مستقل للتكليف والحمل والتصعيد. | 0/52 (0.00%) | [H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md](../../../docs/audits/academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| 7 | Registrar وشؤون الطلاب | PARTIALLY_IMPLEMENTED | S1 وعروض مراجعة مشتركة، دون قائمة registrar عملية مثبتة لكل الأدوار. | 0/65 (0.00%) | [enrollment](../../../lib/features/enrollment) |
| 8 | الإدارة الجامعية التقنية | PARTIALLY_IMPLEMENTED | حراس وتنظيم ومكاتب مرشحة؛ صلاحيات المؤسسة بمستند، وإدارة Super Admin خارج المنتج. | 0/65 (0.00%) | [H13](HORUS_H13_AUTHORIZATION_STATUS.md) |
| 9 | الزائر والقبول والتهيئة | PARTIALLY_IMPLEMENTED | Welcome/Login/Guest Registration دخلت المتصفح. قبول الطالب والتفعيل والترحيل بين البرامج غير مكتمل. | 0/52 (0.00%) | [auth_routes.dart](../../../lib/core/router/routes/auth_routes.dart) |
| 10 | الخريجون والأهل والتوظيف الخارجي | NOT_STARTED | قيمة Role وتشابك شاشات مشتركة موجودان. دورة تشغيل مؤسسية للصفة والعلاقات غير مثبتة. | 0/65 (0.00%) | [role_types.dart](../../../lib/core/auth/role_types.dart) |
| 11 | Auth وRecovery وProfile | PARTIALLY_IMPLEMENTED | Auth حقيقي واستعادة متصفح، وكلمة مرور مقيدة بالهوية. وظيفة password-recovery التي يستدعيها العميل غائبة من قائمة المضيف الافتراضي، والقبول الأصلي مفتوح. | 0/70 (0.00%) | [REPORT.md](../../../docs/audits/ui_ux/2026-11-11/REPORT.md) |
| 12 | الجامعة والكليات والأقسام | PARTIALLY_IMPLEMENTED | جرد ودليل ومكونات تفاصيل وعلاقات. تحديث الجهات الرسمية وتغطية كل برنامج تحتاج إثباتًا. | 0/56 (0.00%) | [الكتالوج](../../../assets/academic_catalog.json) |
| 13 | لوائح المناهج والاعتمادات | PARTIALLY_IMPLEMENTED | أهلية S1 وحساب المعدل والتخصيص. حوكمة تعديلات اللوائح واعتمادها تحتاج مصدرًا. | 0/70 (0.00%) | [STU-FRESHMAN-FIRST-TERM-001](../../../docs/audits/academic_roles/cases/STU-FRESHMAN-FIRST-TERM-001.md) |
| 14 | المقررات والخطط | PARTIALLY_IMPLEMENTED | Courses وWorkspace وAction Plan وربط مواد وجدول. تغيير الخطة المؤسسية والمتطلبات المسبقة الكامل مفتوح. | 0/56 (0.00%) | [ADV-ACTION-PLAN-001](../../../docs/audits/academic_roles/cases/ADV-ACTION-PLAN-001.md) |
| 15 | التسجيل والإلحاق | PARTIALLY_IMPLEMENTED | الطالب المنتظم والمستجد يؤكدان محليًا في سياقات محددة. بقية الطلبات والتغييرات الجماعية غير مقبولة كليًا. | 0/70 (0.00%) | [STU-FRESHMAN-CONFIRM-001](../../../docs/audits/academic_roles/cases/STU-FRESHMAN-CONFIRM-001.md) |
| 16 | الجداول والقاعات | PARTIALLY_IMPLEMENTED | Weekly/Day Cards وSchedule Builder والموعد الفرعي والغرفة. تغطية التعارضات المؤسسية والكتابة لكل دور غير شاملة. | 0/56 (0.00%) | [TAS-02-F01](../../../docs/audits/academic_roles/cases/TAS-02-F01.md) |
| 17 | الحضور والغياب والأعذار | PARTIALLY_IMPLEMENTED | إثبات حضور وقت الجلسة وتعديل المعيد وتدقيقه وقراءة الطالب؛ دورة أعذار وتظلمات رسمية غير محققة. | 0/56 (0.00%) | [H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md](../../../docs/audits/academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| 18 | الامتحانات واللجان | PARTIALLY_IMPLEMENTED | ExamSchedule وقراءة جدول. الإخراج واللجان وبنك الأسئلة وموافقتها في DEC-005/006. | 0/56 (0.00%) | [exam_schedule_screen.dart](../../../lib/features/academic/presentation/screens/exam_schedule_screen.dart) |
| 19 | الدرجات والتخرج | PARTIALLY_IMPLEMENTED | حفظ وتقديم واقعيان وقراءة النتائج المنشورة. DEC-004 يحجب اعتماد ونشر الجهة المعتمدة؛ لا إثبات دورة تخرج كاملة. | 0/70 (0.00%) | [REPORT.md](../../../docs/audits/ui_ux/2026-11-11/REPORT.md) |
| 20 | المواد والتكليفات والمشروعات | PARTIALLY_IMPLEMENTED | مسودات خاصة وملفات، عرض مشاريع تخصص، عمليات مشروع قائمة؛ دورة التكليف من النشر إلى التقييم غير متاحة في Workspace. | 0/70 (0.00%) | [الملفات](HORUS_FILE_MEDIA_AUDIT.md) |
| 21 | Feed والمجتمعات | PARTIALLY_IMPLEMENTED | Feed وتعليقات وCreatePost لها مستودع ومصدر ولقطات. تحقق وسائط النشر والمشاركة والأدوار كاملةً مفتوح. | 0/70 (0.00%) | [post_repository.dart](../../../lib/features/feed/data/repositories/post_repository.dart) |
| 22 | Messaging والمرفقات وRealtime | PARTIALLY_IMPLEMENTED | محادثات خاصة ونطاق العضوية ومرفقات وتواجد وتخصيص. outbox معلق في اختبار شامل؛ احتياجات المكالمة والاستخدام الأصلي والرسائل الصوتية المتبقية منفصلة. | 0/84 (0.00%) | [Manual messaging/V4 evidence](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) |
| 23 | الإشعارات والإعلانات والتقويم | PARTIALLY_IMPLEMENTED | Notifications وعرض/تنقل. وجود جهات اتصال أو سجل تقويم لا يثبت تذكيرات مجدولة وPush موثوقًا لكل منصة. | 0/70 (0.00%) | [shared_routes.dart](../../../lib/core/router/routes/shared_routes.dart) |
| 24 | المالية والدفع والاسترداد | PARTIALLY_IMPLEMENTED | My Invoices/Rصيد وعرض استحقاق مفحوص. الدفع الفعلي والتسوية والاسترداد بإثبات DEC-007 غير محققة. | 0/56 (0.00%) | [payment_screen.dart](../../../lib/features/enrollment/presentation/screens/payment_screen.dart) |
| 25 | المكتبة والموارد الرقمية | NOT_STARTED | librarian وقدرات في النموذج. دورة استعارة وحجز مفعلة بشاشة وعقد حي لم تُثبت. | 0/56 (0.00%) | [H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md](../../../docs/audits/academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| 26 | السكن والحرم وخدمات الطلاب | PARTIALLY_IMPLEMENTED | Digital ID وSupport مرصودان. تخصيص سكن ونقل وخريطة وحوادث وحالة البلاغ تبقى غير محققة. | 0/70 (0.00%) | [home_routes.dart](../../../lib/core/router/routes/home_routes.dart) |
| 27 | التدريب والتوظيف والخريجون | NOT_STARTED | توجد تسميات وأدوار خارجية. رحلة صاحب العمل واعتماد التدريب وبيانات المتقدم تحتاج متطلبًا وعقدًا حقيقيًا. | 0/56 (0.00%) | [role_types.dart](../../../lib/core/auth/role_types.dart) |
| 28 | البحث والجودة والمنح | NOT_STARTED | فئة مخططة. لا شاشة عملية مثبتة لحوكمة بحث أو Ethics أو ميزانية منحة. | 0/70 (0.00%) | [HORUS_TASKS_AND_37_PHASE_SCHEDULE.md](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) |
| 29 | UI/UX والتصميم | PARTIALLY_IMPLEMENTED | ثيمات ومكونات وSlang، أدلة مركزة عبر مقاسات. مراجعة كاملة لجميع الحالات والأدوار غير منتهية. | 0/98 (0.00%) | [REPORT.md](../../../docs/audits/ui_ux/2026-11-11/REPORT.md) |
| 30 | التنقل والبحث والاستجابة | PARTIALLY_IMPLEMENTED | Shell وdeep links وقدرات وRTL وعروض مستقلة، مع عينة بحث وBack. بقية الحالات وNative مفتوحة. | 0/84 (0.00%) | [app_router.dart](../../../lib/core/router/app_router.dart) |
| 31 | Flutter Architecture وRiverpod | IN_PROGRESS | Riverpod 3 ومواقع Repository والحقن وقواعد الهندسة موجودة. V4 paused بحدود موثقة. | 0/56 (0.00%) | [RUN_STATE.json](../../../docs/audits/preauth_architecture/RUN_STATE.json) |
| 32 | Supabase وStorage والتكاملات | PARTIALLY_IMPLEMENTED | 103 ترحيلات محلية، RLS/RPC وثلاثة Edge. تختلف سجلات المضيف: 42 ترحيلًا ووظيفة Edge واحدة مقابل 103 محليًا وثلاثة مداخل Edge في المصدر. | 0/70 (0.00%) | [supabase](../../../supabase) |
| 33 | الأمن والخصوصية والسلطة | IN_PROGRESS | حراس وسياسات وعزل سابق وحالة H13 deny-first. REV/DEC وتدقيق كامل لكل ربط وبيئة مفتوحة. | 0/70 (0.00%) | [أمن H13](HORUS_H13_AUTHORIZATION_STATUS.md) |
| 34 | الاعتمادية والمراقبة والاستعادة | PARTIALLY_IMPLEMENTED | استعادة محلية ومعالجة retries في مسارات. مراقبة وأهداف أداء واستعادة حديثة غير مصدقة. | 0/56 (0.00%) | [RELIABILITY_OBSERVABILITY_RECOVERY.md](../../../docs/ai/operations/RELIABILITY_OBSERVABILITY_RECOVERY.md) |
| 35 | QA وCI والإطلاق | PARTIALLY_IMPLEMENTED | CI وبناء Web/Android/Linux وفحوص مركزة وSQL. بوابة Flutter كاملة وNative وتوقيع iOS وإصدار معتمد غير مثبتة. | 0/70 (0.00%) | [الأدلة](HORUS_TEST_AND_BUILD_EVIDENCE.md) |

## مطابقة حزم المصدر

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

يشمل [الجرد](HORUS_IMPLEMENTATION_INVENTORY.csv) كل 173 حزمة و2,368 بندًا ذريًا ومعرفات H13 وV4 ذات الحالة الصريحة وأقسام المقرر والتصريحات المرئية. الترابط النموذجي: شاشة المقرر ← provider بحسب Auth والسياق ← repository مخصص ← PostgREST أو Storage أو Edge ← RLS أو تحقق الدور/المورد ← نتيجة معاد تحميلها عند وجود دليل. في Feed وMessaging وProfile وSettings توجد مسارات ومستودعات وحالات محلية، ويفصل Code وجود إجراء عن تحقق وصوله للمضيف.

## اختلافات مهمة عن الخطة أو تقارير سابقة

- /dashboard و/home و/control تحويلات توافق في الكود الحالي. وقائع UI السابقة التي تسمي Dashboard تظل خاصة بنقطة تشغيلها. [home_routes.dart](../../../lib/core/router/routes/home_routes.dart)
- assignments موجود ضمن enum وفي المسار الديناميكي، والـbuilder يعرض HorusEmptyState مع not_available. عقد المسودة المبكر لا يثبت واجهة تسليم. [course_workspace_screen.dart](../../../lib/features/academic/presentation/screens/course_workspace_screen.dart)
- المكالمات وبعض Polls والمجتمعات في UI تستدعي showHorusComingSoon. يختلف ذلك عن وسائط خاصة مثبتة بـStorage وRealtime. [chat_workspace_flows.dart](../../../lib/features/messaging/presentation/widgets/chat_workspace_flows.dart)
- تقسيم الإدارة يشترط السلطة المؤسسية وقرار النشر. قد يثبت إشعار أو منع مقيّد حتى إن لم يثبت اعتماد رسمي أو انتقال كل الأدوار. [H13](HORUS_H13_AUTHORIZATION_STATUS.md)
