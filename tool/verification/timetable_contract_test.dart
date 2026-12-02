import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/academic/data/repositories/academic_repository.dart';
import 'package:horus/features/academic/data/repositories/staff_attendance_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Opt-in connected contract. Creates only tagged synthetic course records in
/// the dedicated local regression stack and removes its own records afterward.
void main() {
  test(
    'real timetable preserves I/I2 isolation, persistence and staff scope',
    () async {
      const statusPath = String.fromEnvironment('HORUS_LOCAL_STATUS_FILE');
      const credentialsPath = String.fromEnvironment(
        'HORUS_LOCAL_CREDENTIALS_FILE',
      );
      final settings =
          jsonDecode(File(statusPath).readAsStringSync())
              as Map<String, dynamic>;
      final fixtures =
          jsonDecode(File(credentialsPath).readAsStringSync())
              as Map<String, dynamic>;
      final url = settings['API_URL'] as String;
      expect(
        url,
        anyOf('http://127.0.0.1:57321', 'http://127.0.0.1:61321'),
        reason: 'Never write to a hosted or shared database.',
      );
      final clients = <SupabaseClient>[];
      Future<SupabaseClient> login(String role) async {
        final client = SupabaseClient(
          url,
          settings['ANON_KEY'] as String,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        clients.add(client);
        final credentials = fixtures[role] as Map<String, dynamic>;
        await client.auth.signInWithPassword(
          email: credentials['email'] as String,
          password: credentials['password'] as String,
        );
        return client;
      }

      addTearDown(() async {
        for (final client in clients) {
          await client.dispose();
        }
      });
      final student = await login('student');
      final professor = await login('professor');
      final assistant = await login('ta');
      final other = await login('unrelated');
      final guest = await login('guest');
      final admin = SupabaseClient(
        url,
        settings['SERVICE_ROLE_KEY'] as String,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      clients.add(admin);
      final profile = await admin
          .from('profiles')
          .select('department_id')
          .eq('id', student.auth.currentUser!.id)
          .single();
      final current = (await AcademicRepository(student).getCurrentSemester())!;
      final seededSchedule = await AcademicRepository(student)
          .getStudentSchedule(
            studentId: student.auth.currentUser!.id,
            semester: current.code,
            semesterId: current.id,
          );
      expect(
        seededSchedule,
        isNotEmpty,
        reason:
            'Existing assigned registrations must load even when the legacy label differs from the term code.',
      );
      final marker =
          'CONTRACT-${DateTime.now().microsecondsSinceEpoch}, "quoted"';
      final term = await admin
          .from('semesters')
          .insert({
            'code': marker,
            'name_en': 'Synthetic timetable term',
            'name_ar': 'Synthetic timetable term',
            'academic_year': '2026-2027',
          })
          .select('id')
          .single();
      final fixtureTermId = term['id'] as String;
      addTearDown(() async {
        await admin.from('semesters').delete().eq('id', fixtureTermId);
      });
      final course = await admin
          .from('courses')
          .insert({
            'code': marker,
            'name_en': 'Synthetic timetable verification',
            'name_ar': 'Synthetic timetable verification',
            'semester': marker,
            'department_id': profile['department_id'],
            'professor_id': professor.auth.currentUser!.id,
          })
          .select('id')
          .single();
      final courseId = course['id'] as String;
      addTearDown(() async {
        // UUID is returned from this test's INSERT; never use a broad cleanup.
        await admin.from('schedules').delete().eq('course_id', courseId);
        await admin
            .from('student_course_registrations')
            .delete()
            .eq('course_id', courseId);
        await admin.from('attendance').delete().eq('course_id', courseId);
        await admin.from('enrollments').delete().eq('course_id', courseId);
        await admin.from('courses').delete().eq('id', courseId);
      });
      final groups = await admin
          .from('course_sections')
          .insert([
            {'course_id': courseId, 'name': 'I', 'semester': marker},
            {'course_id': courseId, 'name': 'II', 'semester': marker},
          ])
          .select('id,name');
      final groupI =
          groups.singleWhere((g) => g['name'] == 'I')['id'] as String;
      final groupII =
          groups.singleWhere((g) => g['name'] == 'II')['id'] as String;
      final sections = await admin
          .from('course_sub_sections')
          .insert([
            {'section_id': groupI, 'name': 'I2'},
            {'section_id': groupI, 'name': 'I3'},
          ])
          .select('id,name');
      final sectionI2 =
          sections.singleWhere((s) => s['name'] == 'I2')['id'] as String;
      final sectionI3 =
          sections.singleWhere((s) => s['name'] == 'I3')['id'] as String;
      final rows = await admin
          .from('schedules')
          .insert([
            for (final (room, group, subgroup, groupId, subgroupId, hour) in [
              ('lecture-I', 'I', null, groupI, null, 9),
              ('practical-I2', 'I', 'I2', groupI, sectionI2, 10),
              ('practical-I3', 'I', 'I3', groupI, sectionI3, 11),
              ('lecture-II', 'II', null, groupII, null, 12),
            ])
              {
                'course_id': courseId,
                'semester': marker,
                'day': 'sunday',
                'start_time': '$hour:00:00',
                'end_time': '${hour + 1}:00:00',
                'schedule_type': subgroup == null ? 'lecture' : 'lab',
                'room': room,
                'section_name': group,
                'sub_section_name': subgroup,
                'course_section_id': groupId,
                'course_sub_section_id': subgroupId,
                'professor_id': professor.auth.currentUser!.id,
              },
          ])
          .select('id,room');
      await admin.from('enrollments').insert({
        'student_id': student.auth.currentUser!.id,
        'course_id': courseId,
        'semester': marker,
        'status': 'approved',
      });
      await admin.from('student_course_registrations').insert({
        'student_id': student.auth.currentUser!.id,
        'course_id': courseId,
        'semester': marker,
        'section_name': 'I',
        'sub_section_name': 'I2',
        'course_section_id': groupI,
        'course_sub_section_id': sectionI2,
      });
      Future<void> expectStudentScope(SupabaseClient client) async {
        final schedule = await AcademicRepository(client).getStudentSchedule(
          studentId: client.auth.currentUser!.id,
          semester: marker,
          semesterId: fixtureTermId,
        );
        expect(schedule.map((s) => s.room), ['lecture-I', 'practical-I2']);
        expect(schedule.every((s) => s.courseId == courseId), isTrue);
        expect(
          schedule.every((s) => s.professorName == 'Development Professor'),
          isTrue,
        );
        expect(schedule.map((s) => s.startTime), ['09:00:00', '10:00:00']);
      }

      await expectStudentScope(student);
      // Codes and human-readable legacy labels differ in the existing seed.
      // The same identity must win after normalization; labels cannot erase it.
      for (final table in ['student_course_registrations', 'schedules']) {
        await admin
            .from(table)
            .update({
              'semester_id': fixtureTermId,
              'semester': 'Legacy label $marker',
            })
            .eq('course_id', courseId);
      }
      await expectStudentScope(student);

      final otherTerm = await admin
          .from('semesters')
          .select('id')
          .neq('id', fixtureTermId)
          .limit(1)
          .single();
      // A stale row may reuse a legacy label but must not cross term identity.
      await admin.from('schedules').insert({
        'course_id': courseId,
        'semester': marker,
        'semester_id': otherTerm['id'],
        'day': 'sunday',
        'start_time': '06:00',
        'end_time': '07:00',
        'section_name': 'I',
        'course_section_id': groupI,
        'professor_id': professor.auth.currentUser!.id,
      });
      await expectStudentScope(student);
      await student.auth.signOut();
      await expectStudentScope(await login('student'));
      // A legacy assignment must retain exactly the same main/subgroup isolation.
      await admin
          .from('student_course_registrations')
          .update({'course_section_id': null, 'course_sub_section_id': null})
          .eq('course_id', courseId);
      final restoredStudent = clients.last;
      await expectStudentScope(restoredStudent);
      expect(
        await AcademicRepository(other).getStudentSchedule(
          studentId: other.auth.currentUser!.id,
          semester: marker,
          semesterId: fixtureTermId,
        ),
        isEmpty,
      );
      expect(
        await AcademicRepository(other).getStudentSchedule(
          studentId: restoredStudent.auth.currentUser!.id,
          semester: marker,
          semesterId: fixtureTermId,
        ),
        isEmpty,
        reason: 'A student cannot inspect another student registration.',
      );
      final staff = await AcademicRepository(professor)
          .getTeachingStaffSchedule(
            profileId: professor.auth.currentUser!.id,
            semester: marker,
            semesterId: fixtureTermId,
          );
      expect(staff.map((s) => s.id).toSet(), rows.map((r) => r['id']).toSet());
      expect(
        await AcademicRepository(assistant).getTeachingStaffSchedule(
          profileId: assistant.auth.currentUser!.id,
          semester: marker,
          semesterId: fixtureTermId,
        ),
        isEmpty,
        reason: 'An unrelated TA assignment cannot expose this timetable.',
      );
      final query = (
        courseId: courseId,
        date: DateTime.now().toUtc().toIso8601String().substring(0, 10),
      );
      await admin.from('enrollments').insert({
        'student_id': other.auth.currentUser!.id,
        'course_id': courseId,
        'semester': marker,
        'status': 'pending',
      });
      final teacherAttendance = StaffAttendanceRepository(professor);
      final roster = await teacherAttendance.load(query);
      expect(roster.map((s) => s.studentId), [
        restoredStudent.auth.currentUser!.id,
      ]);
      await teacherAttendance.save(
        query: query,
        studentId: restoredStudent.auth.currentUser!.id,
        expectedStatus: null,
        status: 'present',
      );
      expect((await teacherAttendance.load(query)).single.status, 'present');
      await teacherAttendance.save(
        query: query,
        studentId: restoredStudent.auth.currentUser!.id,
        expectedStatus: 'present',
        status: 'late',
      );
      await expectLater(
        StaffAttendanceRepository(assistant).save(
          query: query,
          studentId: restoredStudent.auth.currentUser!.id,
          expectedStatus: 'late',
          status: 'absent',
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.conflict,
          ),
        ),
      );
      final persistedAttendance = await AcademicRepository(
        restoredStudent,
      ).getStudentAttendance(restoredStudent.auth.currentUser!.id, courseId);
      expect(persistedAttendance.single.status.name, 'late');
      await expectLater(
        teacherAttendance.save(
          query: query,
          studentId: other.auth.currentUser!.id,
          expectedStatus: null,
          status: 'present',
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.forbidden,
          ),
        ),
      );
      await expectLater(
        StaffAttendanceRepository(other).save(
          query: query,
          studentId: restoredStudent.auth.currentUser!.id,
          expectedStatus: 'late',
          status: 'absent',
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.conflict,
          ),
        ),
      );

      expect(
        await AcademicRepository(other).getTeachingStaffSchedule(
          profileId: other.auth.currentUser!.id,
          semester: marker,
          semesterId: fixtureTermId,
        ),
        isEmpty,
      );
      expect(
        await AcademicRepository(guest).getStudentSchedule(
          studentId: restoredStudent.auth.currentUser!.id,
          semester: marker,
          semesterId: fixtureTermId,
        ),
        isEmpty,
      );
      await expectLater(
        restoredStudent.from('schedules').insert({
          'course_id': courseId,
          'semester': marker,
          'day': 'sunday',
          'start_time': '15:00',
          'end_time': '16:00',
        }),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
        ),
      );
      await expectLater(
        admin.from('schedules').insert({
          'course_id': courseId,
          'semester': marker,
          'day': 'sunday',
          'start_time': '16:00',
          'end_time': '15:00',
        }),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '23514'),
        ),
      );
    },
  );
}
