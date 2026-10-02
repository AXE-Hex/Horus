import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/features/onboarding/presentation/screens/language_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/theme_screen.dart';
import 'package:horus/features/splash/presentation/screens/splash_screen.dart';
import 'package:horus/features/welcome/presentation/screens/welcome_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/college_details_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/academic_staff_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/college_departments_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/submit_rating_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/staff_rating_detail_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/department_detail_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/colleges_screen.dart';

import 'package:horus/features/shared/presentation/screens/transition_screen.dart';
import 'package:horus/features/institutional/data/models/institutional_models.dart';
import 'package:horus/core/router/route_arguments.dart';

final List<RouteBase> onboardingRoutes = [
  GoRoute(
    path: '/language-selection',
    builder: (context, state) => const LanguageScreen(),
  ),
  GoRoute(
    path: '/ui-style-selection',
    // DS v2 has a single canonical Horus style. Keep the old path as a
    // compatibility redirect without exposing the retired style chooser.
    redirect: (context, state) => '/theme-selection',
  ),
  GoRoute(
    path: '/theme-selection',
    builder: (context, state) => const ThemeScreen(),
  ),
  GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
  GoRoute(
    path: '/colleges-selection',
    builder: (context, state) => const CollegesScreen(isOnboarding: false),
  ),
  GoRoute(path: '/', builder: (context, state) => const WelcomeScreen()),
  GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
  GoRoute(
    path: '/transition',
    builder: (context, state) {
      final extras = routeExtraMap(state);
      final nextPath = routeExtraValue<String>(extras, 'nextPath') ?? '/';
      final message = routeExtraValue<String>(extras, 'message');
      final locale = routeExtraValue<Locale>(extras, 'newLocale');
      final onComplete = routeExtraValue<VoidCallback>(extras, 'onComplete');
      return TransitionScreen(
        nextPath: nextPath.startsWith('/') && !nextPath.startsWith('//')
            ? nextPath
            : '/',
        message: message,
        newLocale: locale,
        onComplete: onComplete,
        isRefresh: routeExtraValue<bool>(extras, 'isRefresh') ?? false,
      );
    },
  ),
  GoRoute(
    path: '/staff-rating-detail',
    builder: (context, state) {
      final staffMember = routeExtraDynamicMap(state);

      if (staffMember == null) {
        return const RouteArgumentRecoveryScreen();
      }
      return StaffRatingDetailScreen(staffMember: staffMember);
    },
  ),
  GoRoute(
    path: '/submit-rating',
    builder: (context, state) {
      final staffMember = routeExtraDynamicMap(state);

      if (staffMember == null) {
        return const RouteArgumentRecoveryScreen();
      }
      return SubmitRatingScreen(staffMember: staffMember);
    },
  ),
  GoRoute(
    path: '/department-detail',
    builder: (context, state) {
      final extra = routeExtraMap(state);
      final department = routeExtraValue<DepartmentModel>(extra, 'department');
      final color = routeExtraValue<Color>(extra, 'color');
      if (department == null || color == null) {
        return const RouteArgumentRecoveryScreen();
      }
      return DepartmentDetailScreen(department: department, color: color);
    },
  ),
  GoRoute(
    path: '/academic-staff',
    builder: (context, state) {
      final collegeData = routeExtraDynamicMap(state);

      if (collegeData == null) {
        return const RouteArgumentRecoveryScreen();
      }
      return AcademicStaffScreen(collegeData: collegeData);
    },
  ),
  GoRoute(
    path: '/college-details',
    builder: (context, state) {
      final collegeData = routeExtraDynamicMap(state);

      if (collegeData == null) {
        return const RouteArgumentRecoveryScreen();
      }
      return CollegeDetailsScreen(collegeData: collegeData);
    },
  ),
  GoRoute(
    path: '/college-departments',
    builder: (context, state) {
      final extra = routeExtraMap(state);
      final college = routeExtraValue<CollegeModel>(extra, 'college');
      final color = routeExtraValue<Color>(extra, 'color');
      if (college == null || color == null) {
        return const RouteArgumentRecoveryScreen();
      }
      return CollegeDepartmentsScreen(college: college, color: color);
    },
  ),
];
