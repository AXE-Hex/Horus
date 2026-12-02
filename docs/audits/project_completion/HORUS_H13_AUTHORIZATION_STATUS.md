# HORUS — حالة الصلاحيات الأكاديمية H13

لقطة التدقيق بتاريخ 27 نوفمبر 2026، Africa/Cairo. مرجع الحالة هو [المتتبع الرسمي](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md). راجعت المسارات الحالية، الربط بين الشاشة والمستودع والخادم للرحلات المحورية، ملفات الترحيل وتعدادات قاعدة معزولة، وأعدت التحليل و247 اختبارًا مركّزًا. تشير الأدلة السابقة إلى البيئة والنسخة التي شغّلتها.


## حالة المصدر والمقام

الفهارس 140 تسمية، 443 مفتاحًا مقترحًا في 28 مجالًا، 48 دورًا مرشحًا مرتبطًا بالمورد، crosswalk من 30 مفتاح legacy، و1,772 حالة اختبار مقترحة في السجل. توجد 21 قيمة تشغيلية في UserRole، مع أدوار أكاديمية وتشغيلية وخارجية. ليس تعيين Office أو لقب Academic Rank سندًا لمنح الإذن. تجتاز عقود محلية مقيّدة الاختبار بعينات اصطناعية، وتظل جهة التسليم الرسمية غير معينة. عدّ المتتبع الحالي رصد 57 VERIFIED_DONE من 84 بندًا ذا حالة صريحة، مع 12 قيد التنفيذ، و13 لم تبدأ و2 محجوبتين. يغطي الرقم مراتب مختلفة من أعمال الإثبات. نسبة القرارات الرسمية 0 من 21. [المواصفة](../../../docs/specs/HORUS_ACADEMIC_AUTHORIZATION_V1_3_IMPLEMENTATION_READY.md) · [السياسات](../../../docs/registers/PERMISSION_POLICY_MATRIX_443.csv) · [شروط الاختبار](../../../docs/registers/PERMISSION_TEST_REQUIREMENTS_1772.csv)

## التنفيذ الحي والحدود

| العقد | الحالة | ما يثبته المصدر والتحقق وحدود التفعيل |
| --- | --- | --- |
| مصدر السلطة وطلب مراجع مستقل | PARTIALLY_IMPLEMENTED | سجلات ومقترحات ومراجعة مستندات محلية. الجلسة حية، والكلية الحالية والتعيين والنطاق المطابق مطلوبة. التعيين المؤسسي الحقيقي محجوب. [دليل المراجعة](../../../docs/audits/academic_authorization/H13_INDEPENDENT_SOURCE_REVIEW_EVIDENCE.md) |
| التعيين وعضوية المورد | PARTIALLY_IMPLEMENTED | تمييز رتبة وعمل ومكتب وتكليف، وربط الفصل والمقرر والشعبة والجلسة. عضو الطالب يحتاج قبول تسجيل/إلحاق معتمدين. [النطاق والعضوية](../../../docs/audits/academic_authorization/H13_TERM_AND_MEMBERSHIP_EVIDENCE.md) |
| استقلال المراجع وما يخصه | VERIFIED_DONE للحالات المحلية | قائمة طلبات المراجع الخاصة وسحبها، رفض المستخدم الخارجي، وتطبيق live session وsource reviewer scope وأثر التدقيق. [H13_REVIEWER_REQUEST_API_EVIDENCE.md](../../../docs/audits/academic_authorization/H13_REVIEWER_REQUEST_API_EVIDENCE.md) |
| تعريف الصلاحية والإصدار | VERIFIED_DONE لحاجز الإصدار | التحقق من النسخة الحالية قبل assessment أو proposal أو evidence intake، ومع حواجز للمورد والاعتماد المتزامن. [AUTH-H13-04-CURRENT-REVISION-FENCE-001](../../../docs/audits/academic_roles/cases/AUTH-H13-04-CURRENT-REVISION-FENCE-001.md) |
| اقتراح منح باشتراط نطاق | VERIFIED_DONE لمرحلة الاقتراح | لا يتحول مقترح إلى إذن. إثبات النطاق والملكية والدليل والمصدر المقيد، ومنع قرار قائم على مصدر تغير أثناء المعاملة. [H13_GRANT_PROPOSAL_EVIDENCE.md](../../../docs/audits/academic_authorization/H13_GRANT_PROPOSAL_EVIDENCE.md) |
| إدخال أدلة القرار والموافقة النهائية | PARTIALLY_IMPLEMENTED | عقد دليل مستقل مثبت محليًا. الدورة المؤسسية النهائية من الطلب إلى إصدار الإذن لم تعتمد بعد. [H13_GRANT_DECISION_INTAKE_EVIDENCE.md](../../../docs/audits/academic_authorization/H13_GRANT_DECISION_INTAKE_EVIDENCE.md) |
| الإصدار الفعلي والمنح المؤقتة | BLOCKED | لا تصدر الصلاحية من سجل غير متحقق أو اختبار مصطنع. تقييم مخطط الصلاحيات والسلطة وSoD شرط للإصدار |
| التعليق والإلغاء والانتهاء والتفويض | PARTIALLY_IMPLEMENTED | أدلة إلغاء مصدر ومراجع وكتابة سياقية. دورة grant فعالة لكل تعليق/انتهاء/سلسلة تفويض معلقة تحت 08 مع الحاجة إلى DEC-012 وغيرها |
| المقيّم المركزي | IN_PROGRESS | private preflight يتحقق الجلسة والنطاق؛ المفاتيح الـ443 المرشحة تظل deny في الحالات المغطاة. تقييم grant فعّال وقرار سياقي كامل ومقارنة ظل ما زالت مفتوحة. [20261122233312_h13_candidate_access_preflight.sql](../../../supabase/migrations/20261122233312_h13_candidate_access_preflight.sql) |
| RLS/RPC والعزل | PARTIALLY_IMPLEMENTED | توجد حماية legacy وإضافات H13 ونطاقات SQL. الاختبارات تمنع الوصول لحالات محددة وتراجع مخططات private وacademic_authz. إنفاذ 443 سياسة وكل السطوح لم يصبح مكتملًا. [H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md](../../../docs/audits/academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md) |
| التزامن وسجل التدقيق | VERIFIED_DONE لحالات محددة | تأكيد حاجز السباق عند إبطال مصدر ومطابقة الإصدار، transaction rollback وأثر خاص. كل إجراء إضافي له قبول منفصل. [H13_AUTHORITY_SOURCE_WRITE_FENCE_EVIDENCE.md](../../../docs/audits/academic_authorization/H13_AUTHORITY_SOURCE_WRITE_FENCE_EVIDENCE.md) |
| UI وMy Access وAPI boundary | PARTIALLY_IMPLEMENTED | إسقاط مصرح للعرض وطلبات مراجعة المالك. قوائم إدارة واسعة وإنابة وSimulation والـCutover غير مثبتة. [H13_MY_ACCESS_EVIDENCE.md](../../../docs/audits/academic_authorization/H13_MY_ACCESS_EVIDENCE.md) |

## القرارات المؤسسية الـ21

حالة السجل أدناه من الملف الحالي، مع عدم وجود رابط دليل رسمي في أي قرار. جميع مقترحات التفعيل تظل محجوبة باستثناء القدرات القديمة المحددة التي تتحقق بمرجعها التشغيلي المستقل. لا تُستنتج سلطة H13 من أدلة legacy أو fixtures.

| القرار | الموضوع | الدليل المطلوب | حالة السجل | حد الصلاحية في المصدر |
| --- | --- | --- | --- | --- |
| DEC-001 | بدء السلطة الأكاديمية | مرجع جامعي موقع يحدد الجهة المختصة | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY high-risk grants until signed authority record exists |
| DEC-002 | تفويض العميد | سجل صلاحيات معتمد للكلية والمفاتيح والنطاق | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY undefined keys or university scope |
| DEC-003 | منح رئيس القسم | سلسلة تفويض قائمة وصلاحية قابلة للتفويض ضمن القسم | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY in absence of delegation |
| DEC-004 | اعتماد الدرجات النهائية | جهة امتحان مستقلة وتوزيع مراحل الإدخال والتحقق والاعتماد والنشر | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء BLOCK reserved final approval |
| DEC-005 | قرارات المجالس | عضوية صحيحة وموضوع ونصاب وتصويت | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء BLOCK without recorded quorum/vote |
| DEC-006 | إتاحة بنك الأسئلة | مرجع امتحان مسمى باختصاص الإتاحة | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY all unverified access |
| DEC-007 | المنح والاسترداد المالي | سلطة مالية مستقلة بحدود معتمدة | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY adjustment approvals |
| DEC-008 | عمل الطاقم عبر الكليات | تكليف مستقل لكل كلية ونطاق منفصل | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY cross-faculty leakage |
| DEC-009 | الخدمة الذاتية للطالب | ملكية موثقة وعلاقة تسجيل مؤكدة | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY foreign records |
| DEC-010 | توقيع إعلان رسمي | سند نشر مؤسسي للكلية والجمهور والإصدار | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY official publishing |
| DEC-011 | جمهور المنشور الاجتماعي | عضوية ونطاق نشر مصرح منفصل عن إعلان رسمي | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY escalation of audience |
| DEC-012 | انتهاء المنح | مدة صالحة في وقت الخادم وسلسلة منح أصلية صالحة | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY when elapsed or parent inactive |
| DEC-013 | استثناء تضارب المصالح | إجراء مستقل ومثبت قانونيًا للاعتراضات | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DENY without formal exception |
| DEC-014 | الإنابة | قرار منصب بالمدة والنطاق والاختصاص | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء BLOCK reserved cases pending substitute |
| DEC-015 | المسودات الخاصة | تشفير تخزين الحساب في الجهاز ومتطلبات الملكية | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DISABLE persistence if secure store unavailable |
| DEC-016 | الاحتفاظ بالمسودات | سياسة مدة وموافقة وخروج تراعي كل مجال | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DISCARD local sensitive drafts on logout |
| DEC-017 | حد إدارة النظام | تثبيت استبعاد إدارة المنصة من هذا المنتج | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء EXCLUDED |
| DEC-018 | التسمية غير المعروفة | مخطط مؤسسي ومصطلحات رسمية | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DISABLED |
| DEC-019 | تصنيف المخاطر P1/P2 | مراجعة تصنيف المورد وإتاحة الرؤية والحالات المؤقتة | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء DISABLED until review |
| DEC-020 | معمارية الحالة في العميل | قرار هندسي حاسم للمصدر الواحد. القاعدة التشغيلية الحالية Riverpod 3 | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء PRESERVE current functioning until migrated |
| DEC-021 | الترحيل إلى الإنتاج | قرار إصدار موقع واعتماد خطة مرحلية واستعادة | OPEN_REQUIRES_EXTERNAL_VERIFICATION | بقاء NO HOSTED CHANGES |

DEC-020 سجل اقتراحًا تاريخيًا بشأن BLoC. المصدر الحالي وقواعد HORUS يديران الحالة بـRiverpod 3؛ لا قرار تفعيل أو ترحيل حالة في التدقيق. DEC-017 حد منتج، وليس تصريحًا بإدارة منصة مستقلة. H13 وAFM محليان وفق RUN_STATE؛ أقامت الدفعات سياقات اختبار معزولة ولم تتحقق من نشر سلطات فعالة.

[السجل الملزم](../../../docs/registers/AUTHORITY_DECISION_REGISTER.csv) · [الأثر](../../../docs/audits/academic_authorization/AUTHORITY_DECISION_IMPACT.md) · [نقطة التنفيذ](../../../docs/audits/academic_authorization/RUN_STATE.json) · [الأدوار](HORUS_ROLE_COMPLETION_MATRIX.md) · [الاعتماديات](HORUS_REMAINING_WORK_ROADMAP.md)
