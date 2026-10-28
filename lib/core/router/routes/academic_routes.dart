import 'package:go_router/go_router.dart';
import 'package:horus/features/academic/presentation/screens/transcript_screen.dart';
import 'package:horus/features/academic/presentation/screens/academic_progress_screen.dart';
import 'package:horus/features/academic/presentation/screens/grades_screen.dart';
import 'package:horus/features/academic/presentation/screens/subject_results_screen.dart';
import 'package:horus/features/academic/presentation/screens/action_plan_screen.dart';
import 'package:horus/features/academic/presentation/screens/daily_schedule_screen.dart';
import 'package:horus/features/academic/presentation/screens/schedule_builder_screen.dart';
import 'package:horus/features/academic/presentation/screens/exam_schedule_screen.dart';
import 'package:horus/features/academic/presentation/screens/attendance_reference_screen.dart';
import 'package:horus/features/academic/presentation/screens/specialization_projects_screen.dart';

import 'package:horus/features/academic/presentation/screens/professor_profile_screen.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/academic/presentation/screens/manage_tas_screen.dart';
import 'package:horus/features/academic/presentation/screens/manage_groups_screen.dart';
import 'package:horus/features/academic/presentation/screens/professor_chat_screen.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/features/academic/presentation/screens/professor_route_resolver.dart';

final List<RouteBase> academicRoutes = [
  GoRoute(path: '/grades', builder: (context, state) => const GradesScreen()),
  GoRoute(
    path: '/transcript',
    builder: (context, state) => const TranscriptScreen(),
  ),
  GoRoute(
    path: '/progress',
    builder: (context, state) => const AcademicProgressScreen(),
  ),
  GoRoute(
    path: '/subject-result',
    builder: (context, state) => const SubjectResultsScreen(),
  ),
  GoRoute(
    path: '/specialization-projects',
    builder: (context, state) => const SpecializationProjectsScreen(),
  ),
  GoRoute(
    path: '/action-plan',
    builder: (context, state) => ActionPlanScreen(),
  ),
  GoRoute(
    path: '/schedule',
    builder: (context, state) => const DailyScheduleScreen(),
  ),
  GoRoute(
    path: '/schedule-builder',
    builder: (context, state) => const ScheduleBuilderScreen(),
  ),
  GoRoute(
    path: '/exam-schedule',
    builder: (context, state) => ExamScheduleScreen(),
  ),
  GoRoute(
    path: '/attendance',
    builder: (context, state) => const AttendanceReferenceScreen(),
  ),
  GoRoute(
    path: '/professor-profile',
    builder: (context, state) {
      final profile = routeExtra<ProfessorProfile>(state);
      if (profile == null) {
        final id = routeUuidQueryParameter(state, 'professorId');
        if (id == null) return const RouteArgumentRecoveryScreen();
        return ProfessorRouteResolver(
          destination: ProfessorRouteDestination.profile,
          professorId: id,
        );
      }
      return ProfessorProfileScreen(profile: profile);
    },
  ),
  GoRoute(
    path: '/professor-dashboard',
    // Compatibility deep links now open the canonical teaching domain.
    redirect: (context, state) => '/courses',
  ),
  GoRoute(
    path: '/manage-tas',
    builder: (context, state) {
      final profile = routeExtra<ProfessorProfile>(state);
      final courseId = routeUuidQueryParameter(state, 'courseId');
      if (profile == null) {
        return state.extra != null
            ? const RouteArgumentRecoveryScreen()
            : ProfessorRouteResolver(
                destination: ProfessorRouteDestination.tas,
                courseId: courseId,
              );
      }
      return ManageTasScreen(profile: profile, courseId: courseId);
    },
  ),
  GoRoute(
    path: '/manage-groups',
    builder: (context, state) {
      final profile = routeExtra<ProfessorProfile>(state);
      if (profile == null) {
        return state.extra != null
            ? const RouteArgumentRecoveryScreen()
            : const ProfessorRouteResolver(
                destination: ProfessorRouteDestination.groups,
              );
      }
      return ManageGroupsScreen(profile: profile);
    },
  ),
  GoRoute(
    path: '/professor-chat',
    builder: (context, state) {
      final profile = routeExtra<ProfessorProfile>(state);
      if (profile == null) {
        final id = routeUuidQueryParameter(state, 'professorId');
        return id == null
            ? const RouteArgumentRecoveryScreen()
            : ProfessorChatScreen.byId(professorId: id);
      }
      return ProfessorChatScreen(profile: profile);
    },
  ),
];
