# تقرير تنفيذ دور المعيد

معرّف الدور في التطبيق `teachingAssistant`. اختبارات الحضور والتقييم المفوض السابقة تتطلب مقررًا وشعبة أو تفويضًا ساريًا. تم التحقق من رفع ورقة عمل لمقرر معتمد ضمن النطاق القائم. تحتاج بقية إجراءات المواد والإعلانات والحضور إلى أدلة مستقلة.

| الدور | الشاشة والمسار | الإجراء | الصلاحية | نطاق المورد | الخادم | الحالة | الاختبارات | الدليل |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `teachingAssistant` | `/courses` | يحتاج إلى جرد مستقل للإجراءات | يحددها الحارس والخادم | يعتمد على علاقة الحساب الفعلية بالمورد | راجع مصفوفة المسارات | UNVERIFIED | لم يُختبر في هذه الدفعة | [الأدلة السابقة](../academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| `teachingAssistant` | `/courses/:courseId` | يحتاج إلى جرد مستقل للإجراءات | يحددها الحارس والخادم | يعتمد على علاقة الحساب الفعلية بالمورد | راجع مصفوفة المسارات | UNVERIFIED | لم يُختبر في هذه الدفعة | [الأدلة السابقة](../academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| `teachingAssistant` | `/attendance` | يحتاج إلى جرد مستقل للإجراءات | يحددها الحارس والخادم | يعتمد على علاقة الحساب الفعلية بالمورد | راجع مصفوفة المسارات | UNVERIFIED | لم يُختبر في هذه الدفعة | [الأدلة السابقة](../academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| `teachingAssistant` | `/schedule` | يحتاج إلى جرد مستقل للإجراءات | يحددها الحارس والخادم | يعتمد على علاقة الحساب الفعلية بالمورد | راجع مصفوفة المسارات | UNVERIFIED | لم يُختبر في هذه الدفعة | [الأدلة السابقة](../academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| `teachingAssistant` | `/exam-schedule` | يحتاج إلى جرد مستقل للإجراءات | يحددها الحارس والخادم | يعتمد على علاقة الحساب الفعلية بالمورد | راجع مصفوفة المسارات | UNVERIFIED | لم يُختبر في هذه الدفعة | [الأدلة السابقة](../academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| `teachingAssistant` | `/my-access` | يحتاج إلى جرد مستقل للإجراءات | يحددها الحارس والخادم | يعتمد على علاقة الحساب الفعلية بالمورد | راجع مصفوفة المسارات | UNVERIFIED | لم يُختبر في هذه الدفعة | [الأدلة السابقة](../academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| `teachingAssistant` | `/conversations` | يحتاج إلى جرد مستقل للإجراءات | يحددها الحارس والخادم | يعتمد على علاقة الحساب الفعلية بالمورد | راجع مصفوفة المسارات | UNVERIFIED | لم يُختبر في هذه الدفعة | [الأدلة السابقة](../academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |

## مواد المقرر

نجح رفع ورقة عمل من `/courses/:courseId/materials` لمعـيد معيّن للمقرر. تحقق رفع المحتوى والبيانات على Supabase معزول. قرأ الطالب المسجل الملف، ورفض التوقيع للطالب خارج المقرر. يزيل مربع الرفع الاختيار السابق عند رفض ملف بديل بسبب الحجم. [الحالة](cases/TAS-04-F01.md)

### استعادة الرفع

تم التحقق من رسالة فشل الرفع وإعادة المحاولة ورفض الصيغ غير المدعومة قبل الإرسال. يعرض التطبيق الأحجام الفعلية للملفات الصغيرة. تبقى حقوق المحتوى بانتظار متطلبات معتمدة. [الحالة](cases/TAS-04-F05.md)

## جدول المقرر

أصلح استعلام الفصل الموحّد جدول المقرر الذي كان يظهر فارغًا للمعيد المعيّن. في Chromium ظهرت الجلسات ووُضعت المجموعة إلى جانب الشعبة الفرعية. [الحالة](cases/TAS-02-F01.md)

## غرفة الجلسة العملية

يظهر المكان المسجل في جدول الجلسة المحددة مع قائمة طلابها المقيدة بالشعبة. تحقق تبديل غرفتين وقائمتي طلاب عبر Chromium، وبقي رفض الوصول من حساب الطالب ساريًا. [الحالة](cases/TAS-02-F03.md)

## Session coordination and draft resources

The TA can open an authorized conversation with the recorded session professor and organize private draft folders in assigned course materials. [Professor contact](cases/TAS-02-F04.md) · [Draft folders](cases/AFM-DRAFT-FOLDERS-001.md)
