import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/i18n/strings.g.dart';

void main() {
  for (final (locale, editor, periods, assistants, advisors, materials) in [
    (
      AppLocale.en,
      'Timetable editor',
      'Registration periods',
      'Teaching assistant assignments',
      'Academic advisor assignments',
      'Course materials',
    ),
    (
      AppLocale.ar,
      'تحرير الجدول الدراسي',
      'فترات التسجيل الأكاديمي',
      'إدارة تكليفات المعيدين',
      'إدارة المرشدين الأكاديميين',
      'المحتوى التعليمي',
    ),
    (
      AppLocale.de,
      'Stundenplan bearbeiten',
      'Anmeldezeiträume',
      'Zuweisungen für Lehrassistenzen',
      'Zuordnung akademischer Beratender',
      'Kursmaterialien',
    ),
    (AppLocale.zh, '编辑教学课表', '选课开放时段', '助教任务分配', '学业导师分配', '课程资料'),
  ]) {
    test(
      'academic navigation and page labels resolve in ${locale.name}',
      () async {
        final strings = await locale.build();
        expect(strings.academic.schedule_builder, editor);
        expect(strings.navigation.university_scheduling, editor);
        expect(strings.ui.schedule_builder.registration_access, periods);
        expect(strings.academic.manage_tas, assistants);
        expect(strings.navigation.advisor_assignments, advisors);
        expect(strings.enrollment.advisor_assignment, advisors);
        expect(strings.course_workspace.materials, materials);
      },
    );
  }
}
