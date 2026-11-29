# AFM-TEXT-DRAFT-001 — المستندات النصية في المسودات الأكاديمية الخاصة

- التاريخ: 2026-11-29 بتوقيت `Africa/Cairo`.
- مرحلة التنفيذ: 05، دعم PDF والمستندات الأكاديمية. المتطلب الأب: `AFM-FILE-FORMATS-001`.
- النطاق: المسودات الأكاديمية الخاصة التي يملك صاحب الحساب صلاحية `uploadMaterials` عليها. حالة المتطلبات الأوسع في المتتبع الرسمي.

## التنفيذ

يدعم منتقي المسودات `TXT` و`CSV` و`Markdown` بامتدادي `.md` و`.markdown`. يستقبل مسار `academic-draft-upload` الأنواع المحددة ويتحقق من UTF-8 بمفكك صارم قبل إنشاء الحجز أو إرسال البايتات إلى Storage. يتحقق من الحد الأقصى البالغ 512 KiB أثناء قراءة التيار ويرفض وحدات التحكم الثنائية مثل NUL. يضيف الترحيل `20261128215803_academic_private_text_drafts.sql` الأنواع الثلاثة إلى الحاوية الخاصة ويقيد حجمها في PostgreSQL مع إبقاء حدود الصور والفيديو وPDF.

تتحقق المعاينة من منشأ رابط Storage المؤقت ونوع الاستجابة وحجمها، وتوقف العرض والتحميل المعلق عند تغير الحساب أو إذن الجلسة. يعرض Flutter المستند كنص قابل للتحديد والتمرير. يتبع TXT اتجاه المحتوى، وتحتفظ مصادر CSV وMarkdown بترتيب علامات المصدر عندما تكون واجهة التطبيق RTL. تظهر حالات التحميل والفراغ والخطأ وإعادة المحاولة. يتيح التنزيل الخاص الملف الأصلي بكامل البايتات عندما تعرض المعاينة أول 8192 نقطة ترميز فقط. تظل عناوين Markdown وقوائمه وكتله البرمجية نصًا قابلًا للقراءة دون تنفيذ محتواه، وتظهر CSV كسطور مصدر دون تشغيل الصيغ.

## الملفات المتأثرة

- `lib/features/academic/domain/academic_draft_text_format.dart`
- `lib/features/academic/data/repositories/academic_draft_folder_repository.dart`
- `lib/features/academic/presentation/widgets/course_draft_files_dialog.dart` و`course_draft_upload_dialog.dart` و`course_draft_text_preview.dart`.
- أُدرج `lib/shared/utils/content_direction.dart` واختباره كما كانا في العمل المحلي لأن مسار TXT يعتمد عليهما مباشرة.
- سلاسل Slang في اللغات الأربع ضمن `assets/translations/` وملفاتها المولدة في `lib/core/i18n/`.
- `supabase/functions/academic-draft-upload/server.ts` و`text_content.ts` و`text_content_test.ts`.
- `supabase/migrations/20261128215803_academic_private_text_drafts.sql` و`supabase/tests/academic_draft_text_content.test.sql`.
- اختبارات مستودع المعاينة ومسار المسودة ضمن `test/features/academic/`.

## العزل والتحقق

تمت إعادة تشغيل 68 ترحيلًا من المصدر المراجع في قاعدة `HorusPlaintextReplay` المنعزلة. أظهر التشغيل الأول 1239 تحققًا ناجحًا وتحققًا واحدًا فاشلًا في `pgTAP`. كشف GitHub CI أن وصف النتيجة الأول أغفل إخفاق توقع قائمة MIME القديمة. بعد تحديث المطابقة الدقيقة للأصناف السبعة، اجتازت المجموعات الأربعون كل الاختبارات وعددها 1240 دون إخفاق. نفذت المجموعات على حاوية PostgreSQL المعزولة بواسطة `psql -X -U postgres -d postgres -v ON_ERROR_STOP=1` لكل ملف، مع فحص نتائج TAP. نجح `deno check --node-modules-dir=none supabase/functions/academic-draft-upload/index.ts` و`deno test --node-modules-dir=none supabase/functions/academic-draft-upload` بعدد 25 اختبارًا. توثق ملفات الأدلة المنفصلة حالات Chromium ونتائج البناء.

## حدود التسليم المستضاف

تحقق جرد الاستضافة بتاريخ التقرير من `Horus` و42 سجل ترحيل، أحدثها `20261102084713`، ودالة واحدة (`chat-media` الإصدار 1). غاب جدول المسودات الخاص ومحلل روابط الملفات وحاوية `academic_drafts` من فحص الكتالوج. لا توجد نقطة استعادة مُتحقق منها لبيانات PostgreSQL ومحتوى Storage ولا تجربة ترقية من مخطط المضيف. بقي الترحيل ونسخة الدالة في نطاق الاختبار المحلي. لا توجد كتابة مستضافة لهذه الميزة. [سجل المطابقة](../../implementation_phases/HORUS_HOSTED_RECONCILIATION_2026-11-28.md).

## نتائج التحقق النهائية محليًا

- `flutter test --no-pub --concurrency=8 --reporter expanded` — نجح 833 اختبارًا. أُعيد التشغيل بعد أن فقد اختبار وسائط Feed مورد Flutter أثناء تزامن البناء والاختبارات في المجلد نفسه. نجح تشغيل الاختبارات في مجلد منفصل دون تغيير اختبار Feed.
- `flutter test --no-pub test/features/academic/course_draft_pdf_test.dart test/features/academic/academic_draft_text_preview_repository_test.dart test/shared/widgets/course_content_direction_test.dart --reporter expanded` — نجح 15 اختبارًا. تشمل النتيجة عرض Markdown ضمن واجهة عربية بعرض 320 px وتكبير النص إلى 200%، وإخفاء البيانات بعد تبديل الحساب، وإعادة المحاولة، والحالة الخالية بصريًا.
- نجحت `flutter analyze --no-pub` و`dart run custom_lint` و`dart run tool/check_design_resources.dart`. ولدت Slang اللغات الأربع. نجح بناء Web للإصدار، وبناء Linux للإصدار مع مكتبة `mpv` الخاصة المعتمدة، و`Gradle :app:assembleDebug` على Android.
- أُدخلت ملفات اصطناعية من الأنواع الثلاثة إلى Supabase Storage عن طريق الدالة الفعلية على Deno مع Auth وPostgREST المعزولين. فتحها Flutter في Chromium عند 320×760 بالعربية والوضع الداكن، و768×1024 بالإنجليزية والوضع الداكن، و1440×900 بالإنجليزية والوضع الفاتح. ظهرت علامات Markdown والقائمة والكتلة البرمجية بترتيب المصدر في الواجهة العربية. طابقت تنزيلات الأنواع الثلاثة بايتات الملفات الأصلية. سجلت تجربة سابقة نجاح منتقي Flutter لكل نوع، وأعاد اختبار الإصدار الأخير التحقق من المعاينة والتنزيل وعقد الرفع الحقيقي. رُفض وصول حساب مسجل آخر والوصول العام لكل نوع. رُفضت البايتات غير الصالحة والحجم الزائد والطلب بلا مصادقة. أنشأ طلبا رفع متزامنان يحملان معرفًا واحدًا صفًا واحدًا جاهزًا.
- [قبل إصلاح الاتجاه](../evidence/AFM-TEXT-DRAFT-001/markdown-320-ar-before-direction-fix.png)، [Markdown عند 320 px](../evidence/AFM-TEXT-DRAFT-001/accepted-text-320-ar-dark-md.png)، [TXT مختلط الاتجاه عند 320 px](../evidence/AFM-TEXT-DRAFT-001/accepted-text-320-ar-dark-txt.png)، [Markdown عند 768 px](../evidence/AFM-TEXT-DRAFT-001/accepted-text-768-en-dark-md.png)، [CSV عند 1440 px](../evidence/AFM-TEXT-DRAFT-001/accepted-text-1440-en-light-csv.png)، [نتائج Chromium](../evidence/AFM-TEXT-DRAFT-001/chromium-verification.txt).

## المزامنة والخطوة التالية

- عنوان الالتزام `feat(academic-documents): support private TXT CSV and Markdown drafts`. الفرع `feat/messaging-presence-media-ci`. أكد GitHub المصدر `a1248878cac03e77955476f593b562261f60d979`. فشلت بوابة قاعدة البيانات في التشغيل الأول عند اختبار قائمة MIME القديمة، ويمر التصحيح ببوابة جديدة. [التشغيل الأول](https://github.com/AXE-Hex/Horus/actions/runs/46217158492).
- شجرة العمل المحلية تحتوي 109 ملفات ترحيل بما فيها العمل غير المرتبط، بينما يحتوي المصدر المراجع للاختبار على 68. لا يعبر الفرق عن قائمة ترحيلات صالحة للنشر.
- بقي التحقق التفاعلي على Android والأجهزة الأصلية الأخرى منفصلًا عن نجاح البناء. استمر الترحيل `20261128215803` ونشر الدالة بانتظار استعادة PostgreSQL وStorage وتمرين ترقية من مخطط المضيف.
- الخطوة التالية: متابعة `AFM-PDF-NATIVE-ANDROID-001` مع جهاز Android متاح، وتجربة عارض PDF على Linux بعملية معزولة بعد إثبات قابلية تشغيل المحرك. لا ينقل هذا التسليم صلاحيات مؤسسية غير معتمدة.
