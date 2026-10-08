# Tutorials — إرشادات فعلية للمجالات الحالية

الحالة: إرشادات نصية مترجمة منفذة؛ focused widget tests PASS؛ التحقق النهائي المجمع لاحقًا.

- الملكية Profile / More، LEVEL 2، route `/tutorials` الحالي.
- المصدر الحالي يعرض Play icons بلا محتوى أو callback، ووعودًا للدفع وAction Plan
  رغم أن هذه الخدمات غير منفذة في المرحلة الحالية.
- التغيير: إرشادات نصية مترجمة للمجالات الخمسة الموجودة، مع انتقال حقيقي إلى
  المجال الذي يسمح به AuthState الحالي. لا فيديو مخترع أو دليل دفع/Action Plan.
- إعادة استخدام DS1 cards/scaffold/theme ومسارات المجالات الحالية، لا router جديد.
- لا تغيير schema/RLS أو منطق S1/S2/S3؛ لا تغيير session أو permissions.
- التحقق المخطط: تفاعل التنقل، الحالة الممنوعة، غياب Play/dفع وهمي، العربية/الإنجليزية
  والألمانية/الصينية، Light/Dark، Compact/Medium/Expanded/Large، text scale.
- لا ملفات فيديو تعليمية أو روابط معتمدة متاحة في المصدر؛ المخرَج إرشادات نصية داخل التطبيق.

## النتيجة

`flutter test --no-pub test/features/shared/tutorials_support_screen_test.dart
test/core/auth test/core/config/env_config_test.dart test/core/router
test/features/settings/security_screen_test.dart
test/features/settings/change_password_screen_test.dart --timeout 30s`:
PASS، 88/88 في المجموعة، منها 6 اختبارات جديدة للإرشادات/Support.

تغطية العرض: 320/768/1440/1920، اللغات الأربع، Light/Dark، text scale 1.5؛
فُحص الانتقال الفعلي إلى Feed، غياب المجالات الممنوعة، وعدم عرض مجالات لهوية غير جاهزة.
حُذف الرقم `19XXX` من Support دون اختراع رقم بديل. لا ادعاء لتنفيذ نظام تذاكر.
التنسيق و`git diff --check`: PASS. Analyze/Lint/Build النهائي: PENDING.
لا DB/schema أو production، ولا commit/push. الدليل widget-level، لا runtime device.
