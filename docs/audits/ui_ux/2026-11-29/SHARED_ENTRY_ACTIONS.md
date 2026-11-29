# HORUS — أزرار مشتركة وحالة تسجيل الدخول

**QA-19-SHARED-BUTTON-STATE-001** · المرحلة 19 · `QA-01-T02` و`QA-02-V04`

## الخلل والإصلاح

كانت تسمية `AppButton` تفرض لون الحالة المفعّلة حتى عندما يعطّل Material 3 الإجراء. استخدم مؤشر التحميل لون النص فوق الزر المفعّل، فأصبح داكنًا فوق سطح داكن في واجهة الدخول. تستخدم التسميات الآن الألوان الموروثة من حالة الزر، ويتبع حد الزر المعطّل لون الحدود المحايد. يأخذ مؤشر التحميل لون المقدمة الدلالي للسطح. حُفظ اسم الإجراء لقارئ الشاشة أثناء التحميل، وأُدرجت دلالة عنوان واجهة الدخول التي كانت موجودة في مجلد العمل المحلي مع اختبارها.

يتأثر المكوّن المشترك في الدخول، والتسجيل، والترحيب، وانتظار الموافقة، ومراجعة طلبات التسجيل. تبقى ضوابط Auth والتفويض كما هي. اختبر تشغيل Chromium التدفق الفعلي لتسجيل الدخول بحساب اصطناعي على Supabase معزول. لم يُجرَ إرسال لطلب مستضاف أو تغيير في البيانات أو المخطط. اقتصرت لقطات التحميل على مساحة الزر، واستبعدت حقول تسجيل الدخول قبل حفظ اللقطة.

## التحقق المرئي والوظيفي

| العرض | اللغة والسمة | الدليل |
| --- | --- | --- |
| 320×900 | العربية RTL والفاتحة | [قبل](evidence/QA-19-SHARED-BUTTON-STATE-001/login_320_ar_light_busy_before.png) · [بعد](evidence/QA-19-SHARED-BUTTON-STATE-001/login_320_ar_light_busy_after.png) |
| 430×900 | الألمانية LTR والداكنة | [بعد](evidence/QA-19-SHARED-BUTTON-STATE-001/login_430_de_dark_busy_after.png) |
| 768×1000 | الإنجليزية LTR والفاتحة | [قبل](evidence/QA-19-SHARED-BUTTON-STATE-001/login_768_en_light_busy_before.png) · [بعد](evidence/QA-19-SHARED-BUTTON-STATE-001/login_768_en_light_busy_after.png) |
| 1024×1000 | الصينية LTR والفاتحة | [بعد](evidence/QA-19-SHARED-BUTTON-STATE-001/login_1024_zh_light_busy_after.png) |
| 1440×1000 | الإنجليزية LTR والداكنة | [قبل](evidence/QA-19-SHARED-BUTTON-STATE-001/login_1440_en_dark_busy_before.png) · [بعد](evidence/QA-19-SHARED-BUTTON-STATE-001/login_1440_en_dark_busy_after.png) |

تأخر طلب `/auth/v1/token?grant_type=password` الفعلي داخل Chromium لإبقاء مؤشر التحميل ظاهرًا. ضغط Enter مرة أخرى أثناء الطلب المعلق، ثم استؤنف الطلب الوحيد. أعادت الخدمة HTTP 200 ووصل التطبيق إلى واجهة الحساب في العروض الخمسة. بلغ تباين البكسلات السائدة في الجزء النشط من المؤشر الداكن على سطحه قرابة 1.41:1 قبل التعديل و10.84:1 بعده في لقطة 1440 px.

## الملفات والاختبارات

- `lib/shared/widgets/app_button.dart` و`lib/shared/layout/horus_auth_layout.dart`.
- `test/shared/widgets/app_button_test.dart` و`test/shared/widgets/auth_accessibility_regression_test.dart`.
- نجحت 114 حالة في `flutter test --no-pub --reporter expanded test/shared/widgets test/features/welcome_screen_test.dart test/features/auth test/features/enrollment`. تغطي الاختبارات الاسم أثناء التحميل، ومنع التكرار، ودلالة عنوان الدخول، وألوان الحالات، وإعادة التدفق عند عرض 320 px وتكبير 200% في RTL وLTR.
- نجحت 25 حالة إضافية من مجلد التطبيق الحالي في مجموعة إدارة المعيدين، والحضور، وهوية مساحة المقرر، والأزرار ودلالات المصادقة. تستخدم حالات الواجهة اصطناعات محلية؛ لا تعادل قبولًا حيًا لكل إجراء أكاديمي.
- نجحت أدوات `dart format` و`flutter analyze --no-pub` و`dart run custom_lint` و`dart run tool/check_design_resources.dart`.
- نجح `flutter build web --release --no-pub --no-wasm-dry-run` باستخدام إعداد التطبيق المعزول. يحتاج تكرار التحقق المرئي إلى واجهة Flutter المبنية على مصدر الطلب المتحقق منه، وبيانات الدخول الاصطناعية من البيئة المحلية، وقياس الطلبات عبر أدوات المطور في Chromium. يجب استبعاد حقول المصادقة من اللقطات المحفوظة.
- نجح بناء Linux عبر `flutter build linux --release --no-pub`، وبناء Android عبر `:app:assembleDebug` باستخدام JDK 17 وGradle دون تنزيلات. لا تعادل النتيجتان قبولًا تفاعليًا على الأجهزة الأصلية.
- نجح [تشغيل GitHub 46240147735](https://github.com/AXE-Hex/Horus/actions/runs/46240147735) للمصدر `254af2c18d9375fa3759461e5441f847f0801121`. اجتازت مجموعة Flutter 838 اختبارًا مع ثلاث حالات متخطاة. نجحت 40 حزمة SQL بإجمالي 1,240 تحققًا، و29 حالة Auth/API، وفحوص Chromium والأمان وعمليات بناء Android وWeb.

القبول الحالي يغطي التعديل المشترك وتدفق الدخول في Chromium. لا يشمل فتح تطبيق Android على جهاز فعلي أو قبول جميع شاشات المعيد والأستاذ. تتبع نتيجة الاستضافة في سجل المطابقة، وتتبع حالة الميزة في ملف المهام الرئيسي.
