# QA-02-STARTUP-DEEP-LINK-001 — استعادة مسارات HORUS المحمية عند بدء التطبيق

في تشغيل [GitHub CI 46217888955](https://github.com/AXE-Hex/Horus/actions/runs/46217888955) نجحت قاعدة البيانات وفحوص Auth وRealtime والإيصالات. فتح الاختبار رسالة المستلم وسجل الإيصالات فعلًا. عند إعادة فتح حساب المرسل في متصفح سطح المكتب ظهرت Feed بدل المحادثة المحددة. عالج هذا الإصلاح التوجيه الفعلي ولم يتغير اختبار الإيصالات في GitHub.

احتفظ GoRouter بالمسار المحمي في وسيط `returnTo` أثناء انتظار الصلاحيات. كان `SplashScreen` يستجيب لانتهاء الحركة وتغير حالة Auth ويكتب وجهة افتراضية بجانب قرار GoRouter. اختُبر هذا التعارض على Chromium بعرض 1672 px باستخدام جلسة معزولة ومحادثة اصطناعية، مع تأخير طلب ملف التعريف الفعلي 5.2 ثانية. انتقل المصدر السابق إلى Feed. بعد إبقاء شاشة البداية عرضية وإسناد قرار الوجهة إلى GoRouter، ظهر نص المحادثة الصحيح وبقي الرابط المطابق. تحافظ بوابة التوجيه القائمة على قرارات التفويض الأصلية.

- `lib/features/splash/presentation/screens/splash_screen.dart` يزيل المؤقت والتوجيه المتوازي ويبقي الحركة المرئية.
- `test/core/router/splash_navigation_ownership_test.dart` يغطي جاهزية الهوية بعد دورة الحركة ويثبت أن شاشة البداية لا تستبدل وجهة معلقة.
- نجحت 93 حالة Flutter في `flutter test --no-pub test/core/router test/core/auth --reporter expanded`. نجح تحليل الملفين وبناء Flutter Web للإصدار. لا توجد تغييرات في قاعدة البيانات أو منطق صلاحيات حسابات المستخدمين.
- [قبل الإصلاح](../evidence/QA-02-STARTUP-DEEP-LINK-001/synthetic-conversation-startup-before.png) و[بعد الإصلاح](../evidence/QA-02-STARTUP-DEEP-LINK-001/synthetic-conversation-startup-after.png).
- نطاق التسليم: المصدر المراجع على الفرع الخاص `feat/messaging-presence-media-ci`. يُدون وصوله ونتيجة تشغيل CI المطابق بعد التحقق منهما.

## متابعة اختبارات بدء التطبيق

نجحت مهمة `Backend and Browser Integration` في [التشغيل 46219422171](https://github.com/AXE-Hex/Horus/actions/runs/46219422171) عند المصدر `b857f0a`. فشلت سبع حالات في `startup_identity_test.dart` لأن موجه الاختبار القديم اعتمد على انتقال تنفذه شاشة البداية، ولم يستدع حارس التوجيه المعتمد.

يستخدم الاختبار الآن `redirectForAuthState` مع تحديث حالة الهوية من الانتظار إلى الجاهزية. يظل عرض البداية ظاهرًا بعد أربع ثوانٍ أثناء الانتظار، ثم يتحقق الاختبار من المسار الفعلي ومن عرض الوجهة لكل حالة. ظلت التوقعات السبعة كما هي، وحُفظت تعديلات Digital ID المحلية خارج نطاق الالتزام.

- `flutter test --no-pub --reporter expanded test/features/auth test/core/router` — نجحت 119 حالة.
- `flutter analyze --no-pub` — لا توجد ملاحظات.
- `flutter test --no-pub --coverage --reporter expanded` — نجحت 834 حالة، مع ثلاث حالات متخطاة وفق إعداد الاختبارات الحالي.
- تغيير خاص بالاختبارات. لا يتطلب ترحيلًا أو نشرًا على Supabase.
