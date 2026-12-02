# STU-FRESHMAN-CONFIRM-001 — تأكيد تسجيل المستجد

- **الدور والشاشة:** مستجد بلا معدل رسمي على `/registration`.
- **هدف التحقق:** إثبات توقيت الشريحة الخامسة والخطوات من اختيار المقررات إلى الحفظ وإعادة القراءة.
- **العقد الفعلي:** `RegistrationScreen` → `RegistrationRepository.confirmStudentRegistration` → `confirm_student_registration`. يعرض `get_my_registration_status` وقت نافذة المتصل. يحصر RLS نتائج `student_course_registrations` و`student_registrations` في النطاق المخول.
- **قبل فتح الأولوية:** رفض الخادم الطلب الاعتيادي بالحالة HTTP 400 والسبب `priority_window_not_open`. أظهرت قراءة مستقلة صفر تسجيلات.
- **بعد فتح الأولوية:** اختار حساب مستجد اصطناعي آخر ثلاثة مقررات وتسع ساعات من شاشة Flutter عند 768×950، بالإنجليزية والوضع الفاتح. ظهرت المجموعة B والشعبة B1 والجدول المنشور، ثم نجح التأكيد وأصبحت الشاشة مقفلة. ظل المعدل الرسمي في حالة انتظار النشر.
- **التحقق اللاحق:** أعادت جلسة GoTrue جديدة بالهوية نفسها ثلاثة صفوف للمقررات المحددة، مع روابط الشعبة والشعبة الفرعية، وسجل تسجيل واحد بنطاق B/B1. أعادت جلسة طالب آخر صفر صفوف. أعاد التكرار `already_registered` ولم يتغير العدد.
- **حالة واجهة إضافية:** عند اختيار مجموعة وشعبة لا جدول منشور لهما، بقي زر المراجعة معطلًا. أعيدت المحاولة بالشعبة B1 بعد تحديدها من الواجهة.
- **الحالة:** VERIFIED_DONE للحالات المذكورة على بيئة Supabase اصطناعية معزولة. لم يحتج هذا التحقق إلى تغيير التطبيق أو عقد التسجيل.
- **الخطوة التالية:** التحقق من وصول المرشد لخطة الطالب المرتبط به.

[المراجعة](../evidence/2026-11-24/freshman_confirmation_768_en_light_review_before_submit.png) · [التأكيد](../evidence/2026-11-24/freshman_confirmation_768_en_light_confirmed_after_submit.png) · [اختيار B1](../evidence/2026-11-24/freshman_confirmation_768_en_light_B1_selected.png) · [غياب الجدول](../evidence/2026-11-24/freshman_confirmation_768_en_light_review_control.png)
