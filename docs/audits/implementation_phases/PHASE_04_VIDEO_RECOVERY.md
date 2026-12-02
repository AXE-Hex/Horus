# المرحلة 04 — رفع الفيديو واستعادة النقل

**الحالة** IN_PROGRESS. التغيير الموثق محلي فقط. لم يعدّل النشر أو التفويض المؤسسي.

## نتائج القبول

| الشرط | الحالة | الدليل |
| --- | --- | --- |
| إيقاف ثم استئناف H.264 في الحوار | VERIFIED_DONE | اختبار سابق فعلي بملف 18.5 MB ودفعات 6 MiB. [الحالة الأم](../academic_roles/cases/AFM-VIDEO-001.md) |
| التخلص من رفع معلق وعملية تأكيد مرئية | VERIFIED_DONE | Chromium حقيقي 390×844 مع أول دفعة وتأكيد وإعادة قراءة API |
| حفظ حدود الملكية والتكرار | VERIFIED_DONE | اختبارات pgTAP وAuth/API وإجراء تدقيق واحد |
| تنافس الإتمام مع الإلغاء وحماية الملف الجاهز | VERIFIED_DONE | خطأ مقصود في الترتيب الزمني يُنشئ نسخة متأخرة فعلية، ثم يزيلها Edge مع بقاء الفيديو الجاهز السابق |
| صلاحية الحجز | PARTIALLY_IMPLEMENTED | رفض إتمام بعد 24 ساعة مثبت. تبقى إزالة أجزاء TUS والكائنات المنتهية بخدمة دورية |
| منع الأيتام واستعادة التنظيف | PARTIALLY_IMPLEMENTED | يتحقق التنظيف في الطلبات العادية والنسخ المتأخرة. يبقى طابور/retry بعد فشل Storage أو توقف العامل |
| Recovery after dialog closure and application restart | PARTIALLY_IMPLEMENTED | Dialog reopen and Chromium reload passed. Native process restart remains unverified. |
| عزل الحساب وعودة الشبكة | PARTIALLY_IMPLEMENTED | نطاق الإلغاء مضبوط. لم يثبت استئناف تلقائي بعد إغلاق التطبيق أو الاستئناف عبر جهازين |
| التشغيل داخل Chromium للمحتوى المسموح | VERIFIED_DONE | تشغيل H.264 من كائن خاص مؤقت التوقيع. إثبات الدفعة السابقة |
| التشغيل الفعلي على جهاز أصلي | BLOCKED | لا تشغيل أصلي متاح موثق لهذا المسار ضمن هذه الدفعة |

These are ten grouped acceptance conditions: five verified, four partial and one blocked. Counts represent acceptance conditions, not the number of tests run.

[حالة الإلغاء والأدلة](../academic_roles/cases/AFM-VIDEO-DISCARD-001.md) · [حدود الدورة الكاملة](../project_completion/HORUS_FILE_MEDIA_AUDIT.md)

## Dialog recovery, 2026-11-28

The prior dialog owned the file handle, reservation and resumable transfer. Once it closed, the next dialog started without any of that state. The [transfer provider](../../../lib/features/academic/presentation/providers/academic_draft_video_transfers_provider.dart) now retains pending transfers in memory for the current authenticated scope and exact course and folder. The [upload dialog](../../../lib/features/academic/presentation/widgets/course_draft_upload_dialog.dart) restores the file name, immutable title and acknowledged progress. Resume uses the same upload and asks Storage for the current offset. The user can close the dialog or confirm permanent discard; no new upload can replace a pending one. Scope changes, successful finalization and successful discard clear their corresponding retained state. No file handles or upload URLs are written to disk.

The [widget regression](../../../test/features/academic/course_draft_video_recovery_test.dart) uses the actual upload repository and simulated HTTP responses. It checks resume after the first 6 MiB, two distinct destinations, an account round trip while the dialog is closed, and server-confirmed discard after reopening. A [repository regression](../../../test/features/academic/academic_draft_video_repository_test.dart) simulates Storage accepting data but losing the acknowledgement. On retry, a new HEAD requests the acknowledged position and the first chunk is not sent again.

The first full Flutter run exited 1: 1,173 passed and three new widget cases exceeded the fixture's original deadline while the Web compiler was running. The fixture now waits for named stages of the asynchronous file I/O and keeps the same progress, offset, receipt and isolation assertions. Flutter analysis, custom lint, the architecture check and a Web release build with loopback-only defines passed.

| Verification command | Result |
| --- | --- |
| `flutter test --no-pub --reporter expanded --concurrency 6` | Exit 0; 1,176 passed. Includes all three new dialog scenarios. |
| `flutter test --no-pub --reporter expanded test/features/academic/course_draft_video_recovery_test.dart test/features/academic/academic_draft_video_repository_test.dart test/features/academic/course_workspace_screen_test.dart` | Exit 0; 37 passed. Includes the supplemental lost-acknowledgement scenario, which was added after the full run started. |
| `flutter analyze --no-pub`, `dart run custom_lint`, `python3 .github/scripts/check_architecture.py` | Exit 0; no findings. |
| `flutter build web --release --no-pub` with loopback-only client defines | Exit 0; Web build and Wasm dry run passed. |
| `flutter build apk --debug --no-pub` with loopback-only client defines | Exit 0; Android debug APK built. Device playback was not tested. |

This is session-bound recovery. An attempt to start the disposable `HorusCI` backend did not progress past container image downloads and was stopped before migration replay. No updated live screenshot or browser pass is claimed. Restart and browser-refresh recovery, live network interruption in the updated UI, abandoned staging cleanup and native playback remain open. No SQL, storage policies or hosted configuration changed in this batch.

## Bounded Storage cleanup retry, 2026-11-28

The [Edge cleanup routine](../../../supabase/functions/academic-draft-upload/video_upload.ts) previously made one best-effort DELETE and did not retry a failed Storage response. It now retries a 5xx or transport failure once for the same authorized object, within the original ten-second budget per bucket. It does not retry 4xx responses or forward credentials through redirects. The existing discard and finalization checks still decide whether each bucket may be cleaned; cleanup never changes the database transition or deletes a completed object on the ready path.

`deno test --cached-only --no-check supabase/functions/academic-draft-upload/mp4_content_test.ts supabase/functions/academic-draft-upload/video_upload_test.ts` passed 12 tests (six existing parser checks and six cleanup checks). The [new cases](../../../supabase/functions/academic-draft-upload/video_upload_test.ts) verify exact keys, bounded retries, fail-closed authorization and no cleanup for a ready video. Deno formatting and lint passed. Type checking was blocked by missing cached Node declarations; the runtime run did not substitute for it. Live Storage verification was not rerun.

Next: add durable cleanup for outages or worker interruption and a bounded expiry sweep. Retain the terminal reservation and recheck protection for ready and referenced files before removing any object.

## Phase 04 — 2026-11-28

**الحالات:** `AFM-VIDEO-001`، `AFM-VIDEO-CLEANUP-001`، `AFM-VIDEO-RESTART-001`. المتطلبات: استعادة رفع الفيديو بعد الانقطاع وإعادة التشغيل، تنظيف الكائنات المؤقتة، وعدم تعديل الملفات المكتملة أو المرتبطة. النطاق أستاذ أو معيد مكلف بالمقرر وتسمح له صلاحية رفع المواد. تبقى حالة التسليم `IN_PROGRESS`.

| النطاق | التنفيذ والأمان | التحقق |
| --- | --- | --- |
| تنظيف Storage | أضيف [الترحيل](../../../supabase/migrations/20261128041437_academic_draft_video_cleanup_sweep.sql) بمؤشر دائم ومسح 50 مفتاحًا لكل حاوية خاصة في الدفعة. تقفل قاعدة البيانات الحجز عند التحقق من الأهلية وتتجاوز الحجوزات المقفلة. تبقى الكائنات النهائية الجاهزة أو المشار إليها خارج الحذف وتبقى سجلات الحجوزات. [معالج Edge](../../../supabase/functions/academic-draft-upload/video_cleanup.ts) يجمع المفاتيح الصحيحة ويعيد طلبًا عابرًا فاشلًا داخل مهلة محدودة. لا يملك العميل صلاحية تشغيل الدفعة. | إعادة معزولة لـ105 ترحيلات: `supabase test db --local` نجح، 53 حزمة و1,779 تأكيدًا. `deno test --cached-only --no-check supabase/functions/academic-draft-upload/` نجح بـ16 حالة. اجتاز المعالج أربع تجارب مع Storage وPostgREST فعليين عبر Deno المحلي: رفض العميل، الإقفال المتزامن، حماية الملف الجاهز والرفع النشط، واسترجاع كائن وصل متأخرًا. لم تُفعّل جدولة مستضافة. |
| الاستعادة بعد إعادة تشغيل التطبيق | [بيانات الاستعادة](../../../lib/features/academic/data/repositories/academic_draft_video_checkpoints.dart) تُكتب من خلال مخزن المنصة الآمن، بمفتاح يعتمد البيئة والحساب وسياق الصلاحيات والمقرر والمجلد. لا تخزن بيانات دخول أو مقبض ملف أو مساره المحلي. يطلب [الحوار](../../../lib/features/academic/presentation/widgets/course_draft_upload_dialog.dart) اختيار الأصل من جديد. يتحقق [المستودع](../../../lib/features/academic/data/repositories/academic_draft_video_repository.dart) من الحجم وSHA-256 ومصدر رابط الرفع قبل أي نقل، ثم يأخذ الموضع من Storage. أضيف النص إلى Slang بالعربية والإنجليزية والألمانية والصينية. | 39 اختبارًا مركزًا نجحت على الاختبارات الثلاثة `academic_draft_video_repository_test.dart` و`course_draft_video_recovery_test.dart` و`course_workspace_screen_test.dart`. اختبرنا إعادة إنشاء التطبيق والموفر، إعادة اختيار الملف، رفض ملف مختلف بنفس الحجم، وعدم عرض حالة حساب أو مجلد مختلف. نجح `flutter analyze --no-pub` و`dart run custom_lint` وبناء Web release وAndroid debug مع إعداد محلي. لم يُختبر إعادة التشغيل فعليًا على جهاز أصلي. |

**التزامن:** أكد GitHub وصول متطلبات H13 غير المفعّلة في `0810ad3` وحزمة الرفع والتنظيف في `2281a5a` على الفرع الخاص `feat/messaging-presence-media-ci`. اجتازت الحزمة المعزولة 64 ترحيلًا و37 حزمة pgTAP بإجمالي 1,203 تأكيدات، وأُجريت 22 حالة تشغيل Deno وثلاثة اختبارات Python. يبقى اختبار الـ105 ترحيلات منفصلًا عن الحزمة المرفوعة. لم يجرِ نشر أو تعديل مجدول على Supabase. [شروط الاستعادة والترقية](HORUS_HOSTED_RECONCILIATION_2026-11-28.md). لا يحذف ماسح الكائنات أجزاء TUS غير المكتملة التي لم تنتج كائن Storage؛ ونسخة المصدر الخاصة ذات 4,277 ملفًا ليست نسخة بيانات مستضافة.

**قبول Chromium محليًا:** استُخدم تطبيق Flutter Web الفعلي، وعرض 390×844 بالإنجليزية والوضع الداكن مع حساب اختباري. أوقف الاختبار رفع MP4 اصطناعي بعد تأكيد أول 6 MiB، أعاد تحميل التطبيق، ثم اختار الملف الأصلي من جديد. أكد PostgREST ظهور مسودة خاصة واحدة ولم تُسجّل أخطاء وقت تشغيل. [حالة الاستعادة](../academic_roles/evidence/AFM-VIDEO-RESTART-001/video-restart-390-en-dark-pending.png) · [المسودة المكتملة](../academic_roles/evidence/AFM-VIDEO-RESTART-001/video-restart-390-en-dark-complete.png) · [سجل Chromium](../academic_roles/evidence/AFM-VIDEO-RESTART-001/browser-restart-acceptance.log) · [سجل Storage](../academic_roles/evidence/AFM-VIDEO-RESTART-001/cleanup-final-live.log). لم يظهر جهاز موصول عبر `adb devices -l`.

**تشغيل دفعة محلية:** يوفر `scripts/database/run_local_academic_video_cleanup.py` تشغيلًا يدويًا لدفعة واحدة في اختبار معزول. يجب تمرير ملف الحالة الخاص عبر `--status-file` وعنوان الخدمة المحلي عبر `--function-origin`. نجح استدعاء الخدمة المعزولة وفشل عنوان غير محلي قبل إرسال الطلب. تبقى جدولة الاستضافة غير مفعلة. لا يُستخدم مفتاح الخدمة في طابور `pg_net` دون مراجعة منفصلة لصلاحيات القراءة؛ يوضح [دليل جدولة Supabase](https://supabase.com/docs/guides/functions/schedule-functions) أن الطابور يحتفظ بالمفتاح مفكوك التشفير أثناء الانتظار.

**الجدولة المحلية:** شغّلت تجربتان معزولتان دفعتين متتاليتين لكل تجربة، وحُذف الملف المؤقت أولًا ثم الكائن النهائي المتأخر في الدفعة التالية مع بقاء الفيديو الجاهز. يُرفض المفتاح العام وحده. [نتائج الجدولة وأوامرها](../academic_roles/cases/AFM-VIDEO-SCHEDULE-001.md).

**العمل المستقل التالي:** مراجعة عقد مستندات PDF والرفع الخاص بمعزل عن النشر، والتحقق من الاستعادة على جهاز أصلي عند إتاحته. يبقى النشر مشروطًا بتمرين ترقية ممثل واستعادة قابلة للتنفيذ.
