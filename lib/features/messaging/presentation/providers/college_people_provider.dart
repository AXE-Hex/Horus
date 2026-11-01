import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/features/profiles/profiles.dart';

typedef CollegePeopleQuery = ({String search, UserRole? role, int page});

final collegePeopleProvider = FutureProvider.autoDispose
    .family<List<DirectoryProfileModel>, CollegePeopleQuery>((ref, query) {
      final auth = ref.watch(authControllerProvider);
      if (!auth.isReady ||
          !auth.hasPermission(RolePermission.accessMessaging)) {
        return const [];
      }
      return ref
          .watch(profileDirectoryRepositoryProvider)
          .searchMessagePeople(
            query: query.search,
            role: query.role,
            offset: query.page * 30,
          );
    }, retry: (attempt, error) => null);
