# Support — خطة العقد الناقص

الحالة: عقد قاعدة البيانات غير موجود؛ لا migrations منفذة لهذا البند.

فحص `supabase/migrations` و`supabase/tests` يثبت وجود permission `support.submit`
ولكن لا يثبت جدول tickets حاليًا. ذكر `support_tickets` في `001_reset.sql` هو
DROP تاريخي، وليس تعريفًا لخدمة دعم. الشاشة الحالية تعرض بريدًا ورقمًا وهميًا `19XXX`.

## التغيير المقترح للمراجعة

- المالك Profile / More، ضمن route `/support` الحالي؛ LEVEL 4.
- migration جديدة محلية تضيف `support_tickets`: UUID، صاحب التذكرة المرتبط بـAuth،
  عنوان ووصف بطول محدود، category (technical/academic/finance/other)،
  priority (normal/urgent)، status (open/in_progress/resolved/closed)، أوقات إنشاء/تحديث server.
- الإنشاء يثبت `auth.uid()` ويستخدم permission `support.submit`؛ الحالة الأولية open
  لا يختارها العميل. لا direct client UPDATE للحالة، ولا DELETE للتذاكر.
- SELECT وhistory مقصوران على صاحب التذكرة، paginated، ولا كشف لأي تذكرة مستخدم آخر.
- RPC إنشاء يعيد التذكرة المحفوظة؛ UI لا يعرض نجاحًا قبل عودته.
- attachments: bucket خاص قابل لإعادة الإنشاء من migration، path
  `userId/ticketId/uploadId/name`، وسياسات INSERT/SELECT لصاحب التذكرة فقط،
  حد حجم ونوع ملفات، metadata typed؛ تنزيل عبر تفويض Storage وليس public URL.
- الواجهة: إنشاء، category/priority، attachments، history، وstatus من الخادم.
  إعادة استخدام DS1 وRiverpod/repository؛ أربع لغات، RTL/LTR، Light/Dark، 320/768/1440/1920.
- الاختبارات: anonymous/بدون permission/مستخدمان مختلفان، منع انتحال المالك
  والحالة، حدود الإدخال/المرفق، local migration replay/pgTAP/storage validation،
  focused widget/repository tests؛ لا production.

## حدود القرار

إضافة schema/storage جديدين تحتاج تفويضًا صريحًا طبقًا لـ`AGENTS.md` §2/§11/§12.
لا يوجد عقد يحدد من موظفي الجامعة يعالج التذاكر؛ لذلك لا تُضاف صلاحيات موظف
أو واجهة إدارة أو تعديل حالة نيابة عن الآخرين من دون قرار مستقل.
حالات التتبع تعرض القيمة الحقيقية فقط، ولا توهم بوجود فريق دعم أو SLA مثبت.
البريد الحالي ليس دليلًا على خدمة تشغيلية؛ لا اختراع رقم هاتف بديل.
