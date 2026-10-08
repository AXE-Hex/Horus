import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/core/router/route_data_screen.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';
import 'package:horus/features/profiles/data/repositories/profile_directory_repository.dart';
import 'package:horus/features/onboarding/presentation/screens/staff_rating_detail_screen.dart';
import 'package:horus/features/onboarding/presentation/screens/submit_rating_screen.dart';

final staffRatingRouteProvider = FutureProvider.autoDispose
    .family<DirectoryProfileModel?, String>((ref, staffId) async {
      final userId = ref.watch(
        authControllerProvider.select((auth) => auth.user?.id),
      );
      if (userId == null) return null;
      final staff = await ref
          .watch(profileDirectoryRepositoryProvider)
          .watchProfiles(
            profileId: staffId,
            roles: const {
              UserRole.professor,
              UserRole.lecturer,
              UserRole.teachingAssistant,
              UserRole.dean,
              UserRole.departmentHead,
              UserRole.assistantHod,
            },
          );
      return staff.firstOrNull;
    });

enum StaffRatingRouteDestination {
  detail('/staff-rating-detail'),
  form('/submit-rating');

  const StaffRatingRouteDestination(this.path);
  final String path;
}

class StaffRatingRouteResolver extends ConsumerWidget {
  const StaffRatingRouteResolver({
    super.key,
    required this.staffId,
    required this.destination,
  });
  final String staffId;
  final StaffRatingRouteDestination destination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (!auth.isAuthenticated ||
        !canAccessRouteForState(destination.path, auth)) {
      return const RouteArgumentRecoveryScreen();
    }
    final provider = staffRatingRouteProvider(staffId);
    return RouteDataScreen<DirectoryProfileModel>(
      resource: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      builder: (staff) {
        // Preserve the existing read-only rating/form contract. Directory
        // identity is authoritative; it does not supply rating scores.
        final presentation = <String, dynamic>{
          'id': staff.id,
          'name': t.$meta.locale.languageCode == 'ar'
              ? staff.fullNameAr ?? staff.fullName
              : staff.fullName,
          'role': staff.roles.map((role) => role.displayName()).join(' · '),
          'generalRating': null,
          'curriculumRating': null,
        };
        return destination == StaffRatingRouteDestination.detail
            ? StaffRatingDetailScreen(staffMember: presentation)
            : SubmitRatingScreen(staffMember: presentation);
      },
    );
  }
}
