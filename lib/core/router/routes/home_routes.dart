import 'package:go_router/go_router.dart';
import 'package:horus/features/home/presentation/screens/home_screen.dart';
import 'package:horus/features/home/presentation/screens/control_dashboard_screen.dart';
import 'package:horus/features/students/presentation/screens/digital_id_screen.dart';
import 'package:horus/features/students/presentation/screens/student_dashboard_screen.dart';

import 'package:horus/features/colleges/presentation/screens/college_portal_screen.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/router/route_arguments.dart';

final List<RouteBase> homeRoutes = [
  GoRoute(
    path: '/control',
    builder: (context, state) => const ControlDashboardScreen(),
  ),
  GoRoute(
    path: '/dashboard',
    builder: (context, state) => const DashboardScreen(),
  ),
  GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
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
      final college = routeExtra<StaticCollegeData>(state);

      if (college == null) {
        return const RouteArgumentRecoveryScreen();
      }
      return CollegePortalScreen(college: college);
    },
  ),
];
