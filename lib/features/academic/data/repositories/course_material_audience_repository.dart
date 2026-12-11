import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/features/academic/domain/course_material_audience.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final courseMaterialAudienceRepositoryProvider =
    Provider<CourseMaterialAudienceRepository>(
      (ref) =>
          CourseMaterialAudienceRepository(ref.watch(supabaseClientProvider)),
    );

typedef CourseMaterialFolder = ({String id, String name});
typedef CourseMaterialFile = ({
  String id,
  String title,
  String mime,
  int? byteCount,
  DateTime? readyAt,
});

typedef CourseMaterialVersion = ({
  String id,
  String title,
  DateTime replacedAt,
});

class CourseMaterialAudienceRepository {
  CourseMaterialAudienceRepository(this._client);

  final SupabaseClient _client;
  static const pageSize = 24;

  Future<List<CourseMaterialFolder>> getFolderPath({
    required String courseId,
    required String folderId,
  }) async {
    const rpc = 'get_course_material_folder_path';
    try {
      final rows = await _client.rpc<List<dynamic>>(
        rpc,
        params: {'p_course_id': courseId, 'p_folder_id': folderId},
      );
      final path = <CourseMaterialFolder>[];
      final ids = <String>{};
      for (final json in rows) {
        final row = DbRow(json, context: rpc);
        final id = row.requiredString('id');
        if (row.requiredInt('depth') != path.length || !ids.add(id)) {
          throw const FormatException('Invalid material folder ancestry');
        }
        path.add((id: id, name: row.requiredString('name')));
      }
      if (path.isNotEmpty && path.last.id != folderId) {
        throw const FormatException('Unexpected material folder destination');
      }
      return List.unmodifiable(path);
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == '42501' || error.code == 'PGRST116') return const [];
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<CourseMaterialFolder>> listFolders({
    required String courseId,
    required String? parentId,
    required int offset,
    String query = '',
    CourseMaterialSort sort = CourseMaterialSort.title,
  }) async {
    final search = query.isNotEmpty || sort != CourseMaterialSort.title;
    try {
      final rows = await _client.rpc<List<dynamic>>(
        search
            ? 'search_course_material_folders'
            : 'list_course_material_folders',
        params: {
          'p_course_id': courseId,
          'p_parent_id': parentId,
          if (search) 'p_query': query,
          if (search) 'p_sort': sort.name,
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
      if (!search && error.code == 'PGRST202' && parentId == null) {
        return const [];
      }
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<CourseMaterialFile>> listFiles({
    required String courseId,
    required String folderId,
    required int offset,
    String query = '',
    CourseMaterialSort sort = CourseMaterialSort.recent,
    CourseMaterialKind kind = CourseMaterialKind.all,
  }) async {
    final search =
        query.isNotEmpty ||
        sort != CourseMaterialSort.recent ||
        kind != CourseMaterialKind.all;
    try {
      final rows = await _client.rpc<List<dynamic>>(
        search ? 'search_course_material_files' : 'list_course_material_files',
        params: {
          'p_course_id': courseId,
          'p_folder_id': folderId,
          if (search) 'p_query': query,
          if (search) 'p_sort': sort.name,
          if (search) 'p_kind': kind.name,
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
              byteCount: row.optionalInt('byte_count'),
              readyAt: row.optionalDateTime('ready_at'),
            );
          })
          .toList(growable: false);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<CourseMaterialFileDetails?> getFileDetails({
    required String courseId,
    required String folderId,
    required String fileId,
  }) async {
    const rpc = 'get_course_material_file_details';
    try {
      final rows = await _client.rpc<List<dynamic>>(
        rpc,
        params: {
          'p_course_id': courseId,
          'p_folder_id': folderId,
          'p_file_id': fileId,
        },
      );
      if (rows.isEmpty) return null;
      final row = DbRow(rows.single, context: rpc);
      final audience = row.optionalString('audience_kind');
      return (
        title: row.requiredString('title'),
        mime: row.requiredString('mime_type'),
        byteCount: row.optionalInt('byte_count'),
        availableAt: row.requiredDateTime('available_at'),
        modifiedAt: row.requiredDateTime('modified_at'),
        audience: audience == null
            ? null
            : CourseMaterialAudience.values.byName(audience),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<CourseMaterialVersion>> listVersions({
    required String courseId,
    required String folderId,
    required String fileId,
    required int offset,
  }) async {
    const rpc = 'list_course_material_version_history';
    try {
      final rows = await _client.rpc<List<dynamic>>(
        rpc,
        params: {
          'p_course_id': courseId,
          'p_folder_id': folderId,
          'p_file_id': fileId,
          'p_offset': offset,
          'p_limit': pageSize,
        },
      );
      return List.unmodifiable(
        rows.map((json) {
          final row = DbRow(json, context: rpc);
          return (
            id: row.requiredString('id'),
            title: row.requiredString('title'),
            replacedAt: row.requiredDateTime('replaced_at'),
          );
        }),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<bool> canCreate({required String courseId, String? parentId}) async {
    try {
      return await _client.rpc<bool>(
        'can_create_course_material_folder',
        params: {'p_course_id': courseId, 'p_parent_id': parentId},
      );
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'PGRST202' || error.code == '42501') return false;
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<CourseMaterialAudienceChoice>> listChoices({
    required String courseId,
    required CourseMaterialAudience audience,
    required String search,
    required int offset,
  }) async {
    try {
      final rows = await _client.rpc<List<dynamic>>(
        'list_course_material_audience_choices',
        params: {
          'p_course_id': courseId,
          'p_audience': audience.name,
          'p_search': search,
          'p_offset': offset,
          'p_limit': pageSize,
        },
      );
      return rows
          .cast<Map<String, dynamic>>()
          .map((json) {
            final row = DbRow(
              json,
              context: 'list_course_material_audience_choices',
            );
            return (
              id: row.requiredString('subject_id'),
              label: row.requiredString('label'),
            );
          })
          .toList(growable: false);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<String> createFolder({
    required String courseId,
    required String? parentId,
    required String name,
    CourseMaterialAudience? audience,
    String? subjectId,
  }) async {
    try {
      return await _client.rpc<String>(
        'create_course_material_folder',
        params: {
          'p_course_id': courseId,
          'p_parent_id': parentId,
          'p_name': name,
          'p_audience': audience?.name,
          'p_subject_id': subjectId,
        },
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<bool> canCreateForStudents({required String courseId}) async {
    try {
      return await _client.rpc<bool>(
        'can_create_course_material_folder_for_students',
        params: {'p_course_id': courseId},
      );
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'PGRST202' || error.code == '42501') return false;
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<String> createFolderForStudents({
    required String courseId,
    required String name,
    required List<String> studentIds,
  }) async {
    const rpc = 'create_course_material_folder_for_students';
    try {
      final rows = await _client.rpc<List<dynamic>>(
        rpc,
        params: {
          'p_course_id': courseId,
          'p_name': name,
          'p_student_ids': studentIds,
        },
      );
      final row = DbRow(rows.single, context: rpc);
      if (row.requiredInt('recipient_count') != studentIds.toSet().length) {
        throw const FormatException('Unexpected material recipient count');
      }
      return row.requiredString('folder_id');
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<bool> canAssignLegacyAudience({
    required String courseId,
    required String folderId,
  }) async {
    try {
      return await _client.rpc<bool>(
        'can_assign_legacy_course_material_audience',
        params: {'p_course_id': courseId, 'p_folder_id': folderId},
      );
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'PGRST202' || error.code == '42501') return false;
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> assignLegacyAudience({
    required String courseId,
    required String folderId,
    required CourseMaterialAudience audience,
    String? subjectId,
  }) async {
    try {
      await _client.rpc<void>(
        'assign_legacy_course_material_audience',
        params: {
          'p_course_id': courseId,
          'p_folder_id': folderId,
          'p_audience': audience.name,
          'p_subject_id': subjectId,
        },
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }
}
