import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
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
    final pdf = upload.mime == 'application/pdf';
    if (upload.bytes.isEmpty || upload.bytes.length > maxBufferedUploadBytes) {
      throw ValidationException(
        code: 'ACADEMIC-DRAFT-SIZE',
        message: pdf
            ? t.course_workspace.draft_pdf_size_error
            : t.course_workspace.draft_image_size_error,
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
      Error.throwWithStackTrace(_uploadError(error, pdf: pdf), stackTrace);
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
  }) async {
    try {
      final url = await _fileUrl(fileId);
      if (!isCurrent()) {
        throw SecurityException(
          code: 'DRAFT-PDF-SCOPE',
          message: t.resource_errors.forbidden,
        );
      }
      final storage = Uri.parse(_client.storage.url);
      if (url.origin != storage.origin ||
          url.userInfo.isNotEmpty ||
          !url.path.startsWith('${storage.path}/object/sign/$_bucket/')) {
        throw ValidationException(
          code: 'DRAFT-PDF-ORIGIN',
          message: t.course_workspace.pdf_preview_error,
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
            response.headers['content-type']?.split(';').first !=
                'application/pdf' ||
            (response.contentLength ?? 0) > maxBufferedUploadBytes) {
          throw ValidationException(
            code: 'DRAFT-PDF-RESPONSE',
            message: t.course_workspace.pdf_preview_error,
          );
        }
        final bytes = BytesBuilder(copy: false);
        await for (final chunk in response.stream) {
          if (chunk.length > maxBufferedUploadBytes - bytes.length ||
              !isCurrent()) {
            throw ValidationException(
              code: 'DRAFT-PDF-RESPONSE',
              message: t.course_workspace.pdf_preview_error,
            );
          }
          bytes.add(chunk);
        }
        final data = bytes.takeBytes();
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
      } finally {
        timer.cancel();
      }
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<Uri> downloadPdfUrl(String fileId) async {
    final url = await _fileUrl(fileId);
    return url.replace(
      queryParameters: {...url.queryParameters, 'download': '$fileId.pdf'},
    );
  }

  Future<Uri> _fileUrl(String fileId) async {
    try {
      final blobId = await _client.rpc<String>(
        'resolve_academic_draft_file_blob',
        params: {'p_file_id': fileId},
      );
      return Uri.parse(
        await _client.storage.from(_bucket).createSignedUrl(blobId, 60),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  AppException _uploadError(FunctionException error, {required bool pdf}) {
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
      413 =>
        pdf
            ? t.course_workspace.draft_pdf_size_error
            : t.course_workspace.draft_image_size_error,
      415 || 422 =>
        pdf
            ? t.course_workspace.draft_pdf_format_error
            : t.course_workspace.draft_image_format_error,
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
