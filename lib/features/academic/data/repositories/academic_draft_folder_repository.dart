import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/academic/domain/academic_draft_text_format.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

final academicDraftFolderRepositoryProvider =
    Provider<AcademicDraftFolderRepository>(
      (ref) => AcademicDraftFolderRepository(ref.watch(supabaseClientProvider)),
    );

typedef AcademicDraftFolder = ({String id, String name});

typedef AcademicDraftFile = ({String id, String title, String? mime});

enum AcademicDraftSort { recent, title, created, modified, size, type }

typedef AcademicDraftFileUpload = ({
  String courseId,
  String folderId,
  String id,
  String title,
  String mime,
  Uint8List bytes,
});

typedef AcademicDraftFileCopy = ({
  String courseId,
  String fileId,
  String sourceFolderId,
  String destinationId,
  String copyId,
});

typedef AcademicDraftFolderCopy = ({
  String courseId,
  String sourceId,
  String? destinationId,
  String copyId,
  String name,
});

class AcademicDraftFolderRepository {
  AcademicDraftFolderRepository(this._client);
  final SupabaseClient _client;

  static const pageSize = 50;
  static const maxBufferedUploadBytes = 5 * 1024 * 1024;
  static const imageExtensions = {
    'image/png': 'png',
    'image/jpeg': 'jpg',
    'image/webp': 'webp',
  };
  static const _bucket = 'academic_drafts';

  Future<List<AcademicDraftFile>> listFiles({
    required String courseId,
    required String folderId,
    required int offset,
    bool archived = false,
    String query = '',
    AcademicDraftSort sort = AcademicDraftSort.recent,
  }) async {
    final filter = query.trim();
    final filtered = filter.isNotEmpty || sort != AcademicDraftSort.recent;
    try {
      final rows = await _client.rpc<List<dynamic>>(
        filtered
            ? 'search_academic_draft_files'
            : archived
            ? 'list_archived_academic_draft_files'
            : 'list_academic_draft_files',
        params: {
          'p_course_id': courseId,
          'p_folder_id': folderId,
          'p_offset': offset,
          'p_limit': pageSize,
          if (filtered) ...{
            'p_query': filter,
            'p_archived': archived,
            'p_sort': sort.name,
          },
        },
      );
      return rows
          .cast<Map<String, dynamic>>()
          .map((json) {
            final row = DbRow(json, context: 'academic_draft_files');
            return (
              id: row.requiredString('id'),
              title: row.requiredString('title'),
              mime: row.optionalString('mime_type'),
            );
          })
          .toList(growable: false);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> uploadFile(AcademicDraftFileUpload upload) async {
    final text = AcademicDraftTextFormat.fromMime(upload.mime) != null;
    final limit = text
        ? AcademicDraftTextFormat.maxBytes
        : maxBufferedUploadBytes;
    if (upload.bytes.isEmpty || upload.bytes.length > limit) {
      throw ValidationException(
        code: 'ACADEMIC-DRAFT-SIZE',
        message: _draftFileSizeError(upload.mime),
      );
    }
    final abort = Completer<void>();
    final timer = Timer(const Duration(seconds: 90), abort.complete);
    try {
      final response = await _client.functions.invoke(
        'academic-draft-upload',
        body: upload.bytes,
        headers: {
          'Content-Type': upload.mime,
          'X-Horus-Upload': Uri.encodeComponent(
            jsonEncode({
              'courseId': upload.courseId,
              'folderId': upload.folderId,
              'fileId': upload.id,
              'title': upload.title,
            }),
          ),
        },
        abortSignal: abort.future,
      );
      final receipt = response.data;
      if (receipt is! Map<String, dynamic> || receipt['id'] != upload.id) {
        throw const FormatException('Unexpected academic draft upload receipt');
      }
    } on FunctionException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        _uploadError(error, mime: upload.mime),
        stackTrace,
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    } finally {
      timer.cancel();
    }
  }

  Future<void> renameFolder({
    required String courseId,
    required AcademicDraftFolder folder,
    required String newName,
  }) => _updateDraft('rename_academic_draft_folder', {
    'p_course_id': courseId,
    'p_folder_id': folder.id,
    'p_expected_name': folder.name,
    'p_name': newName,
  });

  Future<void> renameFile({
    required String courseId,
    required String folderId,
    required AcademicDraftFile file,
    required String newTitle,
  }) => _updateDraft('rename_academic_draft_file', {
    'p_course_id': courseId,
    'p_folder_id': folderId,
    'p_file_id': file.id,
    'p_expected_title': file.title,
    'p_title': newTitle,
  });

  Future<void> moveFolder({
    required String courseId,
    required String folderId,
    required String? expectedParentId,
    required String? destinationId,
  }) => _updateDraft('move_academic_draft_folder', {
    'p_course_id': courseId,
    'p_folder_id': folderId,
    'p_expected_parent_id': expectedParentId,
    'p_destination_id': destinationId,
  });

  Future<void> moveFile({
    required String courseId,
    required String fileId,
    required String expectedFolderId,
    required String destinationId,
  }) => _updateDraft('move_academic_draft_file', {
    'p_course_id': courseId,
    'p_file_id': fileId,
    'p_expected_folder_id': expectedFolderId,
    'p_destination_id': destinationId,
  });

  Future<void> copyFile(AcademicDraftFileCopy copy) async {
    final createdId = await _updateDraft<String>('copy_academic_draft_file', {
      'p_course_id': copy.courseId,
      'p_source_file_id': copy.fileId,
      'p_source_folder_id': copy.sourceFolderId,
      'p_destination_id': copy.destinationId,
      'p_copy_id': copy.copyId,
    });
    if (createdId != copy.copyId) {
      throw AppErrorMapper.map(
        const FormatException('Unexpected academic draft copy receipt'),
      );
    }
  }

  Future<void> copyFolder(AcademicDraftFolderCopy copy) async {
    final createdId = await _updateDraft<String>('copy_academic_draft_folder', {
      'p_course_id': copy.courseId,
      'p_source_id': copy.sourceId,
      'p_destination_id': copy.destinationId,
      'p_copy_id': copy.copyId,
      'p_name': copy.name,
    });
    if (createdId != copy.copyId) {
      throw AppErrorMapper.map(
        const FormatException('Unexpected academic folder copy receipt'),
      );
    }
  }

  Future<void> setFoldersArchived({
    required String courseId,
    required String? parentId,
    required List<String> ids,
    required bool archived,
  }) async {
    await _updateDraft<int>('set_academic_draft_folders_archived', {
      'p_course_id': courseId,
      'p_parent_id': parentId,
      'p_ids': ids,
      'p_archived': archived,
    });
  }

  Future<void> setFilesArchived({
    required String courseId,
    required String folderId,
    required List<String> ids,
    required bool archived,
  }) async {
    await _updateDraft<int>('set_academic_draft_files_archived', {
      'p_course_id': courseId,
      'p_folder_id': folderId,
      'p_ids': ids,
      'p_archived': archived,
    });
  }

  Future<bool> prepareMaterialReplacement({
    required String courseId,
    required String folderId,
    required String previousFileId,
    required String uploadId,
  }) => _updateDraft<bool>('prepare_course_material_replacement', {
    'p_course_id': courseId,
    'p_folder_id': folderId,
    'p_previous_file_id': previousFileId,
    'p_upload_id': uploadId,
  });

  Future<void> deleteMaterialFile({
    required String courseId,
    required String folderId,
    required String fileId,
  }) => _updateDraft<void>('delete_course_material_file', {
    'p_course_id': courseId,
    'p_folder_id': folderId,
    'p_file_id': fileId,
  });

  Future<T> _updateDraft<T>(String rpc, Map<String, dynamic> params) async {
    try {
      return await _client.rpc<T>(rpc, params: params);
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'PT413' &&
          error.message == 'ACADEMIC_DRAFT_FOLDER_COPY_LIMIT') {
        Error.throwWithStackTrace(
          MappedAppException(
            kind: AppErrorKind.validation,
            code: 'ACADEMIC-FOLDER-COPY-LIMIT',
            message: t.course_workspace.draft_folder_copy_limit,
            cause: error,
          ),
          stackTrace,
        );
      }
      final mapped = error.code == 'PT409'
          ? MappedAppException(
              kind: AppErrorKind.conflict,
              code: 'ACADEMIC-DRAFT-CONFLICT',
              message: switch (error.message) {
                'ACADEMIC_DRAFT_MOVE_CYCLE' =>
                  t.course_workspace.draft_move_cycle,
                'ACADEMIC_DRAFT_FOLDER_COPY_INTO_SOURCE' =>
                  t.course_workspace.draft_folder_copy_into_source,
                _ => t.resource_errors.conflict,
              },
              cause: error,
            )
          : AppErrorMapper.map(error);
      Error.throwWithStackTrace(mapped, stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<Uri> previewUrl(String fileId) => _fileUrl(fileId);

  Future<Uint8List> previewPdf(
    String fileId, {
    required http.Client transport,
    required bool Function() isCurrent,
  }) => _previewPdf(
    fileId,
    transport: transport,
    isCurrent: isCurrent,
    isAudienceScoped: false,
  );

  Future<Uint8List> previewMaterialPdf(
    String fileId, {
    required http.Client transport,
    required bool Function() isCurrent,
  }) => _previewPdf(
    fileId,
    transport: transport,
    isCurrent: isCurrent,
    isAudienceScoped: true,
  );

  Future<Uint8List> _previewPdf(
    String fileId, {
    required http.Client transport,
    required bool Function() isCurrent,
    required bool isAudienceScoped,
  }) async {
    final data = await _previewBytes(
      fileId,
      mime: 'application/pdf',
      limit: maxBufferedUploadBytes,
      errorMessage: t.course_workspace.pdf_preview_error,
      transport: transport,
      isCurrent: isCurrent,
      isAudienceScoped: isAudienceScoped,
    );
    if (data.length < 5 ||
        data[0] != 0x25 ||
        data[1] != 0x50 ||
        data[2] != 0x44 ||
        data[3] != 0x46 ||
        data[4] != 0x2d) {
      throw ValidationException(
        code: 'DRAFT-PDF-CONTENT',
        message: t.course_workspace.pdf_preview_error,
      );
    }
    return data;
  }

  Future<({String text, bool truncated})> previewText(
    String fileId, {
    required AcademicDraftTextFormat format,
    required http.Client transport,
    required bool Function() isCurrent,
  }) => _previewText(
    fileId,
    format: format,
    transport: transport,
    isCurrent: isCurrent,
  );

  Future<({String text, bool truncated})> previewMaterialText(
    String fileId, {
    required AcademicDraftTextFormat format,
    required http.Client transport,
    required bool Function() isCurrent,
  }) => _previewText(
    fileId,
    format: format,
    transport: transport,
    isCurrent: isCurrent,
    isAudienceScoped: true,
  );

  Future<({String text, bool truncated})> _previewText(
    String fileId, {
    required AcademicDraftTextFormat format,
    required http.Client transport,
    required bool Function() isCurrent,
    bool isAudienceScoped = false,
  }) async {
    final bytes = await _previewBytes(
      fileId,
      mime: format.mime,
      limit: AcademicDraftTextFormat.maxBytes,
      errorMessage: t.course_workspace.file_action_failed,
      transport: transport,
      isCurrent: isCurrent,
      isAudienceScoped: isAudienceScoped,
    );
    final content = utf8.decode(bytes);
    final preview = content.runes.take(8192).toList(growable: false);
    final text = String.fromCharCodes(preview);
    return (text: text, truncated: text.length < content.length);
  }

  Future<Uint8List> _previewBytes(
    String fileId, {
    required String mime,
    required int limit,
    required String errorMessage,
    required http.Client transport,
    required bool Function() isCurrent,
    bool isAudienceScoped = false,
  }) async {
    try {
      final url = await _fileUrl(fileId, isAudienceScoped: isAudienceScoped);
      if (!isCurrent()) {
        throw SecurityException(
          code: 'DRAFT-PREVIEW-SCOPE',
          message: t.resource_errors.forbidden,
        );
      }
      final storage = Uri.parse(_client.storage.url);
      if (url.origin != storage.origin ||
          url.userInfo.isNotEmpty ||
          !url.path.startsWith('${storage.path}/object/sign/$_bucket/')) {
        throw ValidationException(
          code: 'DRAFT-PREVIEW-ORIGIN',
          message: errorMessage,
        );
      }

      final deadline = Completer<void>();
      final timer = Timer(const Duration(seconds: 30), deadline.complete);
      try {
        final request = http.AbortableRequest(
          'GET',
          url,
          abortTrigger: deadline.future,
        )..followRedirects = false;
        final response = await transport.send(request);
        if (response.statusCode != 200 ||
            response.headers['content-type']?.split(';').first != mime ||
            (response.contentLength ?? 0) > limit) {
          throw ValidationException(
            code: 'DRAFT-PREVIEW-RESPONSE',
            message: errorMessage,
          );
        }
        final bytes = BytesBuilder(copy: false);
        await for (final chunk in response.stream) {
          if (chunk.length > limit - bytes.length || !isCurrent()) {
            throw ValidationException(
              code: 'DRAFT-PREVIEW-RESPONSE',
              message: errorMessage,
            );
          }
          bytes.add(chunk);
        }
        return bytes.takeBytes();
      } finally {
        timer.cancel();
      }
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<Uri> downloadPdfUrl(String fileId) => _downloadUrl(fileId, 'pdf');

  Future<Uri> downloadTextUrl(String fileId, AcademicDraftTextFormat format) =>
      _downloadUrl(fileId, format.extension);

  Future<Uri> downloadImageUrl(String fileId, String mime) {
    final extension = imageExtensions[mime];
    if (extension == null) throw ArgumentError.value(mime, 'mime');
    return _downloadUrl(fileId, extension);
  }

  Future<Uri> _downloadUrl(String fileId, String extension) async {
    final url = await _fileUrl(fileId);
    return url.replace(
      queryParameters: {
        ...url.queryParameters,
        'download': '$fileId.$extension',
      },
    );
  }

  Future<Uri> materialAccessUrl(String fileId, {String? downloadName}) async {
    final url = await _fileUrl(fileId, isAudienceScoped: true);
    return downloadName != null
        ? url.replace(
            queryParameters: {...url.queryParameters, 'download': downloadName},
          )
        : url;
  }

  Future<Uri> _fileUrl(String fileId, {bool isAudienceScoped = false}) async {
    try {
      final blobId = await _client.rpc<String>(
        isAudienceScoped
            ? 'resolve_course_material_blob'
            : 'resolve_academic_draft_file_blob',
        params: {'p_file_id': fileId},
      );
      return Uri.parse(
        await _client.storage.from(_bucket).createSignedUrl(blobId, 60),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  String _draftFileSizeError(String mime) {
    if (AcademicDraftTextFormat.fromMime(mime) != null) {
      return t.course_workspace.draft_text_size_error;
    }
    return mime == 'application/pdf'
        ? t.course_workspace.draft_pdf_size_error
        : t.course_workspace.draft_image_size_error;
  }

  AppException _uploadError(FunctionException error, {required String mime}) {
    final kind = switch (error.status) {
      0 => AppErrorKind.network,
      401 => AppErrorKind.unauthorized,
      403 => AppErrorKind.forbidden,
      409 => AppErrorKind.conflict,
      400 || 413 || 415 || 422 => AppErrorKind.validation,
      429 => AppErrorKind.rateLimited,
      _ => AppErrorKind.server,
    };
    final message = switch (error.status) {
      413 => _draftFileSizeError(mime),
      415 || 422 => switch (mime) {
        'application/pdf' => t.course_workspace.draft_pdf_format_error,
        _ when AcademicDraftTextFormat.fromMime(mime) != null =>
          t.course_workspace.draft_text_format_error,
        _ => t.course_workspace.draft_image_format_error,
      },
      _ => t['resource_errors.${kind.name}'],
    };
    return MappedAppException(
      kind: kind,
      code: 'ACADEMIC-DRAFT-${error.status}',
      message: message,
      cause: error,
    );
  }

  Future<List<AcademicDraftFolder>> list({
    required String courseId,
    required String? parentId,
    required int offset,
    bool archived = false,
    String query = '',
    AcademicDraftSort sort = AcademicDraftSort.title,
  }) async {
    final filter = query.trim();
    final filtered = filter.isNotEmpty || sort != AcademicDraftSort.title;
    try {
      final rows = await _client.rpc<List<dynamic>>(
        filtered
            ? 'search_academic_draft_folders'
            : archived
            ? 'list_archived_academic_draft_folders'
            : 'list_academic_draft_folders',
        params: {
          'p_course_id': courseId,
          'p_parent_id': parentId,
          'p_offset': offset,
          'p_limit': pageSize,
          if (filtered) ...{
            'p_query': filter,
            'p_archived': archived,
            'p_sort': sort.name,
          },
        },
      );
      return rows
          .cast<Map<String, dynamic>>()
          .map((json) {
            final row = DbRow(json, context: 'academic_draft_folders');
            return (
              id: row.requiredString('id'),
              name: row.requiredString('name'),
            );
          })
          .toList(growable: false);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> create({
    required String courseId,
    required String? parentId,
    required String name,
  }) async {
    try {
      await _client.rpc<String>(
        'create_academic_draft_folder',
        params: {
          'p_course_id': courseId,
          'p_parent_id': parentId,
          'p_name': name,
        },
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }
}
