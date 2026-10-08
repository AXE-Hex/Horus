import 'package:go_router/go_router.dart';
import 'package:horus/features/students/presentation/screens/digital_id_screen.dart';

import 'package:horus/features/colleges/presentation/screens/college_portal_screen.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/router/route_arguments.dart';

final List<RouteBase> homeRoutes = [
  // Retain deep-link paths as thin, capability-guarded compatibility aliases.
  // The global route guard checks the old route contract before these redirects.
  GoRoute(path: '/control', redirect: (context, state) => '/university'),
  GoRoute(path: '/dashboard', redirect: (context, state) => '/university'),
  GoRoute(path: '/home', redirect: (context, state) => '/feed'),
  GoRoute(
    path: '/digital-id',
    builder: (context, state) {
      final extras = routeExtraMap(state) ?? const <String, Object?>{};
      return DigitalIDScreen(studentData: <String, dynamic>{...extras});
    },
  ),
  GoRoute(
    path: '/college-portal',
    builder: (context, state) {
      final key = state.uri.queryParameters['collegeKey'];
      final college =
          routeExtra<StaticCollegeData>(state) ??
          allColleges.where((college) => college.id == key).firstOrNull;

      if (college == null) {
        return const RouteArgumentRecoveryScreen();
      }
      return CollegePortalScreen(college: college);
    },
  ),
];
