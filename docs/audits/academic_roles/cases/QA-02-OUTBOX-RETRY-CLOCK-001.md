# QA-02-OUTBOX-RETRY-CLOCK-001 — اختبار حد إعادة إرسال الرسائل

المرحلة 02، المتطلب QA-02. الدور صاحب accessMessaging والمسار /conversations/:conversationId. النطاق VERIFIED_DONE لاختبار المؤقت المركز.

الأمر timeout 60s flutter test --no-pub --reporter expanded test/features/messaging/chat_outbox_controller_test.dart أعاد exit 124 بعد ست حالات سليمة. كانت آخر حالة تنتظر 30 ثانية backoff و120 ثانية إضافية في وقت حقيقي. تجربة ساعة Widget عامة علقت أثناء التهيئة. حُصرت الساعة البديلة في المؤقت الخاص بـbackoff، وبقي Timer.new في التطبيق، وكذلك عقود النقل والملكية والتخزين.

أثبت الاختبار عدم الإرسال قبل مؤقتات 2 و4 و8 و16 ثانية، الوقف عند الخامسة، استمرار الوقف خلال دقيقتين اختباريتين، وإعادة استخدام معرّف العملية عند إرسالها يدويًا. نجحت الحالات السبع عبر flutter test --no-pub --reporter expanded test/features/messaging/chat_outbox_controller_test.dart. لا تغييرات Backend. لقطات الواجهة ليست معيارًا لاختبار هذا المؤقت. يبقى القبول الكامل والتحقق من المنتقي في المرحلة 02.

[المؤقت](../../../../lib/features/messaging/presentation/providers/chat_outbox_provider.dart) · [الاختبار](../../../../test/features/messaging/chat_outbox_controller_test.dart)

## إعادة التحقق قبل المزامنة — 2026-11-28

شُغّلت الحزمة على نسخة مستقلة من Git مع تغييرات هذه الحالة فقط وملف الاعتماد المقفل: `flutter pub get --offline --enforce-lockfile` ثم `flutter test --no-pub --reporter expanded test/features/messaging/chat_outbox_controller_test.dart`. النتيجة: سبعة اختبارات ناجحة. أثبت الاختبار الإضافي أن رفض إرسال نهائي لا يوقف إرسالًا مصرحًا به في محادثة أخرى، مع بقاء الرسالة المرفوضة متاحة للمراجعة. أُبقيت تغييرات حدود الرسائل المحلية خارج هذه الحزمة.

لا تحتاج الحالة إلى ترحيل أو نشر Supabase. المسار المستهدف للمزامنة هو `feat/messaging-presence-media-ci`. لا يغطي الاختبار القبول الكامل لواجهة المحادثة أو سلوك متصفح أو جهاز.
