# Password Policy — تحقق مشترك ورسائل آمنة

STATUS: IMPLEMENTED; focused tests PASS; final combined analyze/lint/build pending.
Task: P0 Password Policy / Backlog 26 and relevant guest-registration input.
Impact level: LEVEL 3.
Branch: `feat/s1-student-registration`.
HEAD before/after: `626b5fa67ade7a4510691f4d35a5ec3598c886d9`.

## ما تغير

- `PasswordPolicy` في Auth/System يعكس إعداد Auth المحلي: minimum 12 ومجموعة
  lower/upper ASCII letters، digits، وsymbols المحددة. GoTrue يقيس الطول ببايتات
  UTF-8؛ الاختبار يغطي هذه الحالة بدل افتراض UTF-16. لا trim لكلمة المرور.
- التسجيل وتغيير كلمة المرور يستخدمان التحقق نفسه ويعرضان المتطلبات مسبقًا.
- شاشة التغيير تحوّل الأخطاء إلى رسائل آمنة مترجمة للعربية والإنجليزية والألمانية
  والصينية: ضعف كلمة المرور، الشبكة، كثرة الطلبات، الحاجة للدخول، المنع، وفشل عام.
- التحقق يبقى إرشادًا للعميل؛ نجاح التغيير ينتظر استجابة Supabase Auth.
- اختبار عرض 320px مع تكبير النص كشف overflow لعنوان الزر. `AppButton` الآن
  يسمح بالتفاف النص داخل المساحة المتاحة، مع إبقاء tokens والأنواع الحالية.
- حذف مفتاح ترجمة سياسة 6 أحرف بعد التأكد من عدم وجود caller آخر، وتوليد
  `strings*.g.dart` بواسطة `dart run slang`؛ لم تُعدل ملفات الترجمة المولدة يدويًا.

## العقود والأمان

- مسار البيانات محفوظ: UI → AuthController → Supabase Auth.
- لم يتغير controller أو قواعد الدخول أو session switching أو route guards أو RBAC/RLS.
- ملف `auth_provider.g.dart` الموجود قبل الجلسة محفوظ؛ لا تغيير مصدره في هذه المهمة.
- لم يتغير config Auth أو schema، ولم نقرأ أو نغيّر إعدادات production.
- كلمات المرور الجديدة هي المستهدفة؛ Login لا يفرض شرط إنشاء جديد على كلمات المرور القديمة.
- DS1: fields/buttons/scaffold/token themes؛ النص المحلي والاتجاه والتمرير محفوظة.
- S1/S2/S3: لا تعديل منطق أعمال، وS3 مؤجلة باختيار المستخدم.

الرموز راجعت مقابل [Supabase Password Security](https://supabase.com/docs/guides/auth/password-security)،
والطول مقابل [مصدر GoTrue password validation](https://github.com/supabase/auth/blob/master/internal/api/password.go).
قراءة changelog عبر أداة الويب لم تنجح بسبب content-type؛ API المستخدمة تحققت من
SDK المثبت نفسه، لا من افتراض نسخة أحدث. لا ادعاء لتطابق إعداد Cloud مع المحلي.

## نتائج فعلية

| التحقق | النتيجة |
|---|---|
| `dart run slang` | PASS؛ الأربع لغات مولدة من JSON |
| format scoped للمصدر والاختبارات والزر | PASS |
| `flutter test --no-pub test/core/auth/password_policy_test.dart test/features/settings/change_password_screen_test.dart --timeout 20s` | PASS، 12/12 |
| تحقق مجمع Auth/config/router/Security/password/tutorial/support | PASS، 88/88؛ يشمل فحص allowed/denied في route guards وحالات AuthState |
| `git diff --check` | PASS عند تسجيل هذا التقرير |
| snapshot `dart analyze` | أثناء تنفيذ Course Files وجد INFO اثنين؛ المساعد أصلحهما. ليست نتيجة نهائية لكل العمل الجاري |
| snapshot `dart run custom_lint` | PASS، No issues found؛ snapshot قبل تغييرات لاحقة، سيُعاد النهائي |
| build / local RLS / device runtime | NOT RUN بعد لهذه المهمة |

المحاولات الأولى كشفت overflow ثم مشاكل fixture: مؤقت auto-refresh وJSON isolate
داخل FakeAsync، واستجابة weak-password قديمة الشكل. أصلحت المصدر والfixture
ثم أعيدت الاختبارات. لم يُعطل أو يُضعف أي assertion لتمريرها.

Runtime verification level: unit/widget + HTTP boundary fixture، وليس Auth E2E
مع بريد أو جهاز أو حساب production. لا service credentials في الاختبارات.
Known debt: إعدادات Auth remote وrecovery/email/device verification خارج هذا الدليل.
Commit: NOT CREATED. Push: NOT RUN.

clean-code-guard: clean. test-guard: reviewed; mocks عند HTTP/identity boundary فقط.
docs-guard: reviewed against source and actual command results.
