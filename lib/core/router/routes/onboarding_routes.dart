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
import 'package:horus/features/institutional/institutional.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/features/institutional/presentation/institutional_route_resolvers.dart';
import 'package:horus/features/onboarding/presentation/staff_rating_route_resolver.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/features/colleges/presentation/catalog/academic_catalog_screens.dart';

String? _collegeRouteKey(GoRouterState state) =>
    routeUuidQueryParameter(state, 'collegeId') ??
    allColleges
        .where(
          (college) => college.id == state.uri.queryParameters['collegeKey'],
        )
        .firstOrNull
        ?.id;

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
        final id = routeUuidQueryParameter(state, 'staffId');
        return id == null
            ? const RouteArgumentRecoveryScreen()
            : StaffRatingRouteResolver(
                staffId: id,
                destination: StaffRatingRouteDestination.detail,
              );
      }
      return StaffRatingDetailScreen(staffMember: staffMember);
    },
  ),
  GoRoute(
    path: '/submit-rating',
    builder: (context, state) {
      final staffMember = routeExtraDynamicMap(state);

      if (staffMember == null) {
        final id = routeUuidQueryParameter(state, 'staffId');
        return id == null
            ? const RouteArgumentRecoveryScreen()
            : StaffRatingRouteResolver(
                staffId: id,
                destination: StaffRatingRouteDestination.form,
              );
      }
      return SubmitRatingScreen(staffMember: staffMember);
    },
  ),
  GoRoute(
    path: '/department-detail',
    builder: (context, state) {
      final catalogId = state.uri.queryParameters['catalogId'];
      if (catalogId != null) {
        final college = allColleges
            .where(
              (college) =>
                  college.id == state.uri.queryParameters['collegeKey'],
            )
            .firstOrNull;
        return college == null
            ? const RouteArgumentRecoveryScreen()
            : AcademicEntryRouteScreen(
                college: college,
                entryId: catalogId,
                department: true,
              );
      }
      final extra = routeExtraMap(state);
      final department = routeExtraValue<DepartmentModel>(extra, 'department');
      final color = routeExtraValue<Color>(extra, 'color');
      if (department == null || color == null) {
        final id = routeUuidQueryParameter(state, 'departmentId');
        return id == null
            ? const RouteArgumentRecoveryScreen()
            : DepartmentRouteResolver(departmentId: id);
      }
      return DepartmentDetailScreen(department: department, color: color);
    },
  ),
  GoRoute(
    path: '/academic-staff',
    builder: (context, state) {
      final collegeData = routeExtraDynamicMap(state);

      if (collegeData == null) {
        final id = _collegeRouteKey(state);
        return id == null
            ? const RouteArgumentRecoveryScreen()
            : CollegeDirectoryRouteResolver(
                collegeId: id,
                destination: CollegeDirectoryRouteDestination.staff,
              );
      }
      return AcademicStaffScreen(collegeData: collegeData);
    },
  ),
  GoRoute(
    path: '/college-details',
    builder: (context, state) {
      final collegeData = routeExtraDynamicMap(state);

      if (collegeData == null) {
        final id = _collegeRouteKey(state);
        return id == null
            ? const RouteArgumentRecoveryScreen()
            : CollegeDirectoryRouteResolver(
                collegeId: id,
                destination: CollegeDirectoryRouteDestination.details,
              );
      }
      return CollegeDetailsScreen(collegeData: collegeData);
    },
  ),
  GoRoute(
    path: '/college-departments',
    builder: (context, state) {
      final catalogFaculty = state.uri.queryParameters['collegeKey'];
      if (catalogFaculty != null) {
        final college = allColleges
            .where((college) => college.id == catalogFaculty)
            .firstOrNull;
        return college == null
            ? const RouteArgumentRecoveryScreen()
            : AcademicDepartmentsScreen(college: college);
      }
      final extra = routeExtraMap(state);
      final college = routeExtraValue<CollegeModel>(extra, 'college');
      final color = routeExtraValue<Color>(extra, 'color');
      if (college == null || color == null) {
        final id = routeUuidQueryParameter(state, 'collegeId');
        return id == null
            ? const RouteArgumentRecoveryScreen()
            : CollegeDepartmentsRouteResolver(collegeId: id);
      }
      return CollegeDepartmentsScreen(college: college, color: color);
    },
  ),
];
