import 'package:horus/features/feed/data/models/post_mapper.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:horus/core/config/supabase_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

final postRepositoryProvider = Provider((ref) {
  return PostRepository(ref.watch(supabaseClientProvider));
});

String postMediaObjectPath({
  required String userId,
  required DateTime timestamp,
  required String extension,
  String? uniqueSuffix,
}) {
  final normalizedExtension = extension.toLowerCase();
  final suffix = normalizedExtension.isEmpty
      ? ''
      : normalizedExtension.startsWith('.')
      ? normalizedExtension
      : '.$normalizedExtension';
  final uniquePart = uniqueSuffix == null || uniqueSuffix.isEmpty
      ? ''
      : '-$uniqueSuffix';
  return '$userId/${timestamp.millisecondsSinceEpoch}$uniquePart$suffix';
}

class PostRepository {
  final SupabaseClient _supabase;
  SupabaseClient get supabase => _supabase;

  PostRepository(this._supabase);

  Future<List<PostModel>> getFeed({int limit = 20, int offset = 0}) =>
      _getFeed(limit: limit, offset: offset, announcementsOnly: false);

  Future<List<PostModel>> getAnnouncements({int limit = 20, int offset = 0}) =>
      _getFeed(limit: limit, offset: offset, announcementsOnly: true);

  Future<List<PostModel>> _getFeed({
    required int limit,
    required int offset,
    required bool announcementsOnly,
  }) async {
    final userId = _supabase.auth.currentUser?.id;

    var query = _supabase.from('posts').select('''
          *,
          profiles!posts_author_id_fkey(full_name, avatar_url),
          colleges(name_en, name_ar),
          departments(name_en, name_ar),
          post_likes(user_id)
        ''');

    if (announcementsOnly) query = query.eq('type', 'announcement');

    final response = await query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(offset, offset + limit - 1);

    final posts = (response as List<dynamic>).map((e) async {
      final map = Map<String, dynamic>.from(e as Map);

      if (userId != null && map['post_likes'] != null) {
        final likes = map['post_likes'] as List;
        map['post_likes'] = likes.where((l) => l['user_id'] == userId).toList();
      }
      return _withSignedMedia(map);
    });
    return Future.wait(posts);
  }

  Future<void> likePost(String postId) async {
    final userId = _supabase.auth.currentUser!.id;
    await _supabase.from('post_likes').insert({
      'post_id': postId,
      'user_id': userId,
    });
  }

  Future<void> unlikePost(String postId) async {
    final userId = _supabase.auth.currentUser!.id;
    await _supabase.from('post_likes').delete().match({
      'post_id': postId,
      'user_id': userId,
    });
  }

  Future<List<CommentModel>> getComments(
    String postId, {
    int offset = 0,
    int limit = 50,
  }) async {
    if (offset < 0 || limit < 1 || limit > 100) {
      throw ArgumentError('Comment pagination is out of range.');
    }
    final response = await _supabase
        .from('post_comments')
        .select('*, profiles(full_name, avatar_url)')
        .eq('post_id', postId)
        .order('created_at', ascending: true)
        .order('id')
        .range(offset, offset + limit - 1);

    return (response as List<dynamic>)
        .map((e) => CommentMapper.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CommentModel> addComment(
    String postId,
    String content, {
    String? parentId,
  }) async {
    final userId = _supabase.auth.currentUser!.id;
    final response = await _supabase
        .from('post_comments')
        .insert({
          'post_id': postId,
          'author_id': userId,
          'content': content,
          'parent_id': parentId,
        })
        .select('*, profiles(full_name, avatar_url)')
        .single();

    return CommentMapper.fromJson(response);
  }

  Future<void> deleteComment(String commentId) async {
    await _supabase.from('post_comments').delete().eq('id', commentId);
  }

  Future<void> deletePost(String postId) async {
    await _supabase.from('posts').delete().eq('id', postId);
  }

  Future<PostModel> updatePost(
    String postId, {
    String? content,
    List<String>? mediaUrls,
  }) async {
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (content != null) updates['content'] = content;
    if (mediaUrls != null) updates['media_urls'] = mediaUrls;

    final response = await _supabase
        .from('posts')
        .update(updates)
        .eq('id', postId)
        .select('''
          *,
          profiles!posts_author_id_fkey(full_name, avatar_url),
          colleges(name_en, name_ar),
          departments(name_en, name_ar)
        ''')
        .single();

    return _withSignedMedia(Map<String, dynamic>.from(response));
  }

  Future<String?> uploadMedia(File file) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Authentication is required to upload post media.');
    }
    final ext = p.extension(file.path).toLowerCase();
    final path = postMediaObjectPath(
      userId: userId,
      timestamp: DateTime.now(),
      extension: ext,
      uniqueSuffix: const Uuid().v4(),
    );

    await _supabase.storage.from('post_media').upload(path, file);

    return path;
  }

  Future<void> deleteUploadedMedia(Iterable<String> paths) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Authentication is required to remove post media.');
    }
    final ownedPaths = paths
        .where((path) => path.startsWith('$userId/'))
        .toSet()
        .toList(growable: false);
    if (ownedPaths.isNotEmpty) {
      await _supabase.storage.from('post_media').remove(ownedPaths);
    }
  }

  Future<String> uploadMediaBytes(
    Uint8List bytes, {
    required String fileName,
    String? contentType,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Authentication is required to upload post media.');
    }
    final extension = p.extension(fileName).toLowerCase();
    final inferredContentType = switch (extension) {
      '.jpg' || '.jpeg' => 'image/jpeg',
      '.png' => 'image/png',
      '.webp' => 'image/webp',
      '.gif' => 'image/gif',
      '.mp4' || '.m4v' => 'video/mp4',
      '.webm' => 'video/webm',
      '.mov' => 'video/quicktime',
      _ => null,
    };
    const supportedContentTypes = {
      'image/jpeg',
      'image/png',
      'image/webp',
      'image/gif',
      'video/mp4',
      'video/webm',
      'video/quicktime',
    };
    final resolvedContentType =
        inferredContentType ??
        (supportedContentTypes.contains(contentType) ? contentType : null);
    if (resolvedContentType == null) {
      throw UnsupportedError('The selected post media format is unsupported.');
    }
    final path = postMediaObjectPath(
      userId: userId,
      timestamp: DateTime.now(),
      extension: inferredContentType != null
          ? extension
          : switch (resolvedContentType) {
              'image/jpeg' => '.jpg',
              'image/png' => '.png',
              'image/webp' => '.webp',
              'image/gif' => '.gif',
              'video/mp4' => '.mp4',
              'video/webm' => '.webm',
              'video/quicktime' => '.mov',
              _ => throw StateError('Unsupported post media type.'),
            },
      uniqueSuffix: const Uuid().v4(),
    );
    await _supabase.storage
        .from('post_media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: resolvedContentType),
        );
    return path;
  }

  Future<PostModel> createPost({
    required String content,
    String? collegeId,
    String? departmentId,
    List<String> mediaUrls = const [],
    String? linkUrl,
    PostType type = PostType.text,
  }) async {
    final userId = _supabase.auth.currentUser!.id;

    final response = await _supabase
        .from('posts')
        .insert({
          'author_id': userId,
          'college_id': collegeId,
          'department_id': departmentId,
          'content': content,
          'media_urls': mediaUrls,
          'link_url': linkUrl,
          'type': type.name,
        })
        .select('''
          *,
          profiles!posts_author_id_fkey(full_name, avatar_url),
          colleges(name_en, name_ar),
          departments(name_en, name_ar)
        ''')
        .single();

    // The insert is committed independently of the signed URL read.
    // A signing denial must not turn a successful write into a failed post.
    return _withSignedMedia(
      Map<String, dynamic>.from(response),
      allowUnavailableMedia: true,
    );
  }

  Future<PostModel> _withSignedMedia(
    Map<String, dynamic> row, {
    bool allowUnavailableMedia = false,
  }) async {
    final storedPaths = row['media_urls'] as List<dynamic>? ?? const [];
    final signedUrls = <String>[];
    for (final value in storedPaths) {
      final path = _postMediaPath(value.toString());
      if (path == null) {
        signedUrls.add(value.toString());
      } else {
        try {
          signedUrls.add(
            await _supabase.storage
                .from('post_media')
                .createSignedUrl(path, 3600),
          );
        } on StorageException {
          if (!allowUnavailableMedia) rethrow;
          // Keep the committed post and never expose its private object path.
          // A subsequent authorized refresh can resolve the attachment.
        }
      }
    }
    row['media_urls'] = signedUrls;
    return PostMapper.fromJson(row);
  }

  String? _postMediaPath(String value) {
    const publicPath = '/storage/v1/object/public/post_media/';
    final index = value.indexOf(publicPath);
    if (index >= 0) return value.substring(index + publicPath.length);
    final uri = Uri.tryParse(value);
    if (uri != null && uri.hasScheme) return null;
    return value;
  }
}
