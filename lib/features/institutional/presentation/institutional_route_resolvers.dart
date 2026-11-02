import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/core/router/route_data_screen.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/institutional/data/models/institutional_models.dart';
import 'package:horus/features/institutional/presentation/providers/institutional_provider.dart';
import 'package:horus/features/onboarding/presentation/screens/college_departments_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/department_detail_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/college_details_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/academic_staff_screen.dart';

class DepartmentRouteResolver extends ConsumerWidget {
  const DepartmentRouteResolver({super.key, required this.departmentId});
  final String departmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated ||
        auth.isLoading ||
        !canAccessRouteForState('/department-detail', auth)) {
      return const RouteArgumentRecoveryScreen();
    }
    final provider = departmentByIdProvider(departmentId);
    return RouteDataScreen<DepartmentModel>(
      resource: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      builder: (department) => DepartmentDetailScreen(
        department: department,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class CollegeDepartmentsRouteResolver extends ConsumerWidget {
  const CollegeDepartmentsRouteResolver({super.key, required this.collegeId});
  final String collegeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated ||
        auth.isLoading ||
        !canAccessRouteForState('/college-departments', auth)) {
      return const RouteArgumentRecoveryScreen();
    }
    final provider = legacyCollegeProvider(collegeId);
    return RouteDataScreen<CollegeModel>(
      resource: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      builder: (college) => CollegeDepartmentsScreen(
        college: college,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

enum CollegeDirectoryRouteDestination {
  details('/college-details'),
  staff('/academic-staff');

  const CollegeDirectoryRouteDestination(this.path);
  final String path;
}

class CollegeDirectoryRouteResolver extends ConsumerWidget {
  const CollegeDirectoryRouteResolver({
    super.key,
    required this.collegeId,
    required this.destination,
  });
  final String collegeId;
  final CollegeDirectoryRouteDestination destination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated ||
        !canAccessRouteForState(destination.path, auth)) {
      return const RouteArgumentRecoveryScreen();
    }
    final provider = legacyCollegeProvider(collegeId);
    return RouteDataScreen<CollegeModel>(
      resource: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      builder: (college) {
        if (destination == CollegeDirectoryRouteDestination.staff) {
          return AcademicStaffScreen(collegeData: {'id': college.id});
        }
        final catalog = allColleges
            .where(
              (entry) => entry.id.toLowerCase() == college.code?.toLowerCase(),
            )
            .firstOrNull;
        return catalog == null
            ? const RouteArgumentRecoveryScreen()
            : CollegeDetailsScreen(
                collegeData: legacyCollegeVisualData(catalog),
              );
      },
    );
  }
}
