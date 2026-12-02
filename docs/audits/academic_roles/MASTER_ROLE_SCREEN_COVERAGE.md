# تغطية الشاشات والإجراءات حسب الدور

يعرض هذا الملف جردًا جزئيًا مستندًا إلى المسارات الفعلية في `lib/core/router/routes/` وإلى [مصفوفة H13 السابقة](../academic_authorization/H13_ACADEMIC_ROLE_WORKFLOW_MATRIX.md). إجمالي الشاشات هو عدد المسارات المرشحة المدرجة في تقرير الدور، بعد حذف التكرار داخل الدور. ظهور المسار هنا لا يثبت إتاحته للدور. أعداد الإجراءات تخص الحالات المختبرة في دفعتي 24 و25 نوفمبر. بقيت بقية حالات الشاشة غير محققة في هذه الدفعة، بما فيها أعمال لها أدلة سابقة. [متتبع HORUS](../../../planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md) هو مرجع حالة العمل.

| الدور | إجمالي الشاشات المحصورة | مكتملة | قيد التنفيذ | محجوبة | غير محققة | إجراءات محصورة لهذه الدفعة | إجراءات محققة لهذه الدفعة |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| الطالب [student](./STUDENT_IMPLEMENTATION_REPORT.md) | 25 | 0 | 0 | 0 | 25 | 0 | 0 |
| الطالب المنتظم [regularStudent](./REGULARSTUDENT_IMPLEMENTATION_REPORT.md) | 25 | 2 | 0 | 0 | 23 | 6 | 6 |
| الطالب المستجد [freshman](./FRESHMAN_IMPLEMENTATION_REPORT.md) | 25 | 1 | 0 | 0 | 24 | 6 | 6 |
| ممثل الدفعة [classRepresentative](./CLASSREPRESENTATIVE_IMPLEMENTATION_REPORT.md) | 25 | 0 | 0 | 0 | 25 | 0 | 0 |
| المعيد [teachingAssistant](./TEACHINGASSISTANT_IMPLEMENTATION_REPORT.md) | 7 | 0 | 1 | 0 | 6 | 1 | 1 |
| عضو هيئة التدريس [professor](./PROFESSOR_IMPLEMENTATION_REPORT.md) | 9 | 0 | 0 | 0 | 9 | 0 | 0 |
| المحاضر [lecturer](./LECTURER_IMPLEMENTATION_REPORT.md) | 9 | 0 | 0 | 0 | 9 | 0 | 0 |
| المرشد الأكاديمي [academicAdvisor](./ACADEMICADVISOR_IMPLEMENTATION_REPORT.md) | 2 | 0 | 1 | 0 | 1 | 3 | 3 |
| مسؤول التسجيل [registrarOfficer](./REGISTRAROFFICER_IMPLEMENTATION_REPORT.md) | 3 | 0 | 0 | 0 | 3 | 0 | 0 |
| رئيس القسم [departmentHead](./DEPARTMENTHEAD_IMPLEMENTATION_REPORT.md) | 5 | 0 | 0 | 0 | 5 | 0 | 0 |
| مساعد رئيس القسم [assistantHod](./ASSISTANTHOD_IMPLEMENTATION_REPORT.md) | 3 | 0 | 0 | 0 | 3 | 0 | 0 |
| المنسق الأكاديمي [academicCoordinator](./ACADEMICCOORDINATOR_IMPLEMENTATION_REPORT.md) | 3 | 0 | 0 | 0 | 3 | 0 | 0 |
| عميد الكلية [dean](./DEAN_IMPLEMENTATION_REPORT.md) | 4 | 0 | 0 | 0 | 4 | 0 | 0 |
| رئيس الجامعة في نموذج التشغيل [rector](./RECTOR_IMPLEMENTATION_REPORT.md) | 2 | 0 | 0 | 0 | 2 | 0 | 0 |
| الخريج [alumni](./ALUMNI_IMPLEMENTATION_REPORT.md) | 2 | 0 | 0 | 0 | 2 | 0 | 0 |
| مسؤول المكتبة [librarian](./LIBRARIAN_IMPLEMENTATION_REPORT.md) | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

## المكاتب المرشحة والأدوار التشغيلية

تُفصل مناصب وكلاء الكليات حسب الاختصاص، ونواب رئيس الجامعة، واللجان، والنيابات والتكليفات المؤقتة عن معرّفات التشغيل. حالة التفعيل `BLOCKED` إلى أن يُوثق قرار المؤسسة ونطاقه. تبقى القرارات المؤسسية الـ21 غير محققة. أدوار `dormSupervisor` و`securityOfficer` و`guest` و`parent` و`recruiter` مدرجة في نموذج التشغيل خارج التسلسل الأكاديمي لهذا التقرير.

- [مكاتب نواب وعمداء الكليات](VICE_DEAN_IMPLEMENTATION_REPORT.md)
- [القيادة الجامعية واللجان والنيابة](UNIVERSITY_LEADERSHIP_IMPLEMENTATION_REPORT.md)
- [دليل الأدوار المرشحة المرتبطة بالموارد](../../registers/HORUS_RESOURCE_LOCAL_ROLES_48_CANDIDATES.csv)
- [سجل القرارات المؤسسية](../../registers/AUTHORITY_DECISION_REGISTER.csv)

## Verified course actions

- Assigned TA, session attendance — opens the responsible professor’s existing authorized direct conversation. [Case](cases/TAS-02-F04.md)
- Assigned TA, course materials — creates and browses owner-only draft folders. [Case](cases/AFM-DRAFT-FOLDERS-001.md)
- Enrolled student, course materials — previews PNG through protected Storage. A student outside the course could not list or sign the image. [Case](cases/AFM-IMAGE-PREVIEW-001.md)
- Assigned TA, course materials — uploads and previews scoped private PNG/JPEG draft attachments. [Case](cases/AFM-FOLDER-FILE-001.md)
- Assigned TA, course materials — renames, moves and copies private draft folders and files within the course, and archives or restores multiple selected drafts within their original scope. [Case](cases/AFM-FOLDER-MANAGE-001.md)
