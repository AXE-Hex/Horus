# HORUS — أدلة الاختبارات والبناء والنشر

لقطة التدقيق بتاريخ 27 نوفمبر 2026، Africa/Cairo. مرجع الحالة هو [المتتبع الرسمي](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md). راجعت المسارات الحالية، الربط بين الشاشة والمستودع والخادم للرحلات المحورية، ملفات الترحيل وتعدادات قاعدة معزولة، وأعدت التحليل و247 اختبارًا مركّزًا. تشير الأدلة السابقة إلى البيئة والنسخة التي شغّلتها.


## جرد الاختبار والحالة

وُجد 182 ملف Dart باسم *_test.dart تحت test/ و3 تحت integration_test/، و51 ملف *.test.sql. هذه مقامات ملفات وليست مقامات جودة أو نسبة تغطية من 1,772 مقترح H13. نتيجة كل أمر تخص تنفيذه. جرى اختبار وحدة/Widget/Repository في دفعة Flutter المركزة. يتضمن المصدر integration_test للحركة وMessaging وملفات التشخيص؛ أدلة التكامل الفعلي والرفض تأتي أيضًا من Chromium وSupabase المعزول.

| الفحص | الأمر أو آلية التنفيذ | التاريخ | النتيجة | الدليل | مطابقة النطاق والتغييرات |
| --- | --- | --- | --- | --- | --- |
| Flutter الأكاديميات + استرجاع تشغيل Chat | flutter test --no-pub --reporter expanded --concurrency 4 test/features/academic test/features/messaging/chat_playback_recovery_test.dart | 27 نوفمبر، إعادة تشغيل التدقيق | 247 نجحت، 0 فشل | سجل التدقيق المؤقت current-focused.log | الشجرة الحالية، 245 حالة أكاديميات وحالتان من استرجاع Chat؛ تضم الحالة الجديدة للرفع الدفعي |
| Flutter التحليل | flutter analyze --no-pub | 27 نوفمبر، الشجرة الحالية | نجح، 0 مسائل | سجل التدقيق المؤقت current-analyze.log | لا إعادة نشر أو تحقق جهاز |
| Custom Lint | dart run custom_lint | 27 نوفمبر، الشجرة الحالية | نجح، 0 مسائل | سجل التدقيق المؤقت current-custom-lint.log | فحص ثابت |
| Slang ومصادر التصميم | dart run tool/check_design_resources.dart | 27 نوفمبر، الشجرة الحالية | نجح | سجل التدقيق المؤقت current-resources.log | تطابق المفاتيح وعدم وجود نص أو لون UI مباشر وفق الأداة، ويبقى القبول المرئي مستقلًا |
| Python — معمارية وأدوات CI والتوثيق | PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s .github/scripts -p test_*.py | 27 نوفمبر، إعادة تشغيل التدقيق | 44 نجحت، 0 فشل | سجل التدقيق المؤقت current-python.log | تغطي محللات وتوليدًا وقواعد وكائنات fixtures؛ ليست فحص تشغيل التطبيق |
| فحص فرق Git | git diff --check | 27 نوفمبر، الشجرة الحالية | نجح | سجل التدقيق المؤقت current-diff.log | سلامة whitespace في الفرق المتتبع فقط |
| مرور PostgreSQL كامل معزول | supabase test db --workdir <isolated-project> --local | 27 نوفمبر، آخر دفعة معزولة | 51 ملفات، 1,746 assertion، 0 فشل | [سجل SQL](../../../docs/audits/academic_roles/evidence/2026-11-27/draft_video_sql.log) | مطابقة ملفات الترحيل والاختبار الحالية للمجلد المعزول بواسطة diff -qr؛ لا حاجة لدمج نتيجة دفعات أخرى |
| قبل تعديل عقد اختبار bucket | supabase test db --workdir <isolated-project> --local | 27 نوفمبر، نفس الدفعة | 1 فشل من 1,745؛ استُبدل العقد بمتطلبات النوع الجديدة وأضيف إثبات حد الصور | توثيق [قضية الفيديو](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md) | النتيجة النهائية أعلى. بقي حد الصور 5 MiB عند الحجز وفحص Edge |
| Schema lint | supabase db lint --local --level error --workdir <isolated-project> | 27 نوفمبر، آخر دفعة | نجح، صفر نتائج في السجل | [قضية الفيديو](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md) | مستوى error لا يثبت عدم وجود تحذيرات |
| Edge Deno | deno test --no-check supabase/functions/academic-draft-upload/mp4_content_test.ts | 27 نوفمبر | 6 نجحت، 0 فشل | [تشغيل الدفق](../../../docs/audits/academic_roles/evidence/2026-11-27/draft_video_deno.log) | اعتراف صندوق MP4 ومسار AVC ورفض الناقص والزائد. deno check محجوب محليًا بغياب إعلانات نوع Node |
| Auth/PostgREST/Storage وتزامن الإتمام | node verify-live.mjs في المجلد المعزول | 27 نوفمبر | 4 مجموعات نتائج PASS؛ تضم عدة assertions | [مخرجات التشغيل](../../../docs/audits/academic_roles/evidence/2026-11-27/draft_video_live.log) | التسجيل المرحلي والنطاق والحجب والتوازي وإعادة الاستعلام وتوقيع البايتات؛ لا تجمع عدًا كليًا اصطناعيًا |
| Chromium فعلي — MP4 | Flutter Web + Deno + CDP في بيئة localhost | 27 نوفمبر | رحلة واحدة مكتملة بثلاثة أحجام 390/768/1440 | [دليل المتصفح](../../../docs/audits/academic_roles/evidence/2026-11-27/draft_video_browser.log) | اختيار، توقف، استئناف، وجود سجل واحد، تشغيل وتحويل إلى fullscreen؛ مدة التشغيل 7 ثوان للفيديو المصطنع |
| Chromium فعلي — WebM | Flutter Web + CDP في بيئة localhost | 26 نوفمبر | تجربة واحدة بثلاثة أحجام، و5 فحوص مصادقة/نطاق مستقلة | [أدلة Auth/API](../../../docs/audits/academic_roles/evidence/2026-11-26/course_video_api.log) | تغيير زمن/سرعة/صوت وحياة المشغل. لا يجمع العد مع حالة MP4 |
| Web Release محلي | flutter build web --no-pub --no-web-resources-cdn --dart-define-from-file=<local> | 27 نوفمبر | بناء واحد ناجح | [قضية الفيديو](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md) | أنتج build/web للتشغيل المؤقت |
| Android Debug محلي | flutter build apk --debug --no-pub --dart-define-from-file=<local> | 27 نوفمبر | بناء واحد ناجح | [قضية الفيديو](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md) | APK دون نتيجة قبول جهاز فعلي لهذه الدفعة |
| Linux Debug محلي | flutter build linux --debug --no-pub --dart-define-from-file=<local> | 27 نوفمبر | بناء واحد ناجح | [قضية الفيديو](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md) | Bundle للبيئة المعزولة؛ تجربة Linux الخاصة بفيديو المقرر غير محققة |
| Flutter شامل | flutter test تحت مهلة 240 ثانية بحسب سجل الدفعة | 24 نوفمبر | توقف عند 1,154 حالة مكتملة، exit 124 | [تقرير 24 نوفمبر](../../../docs/audits/academic_roles/DAILY_2026-11-24.md) | حالة Text outbox معلقة. اختبار معزول لها توقف أيضًا تحت 95 ثانية. رقم 1,100 من دفعة H13 تاريخي في RUN_STATE |
| تشغيل Native Messaging V4 | حزمة Linux وتفاعل خاص وملفات اختبار محلية، وفق الدفعة المرجعية | 3 نوفمبر، دليل تاريخي | 4 فيديوهات حقيقية ومشاهد تشغيل؛ تحقق لمسارات محرر أخرى جزئي | [المتتبع](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) | مستقل عن Academic MP4؛ قُيّد توثيق صوت الميكروفون والتسليم الفيزيائي. إصدارات وحالات إضافية بقيت مفتوحة |
| اختبارات Windows/macOS/iOS والأجهزة الفيزيائية | لم يُشغل في التدقيق | 27 نوفمبر | UNVERIFIED | منصات المصدر وIntegration Test | وجود مشروع Xcode أو Swift Package لا يعادل بناء iOS أو توقيعًا. اختبار الحركة وRTL يحتاج أجهزة |
| مسح Trivy والحماية في GitHub | Horus Security / Trivy filesystem + Dependency Review | إعداد موجود. لم تنفذ بوابته في التدقيق | UNVERIFIED للشجرة الحالية | [تعريف CI](../../../.github/workflows/security.yml) | Trivy وactionlint غير متاحين في PATH لهذه الجلسة. أي نتيجة قديمة لا تضمن 3330 مسارًا غير متتبع حاليًا |

سجل إعادة التشغيل المؤقت لهذه الدفعة /tmp/horus-completion-audit.jU6x7w. تحققت التقارير من مخرجات الأوامر ونتيجة الخروج. لم تُجمع نتيجة كاملة وأخرى مركزة أو تاريخية على أنها رصيد واحد. الحالات المحلية تلتزم بيانات اصطناعية، واستخدمت مرحلة التدقيق SELECT فقط في قاعدة البيانات.

أعاد الأمر dart --packages=.dart_tool/package_config.json tool/verification/authorization_ui_inventory.dart <repository> <temporary-output> اكتشاف 1,062 مرشحًا في 382 ملفًا. أُدمج المرشحون في [CSV](HORUS_IMPLEMENTATION_INVENTORY.csv) مع بصمات المصدر دون استبدال سياسة أو سجل سابق.

## لقطة Git

الفرع feat/messaging-presence-media-ci، HEAD 4bc8236e4e06a288cb9282c2d504d60d840d9bf5، ومرجع التتبع المحلي 4bc8236e4e06a288cb9282c2d504d60d840d9bf5. أكد GitHub أن الفرع البعيد مطابق للالتزام 4bc8236 باستعلام compare. [مقارنة فرع GitHub](https://github.com/AXE-Hex/Horus/compare/4bc8236e4e06a288cb9282c2d504d60d840d9bf5...feat/messaging-presence-media-ci)

تعكس الحالة قبل إضافة التقارير 230 تعديلًا متتبعًا و1 حذفًا متتبعًا و3330 مسارًا غير متتبع، بينها ملفات خطة مستعادة. لا commit أو push من عملية التدقيق. التحقق البعيد يخص الالتزام المرفوع، وتظل التعديلات في الشجرة المحلية خارج نتيجة ذلك الالتزام. الحذف السابق هو docs/audits/HORUS_PRESENCE_MEDIA_CI_DELIVERY_2026-11-01.md. بصمة SHA-256 لخرج git status --porcelain=v1 -z --untracked-files=all قبل التقارير: 58f4c72e1a51bf7ff7c57a75022da4f5e272bdb6d018168bb8ebc8d9641fc390.

| جذر التغيير | عدد المسارات |
| --- | --- |
| Task_Plan | 2709 |
| docs | 397 |
| lib | 192 |
| test | 109 |
| supabase | 93 |
| .github | 23 |
| tool | 15 |
| assets | 5 |
| linux | 3 |
| windows | 2 |
| integration_test | 2 |
| AGENTS.md | 1 |
| README.md | 1 |
| macos | 1 |
| planning | 1 |
| pubspec.lock | 1 |
| pubspec.yaml | 1 |
| GLOSSARY.md | 1 |
| HORUS_AGENTS_SKILLS_POLICY_INSERT.md | 1 |
| HORUS_AGENTS_UI_RESOURCE_OWNERSHIP_INSERT.md | 1 |
| HORUS_CODEX_SYSTEM_PROMPT_COMPLETE_PRE_AUTH_RESTRUCTURE.md | 1 |
| ios | 1 |

توجد ملفات Messaging معدلة قبل التدقيق في شجرة مشتركة وفحوص H13 والحضور والمواد. احتُفظ بمرجع V4 منفصل في [نقطة V4](../../../docs/audits/preauth_architecture/RUN_STATE.json). تشير عناوين MSG-UIV4 السابقة إلى ملف قبول نقلته الوثائق أو أصبح خارج الشجرة الحالية؛ المسار الثابت المتاح في هذا التدقيق هو [المتتبع](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) والأدلة الخارجية التي يسميها. نتائج الاسترجاع الحالية اختبرت مكوّن تشغيل الرسائل؛ لا تكفي لاعتماد كل أعمال V4. [حزمة الرسائل](../../../lib/features/messaging)

## حالات البيئات والنشر

| البيئة | ما ثبت | حد الإثبات |
|---|---|---|
| مصدر الفرع المحلي | ملفات HORUS الحالية، ومنها 103 ترحيلات و3 Edge؛ النسخة المسجلة 1.0.0-alpha.1+2 | نسخة manifest وليست دليل إصدار |
| قاعدة الاختبار HorusVideoStagingFresh | 103 سجلًا من 001 إلى 20261126202248، في قراءة READ ONLY؛ الملفات SQL مطابقة لنسخة الاختبار | لا يصف القاعدة الأساسية أو المستضافة |
| مضيف Supabase | قراءة إدارة المشروع في 27 نوفمبر: 42 سجلًا، أولها 20260930223630 باسم 001_reset وآخرها 20261102084713 باسم 20261101193945_messaging_attachment_metadata_session_guard. متاح chat-media فقط، ACTIVE الإصدار 1 مع JWT | 39 سجلًا يقابلها ملف بالاسم المحض أو بصيغة version_name، وثلاثة أسماء مضيفة بلا مطابق مباشر. لا يوجد سجل اسمه H13 أو draft أو advisor action plan. هذه مقارنة سجلات وأسماء، ولم تقارن نصوص المخطط أو كل الكائنات. [إدارة مشروع Supabase](https://supabase.com/dashboard/project/reyvrbvdgojpnbecvzwn) |
| إصدار Web/Android/Linux | بناء مضبوط على backend معزول حسب الحالة | لا نشر في هذا التدقيق |
| الاحتياط | أرشيف محلي checkout-before.tar.gz بتاريخ 3 نوفمبر موجود في مخرجات preauth، وحجمه 230,383,988 بايت | لا إثبات استعادة لنقطة 27 نوفمبر أو نسخة مستضافة حديثة؛ إعفاء قديم لمرحلة Messaging لا يحسم جاهزية الاستعادة الآن |

أربع ملفات Workflow حالية: CI، Security، Release وMobile Alpha. وجود بوابات نشر ومفاتيح إعدادات لا يحسم نجاح run بعيد أو وجود Release. يتطلب إثبات الجاهزية تمرير Full Flutter وSQL والأمن والقبول عبر الأجهزة وقاعدة بيانات مستنسخة ومقارنة schema وخطة استعادة. [مسارات CI وRelease](../../../.github/workflows) · [رقم النسخة](../../../pubspec.yaml) · [سجل التحقيقات السابقة](../../../docs/audits/academic_authorization/RUN_STATE.json)

## تحقق GitHub وفرق حالة Supabase

Horus CI run 99 على الالتزام الحالي المرفوع أكمل خمس وظائف ناجحة هي Repository Validation وAndroid Build وWeb Build وFlutter Tests and Coverage وSecret and Vulnerability Scan. نجحت خطوات ترحيل قاعدة معزولة وSQL ومصفوفة 21 دورًا ووسائط Auth/Storage، داخل وظيفة Backend and Browser Integration. فشلت خطوة المتصفح بعدها؛ يسجل خرج 1 نوفمبر عند 22:53 تقريبًا بتوقيت القاهرة Error: Timed out: actual video picker وexit 1. أخفقت Verification Gate نتيجة ذلك، وتُخطّيت Dependency Review. النتيجة السابقة على GitHub تخص الملفات المرفوعة، وتختلف عن 247 اختبارًا موجهًا على الشجرة المحلية. [نتيجة Horus CI على GitHub](https://github.com/AXE-Hex/Horus/actions/runs/41348446897) · [وظيفة Backend and Browser Integration](https://github.com/AXE-Hex/Horus/actions/runs/41348446897/job/124973223922)

لا يثبت فشل CI تعطل المنتقي على كل جهاز؛ حالة Chromium التعليمية المعزولة من 27 نوفمبر نجحت، وتحتاج سيناريو الرسائل في CI إلى تحقيق منفصل. لم تُعَد جدولة CI في هذا التدقيق. لم تتوافر metadata موثقة لنسخة احتياطية مستضافة ولا إثبات إطلاق التطبيق الأخير. يستدعي [PasswordRecoveryRepository](../../../lib/features/auth/data/password_recovery_repository.dart) وظيفة password-recovery الغائبة من قائمة Edge للمشروع الافتراضي، وacademic-draft-upload الحالية في المصدر غائبة كذلك. يمنع هذا اعتماد هذين العقدين على المشروع المستضاف وفق القائمة، مع ترك سلوك التطبيق الحي خارج نطاق التحقق. [إدارة مشروع Supabase](https://supabase.com/dashboard/project/reyvrbvdgojpnbecvzwn)

## فرق التواريخ بين الأدلة

أقدم سلالة Git في فبراير. تُظهر سجلّات تعاقب الالتزامات سبعة في فبراير، و40 في مارس، و159 في أكتوبر، وستة في نوفمبر من إجمالي 222 مع دفعات أصغر بينهما. استُعيد المتتبع في 30 أكتوبر بوصفه لقطة تاريخية. يصف نوفمبر 1–3 تطوير Messaging وV4، ونوفمبر 10 فصاعدًا سجلات H13، ونوفمبر 19–23 تدقيق المسارات والحضور والدرجات، ونوفمبر 24–27 حالات التسجيل والإرشاد وإدارة وسائط المقرر. تُنسب الأعمال غير الملتزم بها إلى دليل الحالة وتاريخها، بدل إخفائها من الإحصاء أو نسبة نتيجتها إلى HEAD.

السكربتات الداخلية ذُكرت بأسماء نقاط التشغيل. معايرة الوثائق شملت مطابقة روابط المصدر وأسماء المسارات والسلوك الجوهري، والتحقق الحسابي من صفوف الجرد.
