import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final courseMaterialAudienceRepositoryProvider =
    Provider<CourseMaterialAudienceRepository>(
      (ref) =>
          CourseMaterialAudienceRepository(ref.watch(supabaseClientProvider)),
    );

typedef CourseMaterialFolder = ({String id, String name});
typedef CourseMaterialFile = ({String id, String title, String mime});

class CourseMaterialAudienceRepository {
  CourseMaterialAudienceRepository(this._client);

  final SupabaseClient _client;
  static const pageSize = 24;

  Future<List<CourseMaterialFolder>> listFolders({
    required String courseId,
    required String? parentId,
    required int offset,
  }) async {
    try {
      final rows = await _client.rpc<List<dynamic>>(
        'list_course_material_folders',
        params: {
          'p_course_id': courseId,
          'p_parent_id': parentId,
          'p_offset': offset,
          'p_limit': pageSize,
        },
      );
      return rows
          .cast<Map<String, dynamic>>()
          .map((json) {
            final row = DbRow(json, context: 'list_course_material_folders');
            return (
              id: row.requiredString('id'),
              name: row.requiredString('name'),
            );
          })
          .toList(growable: false);
    } on PostgrestException catch (error, stackTrace) {
      // Older deployments have no direct material folders yet.
      if (error.code == 'PGRST202' && parentId == null) return const [];
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<CourseMaterialFile>> listFiles({
    required String courseId,
    required String folderId,
    required int offset,
  }) async {
    try {
      final rows = await _client.rpc<List<dynamic>>(
        'list_course_material_files',
        params: {
          'p_course_id': courseId,
          'p_folder_id': folderId,
          'p_offset': offset,
          'p_limit': pageSize,
        },
      );
      return rows
          .cast<Map<String, dynamic>>()
          .map((json) {
            final row = DbRow(json, context: 'list_course_material_files');
            return (
              id: row.requiredString('id'),
              title: row.requiredString('title'),
              mime: row.requiredString('mime_type'),
            );
          })
          .toList(growable: false);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }
}
