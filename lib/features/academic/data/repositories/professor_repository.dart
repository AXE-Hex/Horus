import 'package:horus/core/i18n/strings.g.dart';
import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, PostgrestException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/core/data/base_repository.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/features/shared/data/repositories/shared_repository.dart';
import 'package:horus/features/profiles/data/repositories/profile_directory_repository.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/error/app_error_mapper.dart';

final professorRepositoryProvider = Provider<ProfessorRepository>((ref) {
  return ProfessorRepository(ref.watch(supabaseClientProvider));
});

class ProfessorRepository extends BaseRepository {
  ProfessorRepository(super.client);

  Future<Map<String, dynamic>> getProfessorDetails(String professorId) async {
    final result = await client
        .from('professor_details')
        .select(
          '*, profiles(id, full_name, full_name_ar, avatar_url, college_id, department_id, created_at, updated_at)',
        )
        .eq('id', professorId)
        .single();
    return Map<String, dynamic>.from(result);
  }

  Future<List<Map<String, dynamic>>> getAllProfessors() async {
    final result = await client
        .from('professor_details')
        .select('*, profiles(full_name, full_name_ar, avatar_url)')
        .order('created_at');
    return List<Map<String, dynamic>>.from(result);
  }

  Future<ProfessorProfile?> getFullProfessorProfile(String professorId) async {
    try {
      final profileResponse = await client
          .from('profiles')
          .select(
            'id, full_name, full_name_ar, avatar_url, college_id, department_id, created_at, updated_at',
          )
          .eq('id', professorId)
          .maybeSingle();

      if (profileResponse == null) return null;

      // Keep public identity independent of optional details. The current
      // details policy may deny its nested profile read; do not broaden grants
      // or let that denial hide all otherwise authorized campus data.
      Map<String, dynamic>? pDetails;
      try {
        final detailsRows = await client
            .from('professor_details')
            .select(
              'id,office_symbol,general_rating,curriculum_rating,total_ratings',
            )
            .eq('id', professorId)
            .limit(1);
        pDetails = detailsRows.firstOrNull;
      } on PostgrestException catch (error) {
        if (error.code != '42501') rethrow;
      }
      final directory = await ProfileDirectoryRepository(
        client,
      ).watchProfiles(profileId: professorId, limit: 1);
      final departmentId = profileResponse['department_id'] as String?;
      final department = departmentId == null
          ? null
          : await client
                .from('departments')
                .select('name_en,name_ar')
                .eq('id', departmentId)
                .maybeSingle();
      final deptName = department?['name_en'] ?? '';

      final officeSym = pDetails != null ? pDetails['office_symbol'] : '';
      final genRating = pDetails != null
          ? (pDetails['general_rating'] as num?)?.toDouble() ?? 0.0
          : 0.0;
      final curRating = pDetails != null
          ? (pDetails['curriculum_rating'] as num?)?.toDouble() ?? 0.0
          : 0.0;

      final tas = await listTeachingAssignments(professorId);

      final groupsResponse = await client
          .from('student_groups')
          .select('id,name,description,group_members(count)')
          .eq('professor_id', professorId)
          .eq('is_active', true)
          .limit(100);

      final groups = (groupsResponse as List).map((g) {
        return StudentGroup(
          id: g['id'].toString(),
          name: g['name'],
          description: g['description'] ?? '',
          studentCount: (g['group_members'] as List).isEmpty
              ? 0
              : (g['group_members'][0]['count'] as num).toInt(),
          isJoined: false,
        );
      }).toList();

      final announcementsResponse = await client
          .from('announcements')
          .select('id,title,content,priority,created_at')
          .eq('author_id', professorId)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false)
          .limit(5);

      final announcements = (announcementsResponse as List).map((a) {
        return ProfessorAnnouncement(
          id: a['id'].toString(),
          title: a['title'],
          content: a['content'],
          date: DateTime.parse(a['created_at']),
          isUrgent: a['priority'] == 'urgent',
        );
      }).toList();

      final filesResponse = await client
          .from('shared_files')
          .select(
            'id,uploader_id,title,title_ar,file_path,file_type,file_size,download_count,is_public,created_at,course_id,deleted_at',
          )
          .eq('uploader_id', professorId)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false)
          .limit(5);

      final files = (filesResponse as List)
          .map(
            (row) => SharedFileRecord.fromJson(Map<String, dynamic>.from(row)),
          )
          .toList();

      final ohResponse = await client
          .from('office_hours')
          .select('id,day,start_time,end_time,location,is_walk_in')
          .eq('professor_id', professorId);

      final officeHours = (ohResponse as List).map((o) {
        return OfficeHour(
          id: o['id'].toString(),
          dayOfWeek: o['day'].toString(),
          timeRange: '${o['start_time']} - ${o['end_time']}',
          location: o['location'],
          isWalkIn: o['is_walk_in'],
        );
      }).toList();

      return ProfessorProfile(
        id: profileResponse['id'],
        name: profileResponse['full_name'],
        avatarUrl: profileResponse['avatar_url'] as String?,
        role: '',
        roles: directory.firstOrNull?.roles ?? const [],
        department: deptName,
        generalRating: genRating,
        totalRatings: (pDetails?['total_ratings'] as num?)?.toInt() ?? 0,
        curriculumRating: curRating,
        email: '',
        officeSymbol: officeSym ?? '',
        bio: profileResponse['bio'] ?? '',
        teachingAssistants: tas,
        groups: groups,
        announcements: announcements,
        sharedFiles: files,
        officeHours: officeHours,
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> getOfficeHours(String professorId) =>
      fetchWhere('office_hours', 'professor_id', professorId, orderBy: 'day');

  Future<Map<String, dynamic>> addOfficeHour(Map<String, dynamic> data) =>
      insert('office_hours', data);

  Future<void> removeOfficeHour(String id) => hardDelete('office_hours', id);

  Future<List<TeachingAssistant>> listTeachingAssignments(
    String professorId, {
    String? courseId,
  }) async {
    try {
      var request = client
          .from('teaching_assistants')
          .select(
            'id, course_id, ta_role, profiles!teaching_assistants_profile_id_fkey!inner(id, full_name)',
          )
          .eq('professor_id', professorId)
          .eq('is_active', true);
      if (courseId != null) request = request.eq('course_id', courseId);

      final rows = await request;
      return List.unmodifiable(
        rows.map((row) {
          final profile = row['profiles'];
          return TeachingAssistant(
            id: row['id'].toString(),
            profileId: profile['id'] as String?,
            courseId: row['course_id'] as String?,
            name: profile['full_name'],
            email: '',
            role: row['ta_role'] ?? 'TA',
          );
        }),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<TeachingAssistant>> getAvailableTAs({
    required String collegeId,
  }) async {
    final result = await client
        .from('profile_directory')
        .select('id, full_name, role_codes')
        .eq('college_id', collegeId)
        .contains('role_codes', ['teaching_assistant']);

    return (result as List).map((row) {
      return TeachingAssistant(
        id: row['id'] as String,
        name: row['full_name'] as String? ?? t.resource_errors.unknown_name,
        email: '',
        role: 'teaching_assistant',
      );
    }).toList();
  }

  Future<void> addTA({
    required String courseId,
    required String assistantId,
  }) async {
    await client.rpc<String>(
      'ensure_course_teaching_assistant',
      params: {'p_course_id': courseId, 'p_assistant_id': assistantId},
    );
  }

  Future<void> removeTA(String id) =>
      update('teaching_assistants', id, {'is_active': false});

  Future<List<Map<String, dynamic>>> getGroups(String professorId) =>
      fetchWhere(
        'student_groups',
        'professor_id',
        professorId,
        orderBy: 'name',
      );

  Future<Map<String, dynamic>> createGroup(Map<String, dynamic> data) =>
      insert('student_groups', data);

  Future<List<Map<String, dynamic>>> getGroupMembers(String groupId) async {
    final result = await client
        .from('group_members')
        .select('*, profiles:student_id(full_name)')
        .eq('group_id', groupId)
        .order('joined_at');
    return List<Map<String, dynamic>>.from(result);
  }

  Future<void> joinGroup(String groupId, String studentId) =>
      insert('group_members', {'group_id': groupId, 'student_id': studentId});

  Future<void> leaveGroup(String groupId, String studentId) async {
    await client
        .from('group_members')
        .delete()
        .eq('group_id', groupId)
        .eq('student_id', studentId);
  }

  Future<SharedFileRecord> uploadSharedFile({
    required String professorId,
    required String courseId,
    required String title,
    required Uint8List bytes,
    required String fileName,
  }) async {
    bool ownsUpload() => client.auth.currentUser?.id == professorId;
    void requireUploadOwner() {
      if (!ownsUpload()) {
        throw SecurityException(
          code: 'COURSE-FILE-OWNER',
          message: t.resource_errors.forbidden,
        );
      }
    }

    if (!ownsUpload() ||
        title.trim().isEmpty ||
        bytes.isEmpty ||
        bytes.length > SharedFileUpload.maxCourseFileBytes) {
      throw ArgumentError('Invalid file upload.');
    }
    final format = SharedFileUpload.courseFileFormat(fileName);
    if (format == null) throw ArgumentError('Unsupported file type.');
    final id = const Uuid().v4();
    final path = SharedFileUpload.buildCourseFilePath(
      courseId: courseId,
      uploaderId: professorId,
      fileId: id,
      fileName: fileName,
    );
    final bucket = client.storage.from('course_files');
    await bucket.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: format.mimeType),
    );
    requireUploadOwner();
    try {
      final saved = await SharedRepository(client).uploadSharedFile(
        SharedFileUpload(
          id: id,
          uploaderId: professorId,
          courseId: courseId,
          title: title.trim(),
          path: path,
          fileType: format.type,
          fileSizeBytes: bytes.length,
        ),
      );
      requireUploadOwner();
      return saved;
    } catch (metadataError) {
      // Unknown responses and uniqueness conflicts can coexist with persisted
      // metadata. Preserve the object unless this INSERT was definitely rejected.
      const rejectedInsertCodes = {
        '42501', // Insufficient privilege, including RLS rejection.
        '23502', // Not-null constraint.
        '23503', // Foreign-key constraint.
        '23514', // Check constraint.
        '22P02', // Invalid input representation.
        '22001', // String truncation.
      };
      if (metadataError is! PostgrestException ||
          !rejectedInsertCodes.contains(metadataError.code) ||
          !ownsUpload()) {
        rethrow;
      }
      try {
        // The rejected INSERT did not persist metadata for this object.
        await bucket.remove([path]);
      } catch (cleanupError) {
        throw SystemException(
          code: 'COURSE-FILE-CLEANUP',
          message: t.resource_errors.upload_failed,
          cause: (metadata: metadataError, cleanup: cleanupError),
        );
      }
      rethrow;
    }
  }

  Future<void> addMemberToGroup(String groupId, String studentId) async {
    await client.from('group_members').insert({
      'group_id': groupId,
      'student_id': studentId,
    });
  }

  Future<void> updateProfessorDetail(
    String id,
    Map<String, dynamic> data,
  ) async {
    await client.from('professor_details').update(data).eq('id', id);
  }
}
