import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final courseFileRepositoryProvider = Provider<CourseFileRepository>(
  (ref) => CourseFileRepository(ref.watch(supabaseClientProvider)),
);

class CourseFileRepository {
  CourseFileRepository(this._client);

  final SupabaseClient _client;

  Future<Uri> accessUrl({
    required String courseId,
    required String fileId,
    bool download = false,
  }) => _authorizedUrl(courseId: courseId, fileId: fileId, download: download);

  Future<Uri> imagePreviewUrl({
    required String courseId,
    required String fileId,
  }) => _authorizedUrl(
    courseId: courseId,
    fileId: fileId,
    expectedType: SharedFileType.image,
  );

  Future<Uri> videoPreviewUrl({
    required String courseId,
    required String fileId,
  }) => _authorizedUrl(
    courseId: courseId,
    fileId: fileId,
    expectedType: SharedFileType.video,
  );

  /// Re-read through RLS before signing; never trust a cached record's path.
  Future<Uri> _authorizedUrl({
    required String courseId,
    required String fileId,
    bool download = false,
    SharedFileType? expectedType,
  }) async {
    try {
      final row = await _client
          .from('shared_files')
          .select(
            'id,uploader_id,course_id,title,file_path,file_type,file_size,'
            'download_count,is_public,created_at,deleted_at',
          )
          .eq('id', fileId)
          .eq('course_id', courseId)
          .isFilter('deleted_at', null)
          .maybeSingle();
      if (row == null) {
        throw SecurityException(
          code: 'COURSE-FILE-ACCESS',
          message: t.resource_errors.course_file_unavailable,
        );
      }
      final file = SharedFileRecord.fromJson(row);
      final parts = file.path.split('/');
      if (file.id != fileId ||
          file.courseId != courseId ||
          file.deletedAt != null ||
          (expectedType != null &&
              (file.fileType != expectedType ||
                  SharedFileUpload.courseFileFormat(parts.last)?.type !=
                      expectedType)) ||
          parts.length != 4 ||
          file.path !=
              SharedFileUpload.buildCourseFilePath(
                courseId: courseId,
                uploaderId: file.uploaderId,
                fileId: fileId,
                fileName: parts.last,
              )) {
        throw SecurityException(
          code: 'COURSE-FILE-PATH',
          message: t.resource_errors.course_file_unavailable,
        );
      }
      final url = Uri.parse(
        await _client.storage
            .from('course_files')
            .createSignedUrl(file.path, 60),
      );
      return download
          ? url.replace(
              queryParameters: {...url.queryParameters, 'download': parts.last},
            )
          : url;
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }
}
