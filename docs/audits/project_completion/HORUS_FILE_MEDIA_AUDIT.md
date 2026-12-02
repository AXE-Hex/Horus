# HORUS — تدقيق منظومة الملفات والوسائط

لقطة التدقيق بتاريخ 27 نوفمبر 2026، Africa/Cairo. مرجع الحالة هو [المتتبع الرسمي](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md). راجعت المسارات الحالية، الربط بين الشاشة والمستودع والخادم للرحلات المحورية، ملفات الترحيل وتعدادات قاعدة معزولة، وأعدت التحليل و247 اختبارًا مركّزًا. تشير الأدلة السابقة إلى البيئة والنسخة التي شغّلتها.


## الفصل بين مسارات المواد

الملف المنشور يتبع shared_files وcourse_files. تستعلم [CourseFileRepository](../../../lib/features/academic/data/repositories/course_file_repository.dart) بالسجل والنطاق قبل توقيع الكائن. الرفع القديم عبر [ProfessorRepository](../../../lib/features/academic/data/repositories/professor_repository.dart) يحفظ الكائن والـmetadata بعقد سابق ويقرأ الملف المختار في الذاكرة. تستخدم الملفات الخاصة بالمجلدات مسار تخزين آخر. تعتمد الصور على Edge وacademic_drafts، بينما تنتهي دفعات الفيديو في academic_video_staging حتى يطابق الخادم بيانات الملف ثم يكتب النسخة الخاصة المرئية للمالك. التوقيع الموقت عبر id الذي يحدده الخادم. صلاحية الرفع أو المعاينة لا تمنح صلاحية النشر.

| العملية | الحالة | الحدود العملية ودليل السلوك | المصدر |
| --- | --- | --- | --- |
| إنشاء مجلد أصل | VERIFIED_DONE | اسم ونطاق مقرر/مالك، RPC، عودة ومعرّف بعد جلسة مستقلة، تكرار الطلب | [AFM-DRAFT-FOLDERS-001](../../../docs/audits/academic_roles/cases/AFM-DRAFT-FOLDERS-001.md) |
| إنشاء مجلد متداخل | VERIFIED_DONE | يحفظ الأب والمالك والمقرر، ويمنع علاقة مجلد بمقرر آخر | [AFM-DRAFT-FOLDERS-001](../../../docs/audits/academic_roles/cases/AFM-DRAFT-FOLDERS-001.md) |
| إعادة تسمية مجلد | VERIFIED_DONE | يرفض الاشتباك والاسم غير الصالح، ويحافظ على الهوية | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| نقل مجلد | VERIFIED_DONE | نطاق المالك فقط ومنع نقل فرع إلى أبنائه، مع إعادة قراءة | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| نسخ مجلد | VERIFIED_DONE | معرفات جديدة وعلاقات نسب مستقرة، مع كائنات خاصة مرجعية وحدود 200 مجلد/1,000 ملف | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| أرشفة مجلد | VERIFIED_DONE | يعزل الفرع ويمنع طلب معاينة لمرجع لا يملك نسخة نشطة | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| استعادة مجلد | VERIFIED_DONE | ترجع الهوية والموضع مع بقاء أرشفة الابن المستقلة | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| اختيار متعدد | VERIFIED_DONE | إلى 50 عنصرًا في الصفحة، مع التحقق من المجموعة وتراجع كامل عند معرّف خاطئ | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| رفع PNG/JPEG إلى مجلد | VERIFIED_DONE | يتحقق الخادم من البنية والحد 5 MiB ويحفظ بيانات انتظار ومعرف اكتمال خاص | [AFM-FOLDER-FILE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-FILE-001.md) |
| رفع MP4 إلى مجلد | VERIFIED_DONE | الحالة المحددة H.264 داخل حوار واحد. يطابق الملخص والقيود الخادمية، مع بقاء حالات التنظيف والاستعادة مؤجلة | [AFM-VIDEO-001](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md) |
| رفع بقية صيغ المجلد | NOT_STARTED | AFM-FILE-FORMATS-001. تختلف قائمة ملفات المقرر المنشورة عن قائمة المجلد الخاص | [shared_records.dart](../../../lib/features/shared/data/models/shared_records.dart) |
| استبدال الملف المحفوظ | NOT_STARTED | يمكن إعادة اختيار الملف في الحوار. لا توجد حالة قبول لاستبدال البايتات تحت الهوية المنشورة نفسها | [course_draft_files_dialog.dart](../../../lib/features/academic/presentation/widgets/course_draft_files_dialog.dart) |
| إعادة تسمية الملف | VERIFIED_DONE | تحديث عنوان العرض دون تغيير الكائن أو المالك | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| نقل الملف | VERIFIED_DONE | يرتبط Record بالمجلد المستهدف لنفس المالك والمقرر دون نقل الكائن المشترك | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| نسخ الملف | VERIFIED_DONE | هوية جديدة ومرجع للكائن المتحقق نفسه، تكرار ثابت وإعادة قراءة | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| أرشفة الملف | VERIFIED_DONE | حالة عكسية مع استبعاد العرض، ولا يلغى توقيع أصدر سابقًا فورًا | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| استعادة الملف | VERIFIED_DONE | يرجع الموضع والدليل والبايتات الأصلية | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| الحذف الدائم | NOT_STARTED | الأرشفة القائمة منفصلة عن حذف آمن يحترم مراجع النسخ. التخلص من رفع معلق ضمن AFM-VIDEO-001 | [academic_draft_folder_repository.dart](../../../lib/features/academic/data/repositories/academic_draft_folder_repository.dart) |
| بحث أسماء المسودات | NOT_STARTED | المصدر يعرض List وpagination. لا عقد بحث مستقل في حوار المجلد | [course_draft_files_dialog.dart](../../../lib/features/academic/presentation/widgets/course_draft_files_dialog.dart) |
| الترتيب والتصفية | PARTIALLY_IMPLEMENTED | يوجد ترقيم صفحات وترتيب خادمي، وعرض نشط/أرشيف. تخصيص ترتيب وبحث متقدم غير مثبت | [academic_draft_folder_repository.dart](../../../lib/features/academic/data/repositories/academic_draft_folder_repository.dart) |
| بيانات الملف | PARTIALLY_IMPLEMENTED | ID والعنوان وMIME والمقاس والملخص وحالة الاستلام محفوظة حسب الحالة؛ لا تحرير metadata حر أو Tags أو Versions مثبت | [academic_draft_folder_repository.dart](../../../lib/features/academic/data/repositories/academic_draft_folder_repository.dart) |
| التكرار والتزامن | VERIFIED_DONE | أقفال شجرة، تعارض بنطاق، إيصال قابل لإعادة القراءة، وحفظ إجراء واحد في حالات النسخ والأرشفة والفيديو المثبتة | [AFM-FOLDER-MANAGE-001](../../../docs/audits/academic_roles/cases/AFM-FOLDER-MANAGE-001.md) |
| استعادة أخطاء الرفع | PARTIALLY_IMPLEMENTED | PNG/JPEG مع إعادة المحاولة وMP4 مع HEAD ودفعات. لا استعادة بعد إعادة التطبيق وتطهير مكتمل | [AFM-VIDEO-001](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md) |
| عزل الحساب | VERIFIED_DONE | اختبارات محددة للمالك ومستخدم آخر، حذف العارض بعد فقد السياق، ورفض توقيع خارج النطاق | [AFM-IMAGE-PREVIEW-001](../../../docs/audits/academic_roles/cases/AFM-IMAGE-PREVIEW-001.md) |
| نطاق المقرر والشعبة | PARTIALLY_IMPLEMENTED | ملكية ومسار مقرر وصلاحيات عضوية في الحالات المثبتة. نشر خاص بالشعبة والسياسة المؤسسية يحتاجان عقدًا وأدلة | [TAS-04-F01](../../../docs/audits/academic_roles/cases/TAS-04-F01.md) |

## مصفوفة الأنواع عبر المراحل

الاختيار ← التحقق ← الرفع والحفظ ← الوصول والتنزيل ← العرض والعمليات. المصدر للقائمة [SharedFileUpload.courseFileFormat](../../../lib/features/shared/data/models/shared_records.dart). يقبل مسار legacy قائمة قد تختلف عن Storage المضيف الفعلي، لذلك يلزم تحقق مستقل قبل الادعاء بدعم كل تنسيق end-to-end. عمليات المجلدات تخص الملفات الخاصة المكتملة في القائمة المختبرة.

| التنسيق | الاختيار | التحقق | الرفع والحفظ | الوصول والتنزيل | العرض والعمليات |
| --- | --- | --- | --- | --- | --- |
| PDF | نعم، قائمة legacy | اسم/امتداد وحجم في المسار القائم | ملفات course_files وفق الدور؛ حالة PDF بعينها غير مختبرة هذا التدقيق | رابط موقت، فتح وتنزيل خارجيان | BLOCKED داخليًا؛ لا صفحات/Zoom/Search |
| DOC / DOCX | نعم كلاهما | DOC نوع other، وDOCX النوع المخصص؛ حد legacy | عقد CourseFileUpload؛ لم تُعد تجربة كلتا الصيغتين | توقيع مقرر وفتح خارجي | عارض داخلي غير ثابت؛ مجلدات خاصة لا تقبلهما |
| XLS / XLSX | XLSX فقط | امتداد وحجم | XLSX عقد legacy؛ نقل وحفظ خاص غير مثبتين | توقيع مقرر/خارجي إذا كان نوعًا مقبولًا | XLS خارج القائمة؛ لا عارض داخلي |
| PPT / PPTX | PPTX فقط | امتداد وحجم | PPTX عقد legacy؛ لا تحقق رحلة منفصلة اليوم | توقيع مقرر/خارجي إذا كان نوعًا مقبولًا | PPT خارج القائمة؛ لا عارض داخلي |
| TXT / CSV / Markdown | TXT فقط | TXT نوع other، CSV وMarkdown خارج القائمة | عقد legacy لـTXT | فتح وتنزيل عبر الصلاحية | لا عارض أو عمليات مجلد خاص لهذه الصيغ |
| PNG / JPG / JPEG | قائمة legacy ومسودات | مسار مسودات PNG/JPEG: تحقق Edge وحد 5 MiB | مجلد خاص محفوظ وقراءة في Chromium؛ PNG المنشور معزول بالمقرر | توقيع لمدة 60 ثانية أو صلاحية الخدمة بحسب الحالة | عارض صور، نقل ونسخ وأرشفة مثبتة في المجلد |
| WEBP / GIF | WEBP في legacy؛ GIF خارج القائمة | امتداد وحجم للـWEBP؛ إعداد المسودات يمنع كليهما | لم تثبت رحلة رفع كاملة لكل تنسيق | ملفات مقبولة تستفيد من الرابط المحمي | توافر العارض عبر فرع الصورة في المصدر؛ تشغيل WEBP غير مختبر هنا |
| MP4 H.264 | legacy ومسودات | المسودات 50 MiB، بنية ISO BMFF ومسار AVC وSHA-256؛ عقد legacy يعتمد القائمة | رفع مجزأ مع وقف واستئناف في حوار واحد، تحقق وتخزين Gated | توقيع من RPC للعارض؛ legacy يملك خيار التنزيل | Chromium فعلي للمسودات، تحكم ومقاسات مثبتة؛ Native مفتوح |
| WebM | legacy فقط | قائمة الامتدادات legacy. المسودات تقبل MP4 حصراً | اختبار تشغيل من كائن مقرر حقيقي؛ رفع مكتمل من UI لكل تنسيق غير مثبت | الرابط نفسه وفق Scope وTTL | VP8/Opus فعلي في Chromium |
| MOV وملفات أخرى | خارج قائمة ملفات المقرر | يرفضها الاختيار أو لا يملك عقدًا مخصصًا | لا نشر ضمن هذه الميزة | لا رابط وظيفة لهذه الصيغ | AFM-FILE-FORMATS-001 مفتوحة |

## الفيديو بالتفصيل

| جزء العمل | النتيجة |
|---|---|
| اختيار وإظهار الاسم والمقاس والتقدم | Flutter يظهر الاسم والمقاس ويحسب تقدم الدفعات. تجربة Chromium تبدأ من ملف حقيقي. |
| الرفع والاستئناف | H.264 MP4 خاص إلى الحد 50 MiB، في دفعات 6 MiB. رفض الرفع خارج الحجز والمالك؛ استؤنف 18.5 MB من 6 MiB مع ملف منطقي واحد. |
| الوقف والإلغاء | Pause وإعادة محاولة داخل الحوار مثبتان. حذف الحجز المؤقت والكائن المهجور والاستئناف بعد إغلاق التطبيق غير مكتملة. |
| التحقق | Edge يطابق طول MIME وملخص SHA-256 وبنية MP4 وإعلان AVC قبل إتمام السجل. تحققت حالات محتوى خاطئ، رفض غير المالك، وإتمام متزامن. فحص Malware وفك ترميز شامل في الخادم غير مثبتين. |
| الوصول | معرض الطالب المصرح يقرأ WebM ورقم HTTP 206 ويحجب غير المسجل. معاينة MP4 للمالك بعد التحقق، مع حجب التخزين المرحلي. |
| تشغيل وأزرار | Chromium أظهر play/pause/seek وسرعة 1.5×، volume 50%، mute/unmute وfullscreen مع استمرار الموضع في تجربة WebM. تحققت حركة MP4 في تجربة مستقلة من المجلد. |
| تنظيف العارض | خروج وإغلاق وwidget test للحساب، دون عنوان أو صورة خاصة متبقية. أُثبت خروج التوقيع من الصلاحية في تجربة Storage السابقة؛ إعادة بناء موضع مشغل بعد expiry لم تعمم. |
| الأجهزة | لقطات فعلية 390/768/1440. بناء Android وLinux ناجح؛ تشغيل أصلي لهذا المسار وiOS غير مثبتين. |

[أوامر الاختبار واللقطات والملفات](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md) · [استئناف Flutter](../../../lib/features/academic/data/repositories/academic_draft_video_repository.dart) · [التحقق الخادمي](../../../supabase/functions/academic-draft-upload/video_upload.ts) · [المشغل](../../../lib/features/academic/presentation/widgets/course_video_preview.dart)

## PDF بالتفصيل

- اختيار ورفع legacy. تنسيق pdf موجود في allowlist، والمصدر يتحقق من المسار والملكية قبل فتح أو تنزيل رابط موقع. لا يدّعي هذا التدقيق تشغيل دورة رفع PDF محددة على المضيف ولا صحة كل ملف PDF.
- المعاينة الخاصة. AFM-PDF-001 محجوبة بقرار اعتماد عارض يعمل على جميع المنصات المستهدفة. لا مسار صفحات أو Zoom أو بحث أو تصفح علامات داخل Flutter حاليًا.
- حد iOS 13 مثبت من مشروع Xcode. يذكر تقرير الحالة أن مرشح pdfrx المتاح محليًا يطلب iOS 15؛ موافقة التثبيت ومراجعة الترخيص وسلسلة التوريد والأمان والتوافق المطلوب خطوات لازمة. لم يضف التدقيق تبعية. يبقى فتح الملف وتنزيله خارجيًا جزءًا من العقد المتاح.
- النشر من المسودات. AFM-DRAFT-PUBLICATION-001 محجوبة إذ تعتمد سياسة حقوق المحتوى وسلطة نطاق النشر. لا تُستخدم نتيجة الرفع الخاص بوصفها قبولًا للنشر.

[أزرار الفتح والتنزيل](../../../lib/features/academic/presentation/widgets/course_file_actions.dart) · [حد iOS](../../../ios/Runner.xcodeproj/project.pbxproj) · [حدود PDF والفيديو](../../../docs/audits/academic_roles/cases/AFM-VIDEO-001.md)

المقام المستقل من المتتبع 8 حالات AFM، تحقق إغلاق 4 منها (50.00%). تبقى حالتان محجوبتين، وحالة قيد التنفيذ، وحالة لم تبدأ. صفوف العمليات أعلاه أكثر تفصيلًا ولا تضاف إلى هذا المقام.
