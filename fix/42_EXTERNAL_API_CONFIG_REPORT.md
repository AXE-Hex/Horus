# 42 — حذف إعدادات External API غير المستخدمة

STATUS: نفّذت إزالة الإعدادات الوهمية بعد تتبع المراجع؛ الاختبارات المركزة يتولاها العميل المنسق.

- المجال: البنية المشتركة للإعدادات. لا تغيير لمسارات البيانات الفعلية أو Supabase أو الصلاحيات أو S1/S2/S3.
- الملفات: `.env.example` و`lib/core/config/env_config.dart` فقط.
- الدليل: البحث عن `API_URL|API_KEY|apiUrl|apiKey` في lib/test والمستودع كشف التعريفين، وسطر debug داخلي لـ apiUrl، ولا أي caller للخدمة الخارجية. لم يُحذف API_URL في `scripts/database/storage_api_test.py` لأنه مفتاح من ناتج Supabase CLI المحلي.
- التغيير: إزالة ثابتَي apiUrl/apiKey وسطر API URL من getDebugInfo والقسم الموافق في المثال. لا endpoint مخترع ولا تعديل ملف .env الفعلي.
- اختبار جديد: غير مطلوب لثوابت غير مستعملة؛ لا integration سلوكي لها. اختبارات الإعدادات الحالية تغطي loopback ومنع service_role/secret keys؛ تُدرج ضمن تحقق root.
- التحقق المنفذ: `dart format --output=none --set-exit-if-changed lib/core/config/env_config.dart` نجح: ملف واحد، صفر تغييرات. `git diff --check` نجح. راجعت diff الكامل للملفين؛ لا تغيير آخر.
- analyze/lint/tests/build: لم يشغّلها هذا العميل للبند42؛ يتحقق المنسق من النسخة النهائية دون تزاحم SDK commands.
- قاعدة البيانات والإنتاج: لم يتم الوصول إليهما. لا commit أو push أو staging.
- مراجعة clean-code-guard: نظيف؛ حذف declarations ميتة دون abstraction أو dependency أو إضعاف boundary. مراجعة docs-guard: الروابط والمطالب في تقرير backlog موثقة من المصدر، مع تمييز الاختبار الجاري عن الإثبات التاريخي.
