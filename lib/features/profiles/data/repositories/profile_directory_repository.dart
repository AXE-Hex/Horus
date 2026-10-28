import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileDirectoryRepository {
  final SupabaseClient _client;

  ProfileDirectoryRepository(this._client);

  Future<List<DirectoryProfileModel>> watchProfiles({
    RoleCategory? category,
    UserRole? role,
    String? profileId,
    String? collegeId,
    Set<UserRole>? roles,
    int offset = 0,
    int limit = 50,
  }) async {
    if (offset < 0 || limit < 1 || limit > 100) {
      throw ArgumentError('Profile directory pagination is out of range.');
    }

    var query = _client
        .from('profile_directory')
        .select(
          'id,full_name,full_name_ar,avatar_url,college_id,department_id,created_at,role_codes',
        );
    if (profileId != null) query = query.eq('id', profileId);
    if (collegeId != null) query = query.eq('college_id', collegeId);
    if (roles != null && roles.isNotEmpty) {
      query = query.overlaps(
        'role_codes',
        roles.map((value) => value.toDbString()).toList(),
      );
    } else if (role != null) {
      query = query.contains('role_codes', [role.toDbString()]);
    } else if (category != null) {
      query = query.overlaps(
        'role_codes',
        category.roles.map((value) => value.toDbString()).toList(),
      );
    }

    final response = await query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(offset, offset + limit - 1);
    return response
        .map((json) => DirectoryProfileModel.fromJson(json))
        .toList();
  }
}

final profileDirectoryRepositoryProvider = Provider<ProfileDirectoryRepository>(
  (ref) {
    return ProfileDirectoryRepository(ref.watch(supabaseClientProvider));
  },
);
