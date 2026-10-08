# سجل تنفيذ إصلاحات Horus

بدأ العمل في 2026-10-04 على الفرع `feat/s1-student-registration`، عند HEAD
`626b5fa67ade7a4510691f4d35a5ec3598c886d9`.

الترتيب المعتمد هو ترتيب الأولوية P0 ثم P1 ثم P2 ثم P3 في [Backlog.md](Backlog.md).
القائمة تاريخية؛ لا تعني أن كل ادعاء فيها ما زال صحيحًا. تثبت الحالة من المصدر قبل التنفيذ.
شُغّل عميلان للمساعدة: إصلاح CI، وفحص P0 ثم إصلاح Security.

| الخطوة | المهمة | الحالة | الدليل / التالي |
|---|---|---|---|
| P0-1 | توحيد Flutter وCI | أصلح محليًا؛ GitHub غير متحقق | [تقرير CI](01_CI_REPORT.md)، وpin سكربت verify موحد |
| P0-2 | قواعد الحضور | مؤجلة بطلب المستخدم | المستخدم اختار تأجيل S3؛ لا migrations أو قواعد حرمان أو توقيت |
| P0-3 | Password Policy | تنفيذ + focused PASS | [تقرير 03](03_PASSWORD_POLICY_REPORT.md)، 12/12؛ التحقق النهائي المجمع لاحقًا |
| P0-4 | Security controls | تنفيذ + focused PASS | [تقرير 04](04_SECURITY_REPORT.md)، 14/14 |
| P0-5 | Routes / deep links | الجزء الأول PASS؛ استكمال البقية جارٍ | [تقرير 05](05_DEEP_LINK_REPORT.md)، 85/85 في الجزء الأول |
| P1 | Support | حذف الرقم الوهمي؛ عقد التذاكر ينتظر التفويض | [خطة 06](06_SUPPORT_PLAN.md) والسؤال معلق؛ لا schema منفذة |
| P1 | Course Files | تنفيذ + focused PASS | [تقرير 07](07_COURSE_FILES_REPORT.md)؛ لا device-download certification |
| P1 | Tutorials | إرشادات نصية فعلية + focused PASS | [تقرير 08](08_TUTORIALS_REPORT.md)؛ لا فيديوهات مخترعة |
| P2 | Notifications | قيد التنفيذ | paging/error/confirmed reads؛ لا Realtime مضاف |
| 41 | Documentation Drift | تحديثات محددة منفذة | README/CI seed/S1 lifecycle مع حفظ evidence limitation |
| 42 | Placeholder External API | حُذفت config الميتة + config tests PASS | [تقرير 42](42_EXTERNAL_API_CONFIG_REPORT.md) |
| P1–P3 | باقي Backlog | مفحوص؛ التنفيذ المستقل مستمر | [حالة كل البنود](BACKLOG_STATUS.md)، ليست شهادة إغلاق |

## حدود العمل

- الحفاظ على التعديلات والملفات الموجودة قبل هذه الجلسة، خصوصًا `AGENTS.md`، قرارات S2، و`auth_provider.g.dart`.
- الحفاظ على المجالات الخمسة وS1، وعدم بدء S2 المتبقية أو S3.
- لا وصول production، ولا commit أو push.
- نسجل النتائج الفعلية لكل خطوة عند انتهائها، ونميز الاختبار المحلي من تشغيل GitHub ومن التحقق على جهاز.

## خطة P0-3 قبل التنفيذ

- الملكية: Auth/System وProfile / More؛ مستوى التأثير LEVEL 3 لأن المدخلات تخص Supabase Auth.
- المسار الحالي: الشاشة → `authControllerProvider.updatePassword` → Supabase Auth `updateUser`؛ التسجيل يستخدم `signUp` نفسه.
- لا تغيير controller أو هوية الحساب أو route guard أو RBAC/RLS؛ الخادم يبقى السلطة الأمنية.
- السياسة المحلية الحالية: minimum 12 وlower/upper/digits/symbols من `supabase/config.toml`؛ إعداد Cloud غير مثبت.
- إعادة استخدام DS1 fields/buttons/scaffold، اللغة المحلية، RTL/LTR، Light/Dark، والقوائم القابلة للتمرير على Compact/Medium/Expanded.
- التحقق: حدود الطول والفئات والرموز والUnicode، منع الطلب لكلمة ضعيفة، عدم تسريب أخطاء backend، النجاح بعد استجابة Auth فقط، الأحجام/الاتجاه/السمة؛ regressions Auth/routes؛ analyze/lint/build حسب البيئة.
