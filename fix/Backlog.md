قائمة الأشياء الموجودة في تطبيق Horus حاليًا لكنها غير مكتملة أو ناقصة أو بها أخطاء
بناءً على مراجعة main الحالية، هذه هي القائمة التي أنصح باعتبارها Backlog رسمي للإصلاح والإكمال:
1. CI/CD — خطأ حالي وحرج
   - Horus CI فاشل على آخر commit.
   - السبب: pubspec.lock غير متوافق مع Flutter 3.44.4 المستخدم في GitHub Actions.
   - الـ CI يتوقف عند flutter pub get --enforce-lockfile.
   - لذلك flutter analyze وflutter test وAndroid/Web build لا تصل للتنفيذ على GitHub.
   - المطلوب: توحيد نسخة Flutter وتجديد lockfile حتى تصبح جميع Actions خضراء.
2. نظام الحضور Attendance — غير مطابق للنظام النهائي
   - النظام الحالي يحتوي:
     present / absent / late / excused.
   - المطلوب النهائي عندنا:
     Present / Absent فقط.
   - قاعدة 20% غياب غير مطبقة بالكامل كـ business rule.
   - إغلاق تسجيل الحضور في آخر 15 دقيقة من المحاضرة غير مطبق.
   - ربط السماح بالحضور بزمن المحاضرة نفسها غير مكتمل.
   - المحاضرة الملغاة يجب ألا تدخل في نسبة الغياب؛ الربط الكامل غير موجود.
   - تقسيم الطلاب حسب القاعة/المجموعة يحتاج استكمال في attendance workflow.
   - نحتاج اختبارات للحضور لكل من الطالب، الدكتور، المعيد، ومسؤول القسم.
3. Security Screen — أجزاء شكلية لا تعمل
   - مفتاح Biometrics موجود لكن لا ينفذ شيئًا.
   - مفتاح 2FA موجود لكن لا ينفذ شيئًا.
   - onChanged فعليًا فارغ.
   - زر Change Password داخل Security لا يفتح شاشة تغيير كلمة المرور رغم أن الشاشة نفسها موجودة.
   - يجب إما تنفيذ هذه الخيارات أو إخفاؤها إلى أن تكتمل.
4. Support — الشاشة موجودة لكن النظام نفسه غير مكتمل
   - لا يوجد إنشاء Support Ticket فعلي من الشاشة.
   - لا يوجد تتبع لحالة التذكرة.
   - لا يوجد history للتذاكر.
   - لا يوجد اختيار category/priority.
   - لا توجد attachments.
   - الرقم 19XXX Placeholder واضح ويجب حذفه أو استبداله.
   - البريد support@hue.edu.eg موجود كنص فقط وليس workflow متكاملًا.
5. Tutorials — موجودة شكليًا
   - البيانات Hard-coded.
   - يوجد Play icon لكن لا يوجد تشغيل أو navigation.
   - لا يوجد فيديو/محتوى تعليمي مرتبط.
   - Tutorial خاص بالدفع الإلكتروني موجود رغم أن الدفع الإلكتروني نفسه غير منفذ.
6. Payment — غير مكتمل
   - عرض الفواتير موجود.
   - عرض الرصيد/المستحقات موجود.
   - الحماية جيدة: التطبيق لا يستطيع تعيين فاتورة Paid من العميل.
   - لكن لا يوجد Payment Provider حقيقي.
   - لا يوجد Create Payment Session.
   - لا يوجد Webhook.
   - لا يوجد Settlement.
   - لا يوجد Refund flow.
   - لا يوجد Payment audit lifecycle.
   - لا يوجد Edge Function خاص بالدفع.
   - باختصار: Invoices موجودة، الدفع الحقيقي غير موجود.
7. Course Files / Shared Files — الـ Backend جاهز أكثر من الواجهة
   - Bucket وسياسات course_files موجودة.
   - مسار الملف الآمن موجود.
   - لكن Professor upload dialog حاليًا لا يرفع bytes فعلية.
   - يستخدم Placeholder local path.
   - اختيار Course وربط metadata بالملف يحتاج استكمال.
   - Download/open flow يحتاج مراجعة end-to-end.
8. Messaging — مكتمل جزئيًا
   - Conversations موجودة.
   - Thread موجود.
   - إرسال النص موجود.
   - Pagination موجودة.
   - RLS membership موجود.
   - لكن لا يوجد Realtime Messages.
   - لا يوجد Image/File upload.
   - لا يوجد Voice Notes.
   - لا يوجد Typing indicator.
   - لا يوجد Presence.
   - لا يوجد Read Receipts.
   - chat_media bucket موجود لكن Flutter لا يستخدمه بعد.
   - Messaging يستخدم حاليًا permission اسمها forums.access بدل permission مخصصة.
9. Forums — قائمة فقط تقريبًا
   - Forums يتم تحميلها من قاعدة البيانات.
   - لكن Forum Detail غير موجود.
   - الضغط على Forum لا يفتح discussion حقيقية.
   - لا يوجد Threads/Post Detail flow كامل.
   - Search للمنتديات غير مكتمل.
10. Feed — جيد لكن غير مكتمل
    - Posts حقيقية.
    - Likes/Comments موجودة.
    - Pagination موجودة.
    - لكن Search غير منفذ.
    - Filters غير منفذة.
    - يوجد ازدواج بين /home و/feed.
    - نحتاج قرارًا واحدًا للـ primary Feed route.
    - Visual QA النهائي لكل المقاسات لم يكتمل.
11. Notifications
    - القراءة موجودة.
    - لكن الشاشة لا تزال ضمن الشاشات التي تحتاج UI parity review.
    - يجب مراجعة paging بدل الاعتماد على تحميل قوائم كبيرة.
    - Actions المرتبطة ببعض أنواع Notifications تحتاج مراجعة route-by-route.
    - Realtime behavior يحتاج اختبار Production.
12. Courses
    - عرض المقررات موجود.
    - Responsive master/detail بدأ يتنفذ.
    - لكن الشاشة موثقة حاليًا كـ In progress.
    - Assignments غير ممثلة بالكامل.
    - Materials workflow غير كامل.
    - Course channel/workspace ليس كاملًا.
    - Course file integration تحتاج استكمال.
13. Digital ID
    - موجود ويستخدم بيانات حقيقية بدل fake data.
    - لكنه ما زال ضمن الشاشات المطلوبة لمراجعة UI/UX parity.
    - يحتاج اختبار حالات البيانات الناقصة.
    - يحتاج مراجعة المقاسات Phone/Tablet/Desktop.
    - التصميم القديم تعرض لتغييرات وحذف أجزاء منه خلال refactor، لذلك يحتاج مراجعة نهائية مقابل التصميم المطلوب.
14. Student Dashboard
    - موجود.
    - البيانات الوهمية أزيلت.
    - لكن لم يكتمل الـ visual parity النهائي.
    - يحتاج مراجعة لجميع cards/actions.
    - يحتاج اختبار بحسب أدوار الطلاب المختلفة.
15. Professor Dashboard
    - موجود.
    - لكنه من الشاشات التي لم يكتمل redesign review لها.
    - إدارة Grades/Attendance/Courses تحتاج اختبار role-by-role.
    - بعض المسارات تعتمد على state.extra لتمرير ProfessorProfile، وإذا دخل المستخدم مباشرة إلى URL قد تظهر رسالة Professor profile not available.
16. Professor Profile / Manage TAs / Manage Groups
    - موجودة.
    - تعتمد في بعض الحالات على state.extra.
    - Direct/deep-link navigation ليست قوية بما يكفي.
    - التصميم النهائي لم تتم مراجعته.
    - يجب أن يتم Fetch للبيانات بواسطة ID من route بدل الاعتماد على object مررته شاشة سابقة فقط.
17. Grades
    - Backend والعقود موجودة.
    - RLS موجودة.
    - لكن شاشة Grades ما زالت Not started في مراجعة التصميم النهائية.
    - تحتاج اختبار الطالب مقابل الأستاذ.
    - Grade publishing workflow يحتاج E2E testing.
18. Transcript
    - موجود.
    - تم تبسيطه بشدة أثناء refactor.
    - يحتاج visual/functional parity review.
    - يحتاج التأكد من الحسابات والتجميع لكل Semester.
    - يحتاج test coverage أكبر.
19. Academic Progress
    - موجود.
    - يحتاج مراجعة UI.
    - يحتاج التحقق من الحسابات الأكاديمية على بيانات حقيقية كبيرة.
    - بعض aggregate queries تحتاج تحسين قبل وجود عدد طلاب كبير.
20. Exam Schedule
    - موجود.
    - لكنه لم يجتز المراجعة النهائية للشاشة.
    - يحتاج اختبار حالات:
      upcoming / finished / cancelled / no exams.
    - يحتاج التأكد من أن كل statuses مرتبطة بالـ DB وليس ترجمة UI فقط.
21. Daily Schedule
    - موجود.
    - يوجد في الترجمة Cancelled.
    - لكن model/workflow إلغاء المحاضرة النهائي الذي اتفقنا عليه غير مكتمل.
    - يجب إضافة حالة المحاضرة الملغاة للـ schedule contract بشكل واضح.
    - ويجب ربطها بالحضور.
22. Registration
    - Database contract قوي.
    - Course prerequisites موجودة.
    - Registration request workflow موجود بدرجات مختلفة.
    - لكن UI النهائي لم يكتمل.
    - يجب اختبار conflicts، prerequisites، credit limits، approval/rejection end-to-end.
23. Advisor Approval
    - موجود.
    - يحتاج UI parity.
    - يحتاج اختبار صلاحيات advisor assigned فقط.
    - يحتاج اختبار scenarios للـ approve/reject مع notes.
24. Dean/Advisor Assignment
    - موجود.
    - RPC/security موجودة.
    - لكن UI النهائي لم يكتمل.
    - يحتاج مراجعة scope حسب college/department.
25. Profile
    - موجود.
    - profile security تحسن كثيرًا.
    - لكن UI review ما زال Queued.
    - يجب مراجعة editable fields مقابل restricted fields.
    - National ID والحقول الحساسة يجب ألا تظهر أو تتعدل خطأ.
26. Change Password
    - الوظيفة نفسها تعمل عبر Supabase.
    - لكن تعرض raw AuthException.message للمستخدم.
    - يجب تحويل الأخطاء إلى رسائل localized وآمنة.
    - minimum password في الشاشة هو 6 أحرف، بينما Supabase local config يطلب 12 حرفًا مع requirements أقوى؛ هذا تعارض واضح.
    - يجب توحيد Password Policy.
27. Authentication
    - تم إصلاح corruption السابق.
    - Debug emails @horus.local أصبحت Debug-only وهذا جيد.
    - لكن production Auth settings لم تطبق فعليًا على Supabase remote:
      email confirmation، MFA، rate limits وغيرها ما زالت تحتاج تحقق Production.
    - reset-password flow يحتاج اختبار حقيقي عبر البريد.
    - account recovery deep link يحتاج مراجعة.
28. Guest Registration
    - موجود.
    - guest role آمنة من ناحية DB.
    - لكن UX النهائي غير مراجع.
    - Email confirmation behavior يحتاج قرار Production واضح.
29. Route / Deep Linking
    - Route Guard جيد.
    - لكن بعض الشاشات تعتمد على state.extra.
    - أمثلة:
      Professor Profile،
      Manage TAs،
      Manage Groups،
      College Portal،
      Department Detail.
    - فتح URL مباشرة أو restore session قد ينتج missing data.
    - الأفضل Routes تعتمد IDs وتعمل Fetch داخليًا.
30. 55 Route UI Audit — غير مكتمل بشكل كبير
    - الحالة الحالية بالتوثيق:
      - 41 Not started
      - 9 Queued
      - 2 In progress
      - 1 Review
      - 2 فقط Implemented; screenshot review pending
    - هذا متعلق بمراجعة الـ UI/UX النهائية وليس بوجود الكود فقط.
31. Responsive QA
    - Feed/Settings/Messaging/Shell تم اختبار layout لها على 390/768/1440.
    - لكن بقية التطبيق لم يتم فحصه Screen-by-Screen.
    - لم يتم screenshot comparison شامل.
    - desktop 1440 inspection لا يزال ناقصًا.
    - يجب أيضًا اختبار 320px و1920px وبعض tablet orientations.
32. Performance/Pagination
    - Feed لديه paging.
    - Messaging لديه bounded paging.
    - لكن عدة repositories ما زالت تعتمد على Data API limits أو تحميل result set كامل.
    - invoice summary أحد الأمثلة.
    - تحتاج server-side aggregates في بعض الأماكن.
    - Signed media URL caching يحتاج مراجعة.
    - Video lifecycle/autoplay يحتاج تحسين.
    - Image decode sizes تحتاج اختبار low-memory devices.
33. Database indexing
    - الـ audit وجد 37 Foreign Keys بدون leading-column index.
    - ليست كلها مشاكل حالية، لكن يجب مراجعتها حسب query frequency.
    - لا ينصح بإضافة 37 index بشكل أعمى.
34. Production Authentication Configuration
    - إعدادات Supabase المحلية قوية نسبيًا.
    - لكنها لا تثبت أن Cloud Supabase مطابق لها.
    - يجب تدقيق:
      password policy،
      email confirmation،
      reset behavior،
      MFA،
      rate limits،
      SMTP،
      production redirects.
35. Testing Coverage
    - آخر نتيجة محلية كانت 81 test.
    - Coverage حوالي 17.54%.
    - قليل لتطبيق بهذه الضخامة.
    - يحتاج:
      User journey tests،
      Widget tests،
      integration tests،
      regression tests لكل bug.
36. Android Production
    - Application ID ما زال:
      com.example.horus.
    - Production signing غير مجهز.
    - Debug signing ما زال مستخدمًا.
    - لا يوجد Play Store release configuration نهائي.
37. iOS/macOS/Windows/Linux Production
    - Flutter scaffolding موجود.
    - لكن ليس معنى ذلك أن كل منصة Production-ready.
    - signing، IDs، permissions، packaging، deep links، testing تحتاج العمل لكل منصة.
38. Release Pipeline
    - Release workflow موجود.
    - لكنه لا ينشر للـ stores.
    - لا ينشر Production DB.
    - لا يوجد Android signed release.
    - هذا مقصود أمنيًا حاليًا، لكنه يعني أن Deployment غير مكتمل.
39. Branch Protection
    - main غير Protected.
    - يمكن push إليه والـ CI يكون أحمر.
    - يجب Require:
      Pull Request،
      Flutter CI،
      Database Validation،
      Security،
      conversations resolved،
      منع force push/delete.
40. Git history
    - commits مثل:
      test
      fix
      EDIT UI
      غير مفيدة.
    - يوجد commits فارغة.
    - حصل commit فعليًا خرب auth_provider.
    - يجب منع commits العملاقة قدر الإمكان واعتماد commit per feature/fix.
41. Documentation Drift
    - README يقول “add CI/CD workflows” رغم أنها موجودة.
    - بعض مستندات CI تقول seed disabled بينما seed.sql مفعل الآن.
    - بعض documentation لم تتحدث بعد عن آخر Messaging changes.
    - يجب تحديث docs حتى لا يأخذ Codex تعليمات قديمة.
42. Static/Placeholder configuration
    - API_URL=https://api.example.com.
    - API_KEY=your_api_key_here.
    - إذا External API غير مستخدمة حاليًا الأفضل إزالة هذه config أو جعلها optional بوضوح.
    - يجب عدم وجود config تبدو production وهي placeholder.
43. Horus AI / 3D Assistant — غير موجود في التطبيق
    - كل تصميم الـ Orb/robot الذي عملنا عليه آخر يومين لم يدخل main.
    - لا يوجد Rive dependency.
    - لا يوجد 3D asset integration.
    - لا يوجد Assistant overlay.
    - لا يوجد animation controller.
    - لا يوجد AI service/UI.
    - لا يوجد global assistant across screens.
44. AI system عمومًا
    - رغم وجود بعض DB concepts مرتبطة بالـ AI في schema، لا يوجد Horus AI assistant production workflow حاليًا.
    - يجب فصل AI assistant كـ module مستقل بدل دمجه عشوائيًا داخل الشاشات.
45. آخر نقطة حرجة
    - آخر commit على main بتاريخ 1 أكتوبر.
    - لذلك أي تغييرات أو أفكار اتفقنا عليها في 2–4 أكتوبر ليست موجودة في GitHub حتى الآن إلا إذا كانت محليًا ولم تُرفع.
ترتيب الإصلاح المقترح
P0: CI → Attendance rules → Password policy → Security fake controls → Route/deep-link failures.
P1: Support → Course files → Forums → Messaging Realtime/Media → Feed search/filter → Registration E2E.
P2: الـ 55-screen UI/UX audit → responsive QA → performance/pagination → test coverage.
P3: Production IDs/signing/deployment → Payment provider → Horus AI/3D Assistant.
