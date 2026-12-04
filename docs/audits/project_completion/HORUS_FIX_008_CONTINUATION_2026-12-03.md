# HORUS FIX-008 continuation — 2026-12-03

## Project attachments

The local project editor can create file requirements when the server advertises attachment support. Students can select, cancel, retry, replace or discard unsubmitted files. One verified file may satisfy each requirement. The server checks the configured file extensions, the file signature or text encoding, and the maximum size. PDF and images are capped at 5 MiB and text is capped at 512 KiB. Submitted files are retained in the corresponding version history.

The new private Storage bucket denies direct access by normal client roles, including direct URL signing. The authenticated Edge gateway checks the current actor and resource scope before retrieving bytes and sets a no-store response. The submission transaction verifies ownership, team eligibility, phase, deadline, deliverable association and file readiness. It creates immutable file references and preserves text-only callers. Authorized reviewers can access submitted files. They cannot read an unsubmitted upload.

## Catalog

The new RPC filters by term, search, type and view before paging. The server sorts by creation time descending and project ID ascending and returns both values as its continuation cursor. A project details request checks the same scope independently. The UI keeps existing pages on screen while loading more. A malformed row does not invalidate its page or lose the next cursor. Older deployments keep the existing offset contract and filter the pages they have loaded.

## Group and section seat allocations

Schedule Builder discards results from an earlier group or college after the selection changes. A controlled regression test reproduced the stale-response failure before the fix.

Authorized schedulers can edit a main group's total and the capacities of its existing sections. Saving uses the loaded capacities as the concurrency baseline and rejects any intervening edit, over-allocation or reduction below occupancy. If the canonical live seat-hold contract is installed, pending holds also count toward occupancy. The transaction updates the group's sections and related course slots, emits capacity updates, and records the change. Group and section IDs and names stay intact.

## Verification

| Check | Result |
| --- | --- |
| Flutter full suite | 1,325 passed, with no failures or skips, in the isolated feature checkout. Ran `flutter test --no-pub --concurrency=2 --reporter expanded` with the Linux PDF acceptance flags. Concurrent primary-checkout authentication and router edits were outside that snapshot. |
| Isolated PostgreSQL | 2,167 pgTAP assertions passed across 75 suites. Includes 16 attachment, 10 cursor and 14 allocation assertions. |
| Authenticated API | 41 attachment and 12 group-allocation checks passed against isolated Supabase. Covered private Storage and cross-team/college denial, retry consistency, history, scoped grading, and concurrent allocation edits. |
| Focused Flutter | Six selection and identity checks, 13 group/project widget checks and 11 focused project checks passed in separate runs. A 390 px editor test exercised a 40/50 capacity update. |
| Static checks | Flutter analysis and Deno type checks passed. Custom lint, design-resource checks, and locale parity passed on the combined project and group snapshot. |
| Browser and builds | The updated Web build passed. Authenticated Chromium verified catalog search/reset at 320 px, private upload and submission at 1440 px, the rendered version 1 preview, and byte-identical download from history. At 1280 px a scoped scheduler edited a group to 40/50 seats, confirmed the save, and read back both groups through the API. The neighboring group kept 35/55 seats. |
| Hosted read-only | The DEV account was eligible for one open published project and one closed project. Live rendering with that account was unverified. |
| Native device | Android runtime verification remains open. ADB reported no connected device. |

Screenshots use synthetic data. [320 px student catalog](evidence/fix_008_2026-12-03/student-search-320-en-light-after.png) and [1440 px verified file before submission](evidence/fix_008_2026-12-03/attachment-flow-1440-en-light-after-ready.png), [rendered private text preview](evidence/fix_008_2026-12-03/attachment-flow-1440-en-light-after-preview.png), and [1280 px seat editor](evidence/fix_008_2026-12-03/seat-edit-1280-en-light-after-before-save.png).

## Retry of discarded attachment cleanup

The worker claims at most 50 discarded attachments that still have a Storage object. A short claim window prevents simultaneous retries of the same file. Only the restricted service role can claim work. The Edge endpoint uses the existing scheduler-token design with a separate project cleanup token. The Storage API removes exact object names and the database keeps attachment history. Ready, submitted, and unrecognized objects are excluded.

The revised database suite passed 2,174 assertions across 75 suites. Deno type checking and 31 Deno tests passed. An isolated Storage test faulted the first deletion, confirmed the discarded object still existed, then reclaimed and removed it. The authenticated student could not call the worker. The submitted attachment remained readable and a repeat sweep had no work.

An approved schedule and its dedicated credential remain to be configured. Automatic handling of never-discarded abandoned uploads still needs a retention policy.

## Delivery and remaining scope

The verified project, pagination and seat-allocation source is integrated into the primary checkout. Its 17 group files matched the tested snapshot byte for byte. The recovery snapshot passed all five checksum checks. GitHub confirmed [`747945b`](https://github.com/AXE-Hex/Horus/commit/747945bb8634c853fe1aa7e736ad20068cec602b) for the project backend and catalog. GitHub also confirmed the cleanup commit [`9d9dcf7`](https://github.com/AXE-Hex/Horus/commit/9d9dcf76158e059896950faf434d6e48aceb0b76) and the group backend commit [`d8d153d`](https://github.com/AXE-Hex/Horus/commit/d8d153dfbd79f38b6ccac9bdd8688cf9c55ec6ad) on the private development branch. GitHub returned no push or pull-request runs for the three commits. The branch has no open pull request. Hosted inspection was read-only.

FIX-008 still needs abandoned-upload cleanup, native acceptance and hosted delivery. FIX-002 still needs group and section lifecycle, independent timetable and delegation acceptance. FIX-004 still needs scoped assignments and institutional evidence for official responsibilities.

For FIX-007, the hosted database has the three private payment tables, 14 private helper functions and two verified initialization and settlement triggers. The four candidate public course-first and paid timetable RPCs were absent. Read-only catalog inspection recovered the structural dependencies, including the effective program and group scope, tuition rates, and the reference definitions of the payment and registration routines. The newer candidate compiled against those contracts in a rollback-only transaction, and the dedicated synthetic database passed all 32 current payment acceptance assertions. The previous candidate separately passed a 40-assertion exploratory rollback run.

Paid timetable selection now refreshes the eligible group and section options when a physical section status event arrives. It keeps the selection and preview when they remain eligible and only enables confirmation after the authoritative course-specific check succeeds. Focused enrollment and Schedule Builder regression tests passed 97 checks. Static analysis passed for both changed files. See [FIX-007 evidence](../academic_roles/cases/FIX-007.md).

## تحقق تسليم Android وCI — 2026-12-04

| الفحص | النتيجة |
| --- | --- |
| Android | عالج `androidx.appcompat:appcompat:1.7.1` خطأ ربط `Theme.AppCompat.DayNight.NoActionBar` مع `local_auth_android 2.3.0`. بقيت إعدادات السمات والمصادقة كما هي. نجح بناء APK للتصحيح باستخدام Gradle 9.5.0 وAGP 9.3.2 وKotlin 2.4.20 وJava 17. أكد فحص الحزمة `minSdk 24` و`targetSdk 36`. لم يعثر `adb devices` على جهاز لاختبار المصادقة الحيوية. |
| الشيفرة المولّدة | نجح `dart run build_runner build` و`dart run slang`. تطابقت بصمات الملفات المولّدة قبل التشغيل وبعده في النسخة المعزولة التي تضم تعديلات التطبيق المحلية. أصبح خرج Slang الملتزم متزامناً في `4fb9b63`. |
| Flutter | نجح `flutter analyze --no-pub` في اللقطة المتكاملة. نجحت 1,339 حالة في `flutter test --no-pub --concurrency=4 --reporter expanded` باستخدام إعدادات قبول Linux PDF. شملت المجموعة الاختبارات الأربعة لاستئناف الفيديو وإلغاء الرفع واستعادة الحالة وعزل الحسابات. |
| استعادة الفيديو | استخدم الاختبار ملفاً في الذاكرة وحدود نقل خاضعة للتحكم مع ساعة Flutter الافتراضية. استمر التحقق من موضع الاستئناف الحقيقي في محاكاة HTTP، وحذف الرفع المؤقت، وعزل الحساب. لم تتغير شيفرة تشغيل الرفع. |
| Edge | نجح `deno check --node-modules-dir=none` ونجحت الاختبارات الثلاثة في `supabase/functions/academic-project-attachments/`. أضيف الفحص إلى مهمة CI الحالية. |
| Git وCI | تأكدت مزامنة [`01cfcee`](https://github.com/AXE-Hex/Horus/commit/01cfcee3fa47b368b1f29ee884599799074b652e) مع فرع التطوير الخاص. جرى تشغيل [CI](https://github.com/AXE-Hex/Horus/actions/runs/47280598490) مع إيقاف رفع المرفقات الاختيارية لتجنب حصة التخزين. ظلت بوابات التحقق الإلزامية مفعلة. |

فشل تشغيل CI الأسبق `47242000515` في التحقق من مخرجات Slang وفي فحص قاعدة البيانات. نجحت مهمة Backend and Browser Integration في التشغيل `47251103609` بعد استعادة متطلبات الرسوم في `f188e3f`، وبقي فشل التحليل في ذلك التشغيل قبل تطبيق `9932c76`.

أكدت المطابقة للقراءة فقط أن دالة نطاق الكلية المنشورة تستقبل وسيطي القسم والمقرر بقيم افتراضية. كانت أعمدة السعات ودالة احتساب المقاعد المحجوزة موجودة. لم تكن دوال تعديل التخصيص أو المطالبة بإعادة التنظيف أو بوابة التسجيل المدفوع الجديدة موجودة وقت الفحص. لم توجد طلبات تسجيل محفوظة تخالف القيود الجديدة الخاصة باقتران المجموعة والشعبة. ما زال قبول جهاز Android وحساب DEV على الاستضافة متطلبين منفصلين عن نجاح البناء المحلي.

### تحقق الترحيل المتدرج

شُغّل النص الملتزم `supabase/reconciliation/hosted/fix007_stage_course_first_registration.sql` على نسخة معزولة من قاعدة الاختبار بعد إعادة تركيب عقود الاستضافة اللازمة. استُبعد مجدول `pg_cron` من النسخة المعزولة لأنه خاص بقاعدة بيانات الخدمة ولا يعتمد عليه هذا الترحيل. نجحت 41 حالة من `fix007_stage_acceptance.sql`، بدءاً من تعطيل التدفق الجديد واستمرار إصدار الطلبات وتسوية المدفوعات لعملاء المجموعة أولاً. شملت الحالات رفض الطلب غير المدفوع أو خارج النطاق وسلامة إعادة المحاولة. عادت قائمة الإتاحة والطلبات إلى صفر بعد التراجع.

مرّت 10 تأكيدات لإنشاء السعات و14 لتعديلها و23 لمرفقات المشاريع وإعادة محاولات التنظيف على النسخة نفسها. نجحت ثلاثة سيناريوهات مستقلة من `fix007_payment_concurrency.py` على نسخة منفصلة، وبقيت نتيجة الطلب المكرر فاتورة واحدة. حجز التأكيدان المتزامنان المقعد الأخير لطالب واحد فقط واحتفظ الثاني بطلب الدفع دون تسجيل.

أظهرت قراءة سجل الاستضافة 151 ترحيلاً قبل التسليم، من بينها ترحيل إشراف الجدول `20261204023849` الموجود بالفعل. أظهر فحص الإصدارات أن دالة `academic-project-attachments` في الإصدار 1 ولم تضم عقد المطالبة بالتنظيف. يجب الحفاظ على تحقق JWT عند طرح الإصدار الجديد.

### التسليم إلى HORUS الأساسي

نجحت [جميع بوابات التحقق الإلزامية](https://github.com/AXE-Hex/Horus/actions/runs/47280598490) عند `01cfcee`، بما فيها توليد الشيفرة والتحليل وFlutter والتغطية وفحص الأمن وBackend/Chromium وبناء Android وWeb. لم تُرفع مرفقات CI الاختيارية.

| التغيير | النسخة الفعلية في سجل Supabase |
| --- | --- |
| إنشاء المجموعة بسعات مستقلة للشعب | `20261204063410` |
| تعديل التخصيص مع فحص التزامن وسجل تدقيق خاص | `20261204063415` |
| إعادة المطالبة بتنظيف المرفقات المستبعدة | `20261204063440` |
| تثبيت التسجيل أولاً بالمقررات ثم الجدول بعد الدفع | `20261204063445` |

نُشرت `academic-project-attachments` بالإصدار 2 مع `verify_jwt=true`. أكد الفحص بعد النشر بقاء الحاوية خاصة، وحصر طلب إعادة التنظيف في `service_role`، وإتاحة دوال التخصيص للمستخدم المصادق مع استمرار قيد نطاق الكلية وحماية سجل التدقيق. أكد الفحص أيضاً رفض الكتابة المباشرة إلى سجل الدفع من دور التطبيق وعدم إتاحة نقاط التسجيل للدور المجهول. بقيت قائمة التفعيل العامة فارغة. لم يُجرَ حجز أو دفع حقيقي خلال نشر هذه الدفعة. لم تُنشأ نسخة احتياطية إضافية بموجب التفويض، وكان مرجع الاسترداد هو التعريفات السابقة ونسخة التحقق المعزولة. بقيت جدولة عامل التنظيف خارج هذا النشر.

أعاد Supabase Auth لحساب DEV المصرح به `HTTP 200`. أعادت واجهة التسجيل `closed` مع نطاق 9–18 ساعة. لم يوجد طلب سابق، وعرض الكتالوج تسع مجموعات. لم يُنشأ أي فاتورة في هذا الفحص. يتطلب اختبار DEV التالي نافذة مؤقتة بحساب وفصل محددين، وطريقة تسوية تُسجَّل على أنها اختبار. لا يُستخدم حساب axe.

### اختبار DEV المعزول والتنقل في محرر السعات

نُفذت نافذة مؤقتة مرتبطة بالحساب والفصل الجاري فقط. تحدد دالة إدارية خاصة فاتورة الاختبار المنتظرة وتستخدم تصنيف `test_settlement` وسجل تدقيق خاص، مع بقاء التحقق الأصلي للمبلغ والدفع والجدول. نجحت 25 حالة محلية إضافية و41 حالة انحدار للمسار الأصلي. جرى رفع [`24e4717`](https://github.com/AXE-Hex/Horus/commit/24e4717a9b0858a7a203e2f0209d067d7ff9cf46)، وبدأ تشغيل [CI](https://github.com/AXE-Hex/Horus/actions/runs/47283735975). حدد الفحص للقراءة ثلاثة مقررات ممكنة لتسع ساعات حساب DEV. مرّت كل البوابات الإلزامية للتشغيل. نجحت أيضاً 1,302 حالة من نسخة Git الأصلية أثناء `flutter test --no-pub --coverage --concurrency=4 --reporter expanded` مع ثلاث حالات متخطاة ومخرجات `coverage/lcov.info` سليمة. هذا التشغيل مستقل عن 1,339 حالة في اللقطة المتكاملة.

في محرر سعة المجموعة، خالف اسم المجموعة حدود التمرير بمقدار 4.75 بكسل في اختبار يستخدم سمة HORUS. أعاد استخدام مساحة الحقل المركزية الاسم إلى داخل المنطقة المرئية. نجحت 12 حالة Flutter وتحليل الملفين في اللقطة المعزولة. دُمج التغيير في الملفات المحلية المرتبطة بمحرر السعة ولم يُنشر ضمن ترحيل الدفع. نجح الاختبار عند 320 بكسل واتجاه RTL وسمة داكنة وتكبير 200%. أكدت [لقطة Chromium عند 1280 بكسل](evidence/fix_008_2026-12-03/seat-edit-1280-en-light-after-label.png) ظهور اسم المجموعة كاملاً مع بقاء السعات 40 و50. استُخدمت جلسة وصلاحيات Dean الاصطناعية على الخادم المعزول.

أكدت قراءة `cron.job` عدم وجود مهمة فعالة لجدولة تنظيف مرفقات المشاريع. أثبت طلب HTTP منفصل رفض الوصول المجهول إلى Edge بالإجابة `401`.

### نتيجة مسار التسجيل والدفع لحساب DEV على الاستضافة

طُبق ترحيل [`24e4717`](https://github.com/AXE-Hex/Horus/commit/24e4717a9b0858a7a203e2f0209d067d7ff9cf46) الفعلي `20261204070402` بعد نجاح كل بوابات [CI](https://github.com/AXE-Hex/Horus/actions/runs/47283735975). تأكد تفعيل RLS الإجباري على جدولي الاختبار ومنع استدعاء دالة التسوية الإدارية من دوري `authenticated` و`service_role`. فُتحت نافذة حساب DEV فقط للفصل الجاري ثم أُغلقت بعد التحقق.

| الخطوة على Supabase الأساسي | النتيجة |
| --- | --- |
| Supabase Auth | عاد تسجيل الدخول الأول وتسجيل الدخول الجديد بعد التأكيد بالحالة `HTTP 200`. |
| `begin_course_first_registration` | أنشأ فاتورة اختبار واحدة لثلاثة مقررات وتسع ساعات. أعادت المحاولة المطابقة الفاتورة نفسها. |
| `get_paid_registration_groups` | عاد `HTTP 403` قبل التسوية. |
| `private.s1_settle_course_first_test_invoice` | تحقق القيد من الفاتورة ونطاقها. حُفظت تسوية اختبار واحدة بتصنيف `test_settlement` وسجل تدقيق خاص. لم تُستخدم أداة دفع ولم يُخصم مبلغ حقيقي. |
| `get_paid_registration_timetable` | عرض ست جلسات ضمن المقررات الثلاثة. |
| `confirm_paid_registration_timetable` | نجح التأكيد وأعادت المحاولة المطابقة حالة `registered`. |
| `get_my_tuition_registration` وقراءة قاعدة البيانات | بقي الإيصال والمجموعة والشعبة بعد تسجيل دخول جديد. أظهر الفحص تسجيل DEV واحداً وثلاثة سجلات مقررات وتسوية واحدة ومجموعة وشعبة واحدة. |
| إغلاق الاختبار | أُغلقت نافذة DEV الوحيدة. بقي عدد النوافذ الفعالة وسجلات التفعيل العام على مستوى الكلية صفراً، مع حفظ سجل التدقيق والطلب التجريبي. |

أثبت اختبار تزامن إضافي في نسخة معزولة أن محاولتي الإدارة المتزامنتين تنتجان قيد دفع واحداً وحدث تدقيق واحداً. استخدام حساب `axe` واختبار مزود دفع فعلي لم يحدثا. تستمر بقية متطلبات FIX-007، بما فيها تعميم التسجيل وفق نطاقه المعتمد وقبول جهاز Android، خارج قبول DEV المحدد. إصلاح محرر السعات محلي بانتظار مزامنة تغييرات Schedule Builder المترابطة.

### مزامنة واجهة تخصيص سعات الشعب

عُزل تعديل شاشة Schedule Builder عن نوافذ التسجيل ومشروعات التخصص وبقية التعديلات المحلية. يستخدم إنشاء المجموعات نموذج السعات وصلاحية المستخدم الحالية. يعرض تحرير المجموعة المصرح بها السعات الأصلية للمقارنة قبل الحفظ ويمنع نتائج التحميل المتأخرة من استبدال سياق الشعبة المختارة. أعاد توليد Dart وSlang إنتاج الملفات العشرة ببصماتها نفسها.

نجح `flutter analyze --no-pub` و`dart run custom_lint` وفحص موارد التصميم والمفاتيح. نجحت 26 حالة مركزة لاختبارات محرر السعات والهوية وتخطيط Schedule Builder والمستودع. نجحت ثماني حالات للواجهة المتكاملة بعد فصل اختبارات المشروع عن اختبارات المحرر. نجح Flutter Web. في Chromium بحجم 1280 × 1000، حفظ Dean الاصطناعي السعتين 41 و49، وبقيت المجموعة المجاورة كما هي. أعاد الاختبار المجموعة الاصطناعية إلى سعاتها الأصلية. [لقطة قبل الحفظ](evidence/fix_008_2026-12-03/seat-allocation-scoped-1280-en-light.png).

تستخدم واجهة Flutter دوال تخصيص السعات المنشورة سابقاً. لا يوجد ترحيل جديد لهذا التعديل. قبول الجهاز وإدارة بقية دورة حياة المجموعات والتفويض المؤسسي ما زالت مفتوحة.

### ظهور الإشراف في معاينة الجدول المدفوع

أكّد فحص الاستضافة وجود العمود `schedules.is_supervision` ومنح القراءة للدور المصادق مع تفعيل RLS، مع غيابه من الإسقاط المدفوع. أعيد استخدام الشارة المترجمة في الجدول الأسبوعي وفي المقرر وملخص Workspace ومعاينة التسجيل. تبقى تسمية المحاضرة أو المعمل أو السكشن كما هي. الخوادم القديمة دون العمود تعرض القيمة `false`. لا تعيد محاولة القراءة عند رفض الصلاحية.

يضيف `fix007_project_supervision_in_paid_timetable.sql` حقلاً واحداً إلى الاستجابة. تحققت مطابقة تعريف الدالة المنشورة قبل التعديل. يحافظ النص على التحقق من الدفع والمجموعة والشعبة وترتيب الجلسات ومنح التنفيذ. ترحيل العمود المحلي `20261203091126` يقابل العقد المضيف `20261204023849`، فلا حاجة إلى إنشاء العمود مرة ثانية على الاستضافة.

نجحت سبعة تأكيدات SQL للتوافق ورفض ما قبل الدفع وعزل المجموعات والحسابات. نجحت 64 حالة Flutter مركزة والتحليل وcustom lint وفحص الموارد وبناء Web. تطابقت الملفات المولدة العشرة. في Chromium اعتمدت الواجهة على Auth وPostgREST الحقيقيين في بيئة معزولة، وأظهرت شارة إشراف واحدة لمحاضرة بين ثلاث جلسات وأكدت التسجيل بعد التسوية الاصطناعية. أثبتت شجرة إمكانية الوصول وجود التسمية، وأظهرت [اللقطة الاصطناعية](evidence/fix_008_2026-12-03/paid-supervision-1440-en-light.png) بقاء نوع المحاضرة. تجاوزت أداة التحقق حالة سباق إنشاء الفاتورة بعد انتظار الاستجابة، واستُخدمت شجرة Chromium بدل مطابقة نص DOM حرفياً. لم يتطلب ذلك تغيير منطق القبول في التطبيق.

تزامن محرر السعات في [`3844a59`](https://github.com/AXE-Hex/Horus/commit/3844a59af5ae83189ec150a1227be5767bb951c9). نجحت كل بوابات [CI لمحرر السعات](https://github.com/AXE-Hex/Horus/actions/runs/47326165299). نجحت 1,313 حالة Flutter في الاختبار الكامل للّقطة الجديدة مع ثلاث حالات متخطاة دون أعلام قبول PDF على Linux. نجح [تشغيل CI المرجعي](https://github.com/AXE-Hex/Horus/actions/runs/47328780605)، ثم قصر التحديث اللاحق `7a8c956` شارة الإشراف على عضو هيئة التدريس المكلف، وأزال الشارة من معاينة الطالب. أكد فحص سجل الاستضافة وبصمة الدالة أن إسقاط الطالب التجريبي لم يُطبق. حُفظ [نصه السابق](../../../supabase/reconciliation/archive/fix007_project_supervision_in_paid_timetable.sql) واختباراته في الأرشيف، وتبقى اللقطة السابقة دليلاً تاريخياً. العقد الحالي يقرأ الإشراف من `get_my_staff_timetable` فقط ضمن حساب الموظف.

### مشغّل تنظيف مرفقات المشاريع المستبعدة

يدعم المشغّل الحالي `scripts/database/run_academic_video_cleanup.py` الخيار `--target project-attachments` مع بقاء تنظيف الفيديو هو الوضع الافتراضي. يستدعي المشغّل دالة `academic-project-attachments` بشرط التفويض ذي الغرض المحدد، ويرفض مفتاح `service_role` وملفات الاعتماد التي لا تقتصر على المالك. يقبل استجابة من صفر إلى 50 عنصراً ويستعيد المحاولة في الدورة التالية عند خطأ الشبكة أو التخزين.

نجحت اختبارات أدوات قاعدة البيانات الثلاثة عشر في `python3 -m unittest discover -s scripts/database -p 'test_*.py'`. اختبر المشغّل الفعلي وظيفة Deno وStorage المعزولين: فشل حذف أولي، رفض جلسة طالب عادية، إزالة الملف المستبعد في المحاولة التالية، بقاء الملف الذي تم تسليمه، ثم استجابة صفر في إعادة المحاولة بلا أعمال معلقة. اختبر التشغيل اعتماداً تجريبياً دون نشر أي مفاتيح.

يمكن للمشغّل العمل على الاستضافة بعد توفير اعتماد `HORUS_ACADEMIC_PROJECT_CLEANUP_TOKEN` بشكل آمن وتشغيله بواسطة منفذ مجدول. لم تُفعّل جدولة فعلية أو يُضبط اعتماد إنتاج جديد في هذه الدفعة. لم تكن هناك مهمة `cron` فعالة لوظيفة تنظيف المرفقات عند الفحص. لا يستهدف هذا المسار الرفع المهجور الذي لم يُستبعد.

### دمج جدول الموظف والتحقق من العرض

دُمج التزام الجدول المرجعي `135602d` مع مشغّل التنظيف `3d00687` بعد تقدم الفرع المشترك. تطابقت بصمات 95 مدخلاً محلياً قبل الدمج وبعده. أظهر التشغيل الأول خمس حالات فشل في تسمية الإشراف لقارئ الشاشة، وتسمية نوع جلسة المقرر، وتكرار اسم النشاط في المعاينة عند تطابقه مع عنوان المقرر. أُصلحت الحالات في المكونات دون تغيير التأكيدات أو نطاق الصلاحيات. نجحت 67 حالة Flutter مركزة والتحليل واختبارات Python الثلاثة عشر بعد الإصلاح.

يستخدم الجدول الشخصي العقد المضيف `get_my_staff_timetable` من خلال جلسة الموظف. أثبتت قراءة الاستضافة أن الدالة تعمل بصلاحيات المستدعي، وأن دور `anon` لا يستطيع تنفيذها. تعتمد مراجع الموظف على RLS الخاص بالمالك. يتطلب تكرار عقد الجدول الكامل في قاعدة محلية نظيفة مطابقة المتطلبات الحالية مثل `schedules.assistant_led`، وهو منفصل عن تغيير العرض.

The [canonical tracker](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) records task status.
