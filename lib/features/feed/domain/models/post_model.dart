import 'package:horus/core/auth/role_types.dart';

enum PostType { text, image, video, link, announcement }

class PostModel {
  final String id;
  final String authorId;
  final String? collegeId;
  final String? departmentId;
  final String content;
  final List<String> mediaUrls;
  final String? linkUrl;
  final PostType type;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;

  final String? authorName;
  final String? authorAvatarUrl;
  final UserRole? authorRole;

  final String? collegeNameEn;
  final String? collegeNameAr;

  final String? departmentNameEn;
  final String? departmentNameAr;

  PostModel({
    required this.id,
    required this.authorId,
    this.collegeId,
    this.departmentId,
    required this.content,
    required this.mediaUrls,
    this.linkUrl,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
    required this.likesCount,
    required this.commentsCount,
    this.isLiked = false,
    this.authorName,
    this.authorAvatarUrl,
    this.authorRole,
    this.collegeNameEn,
    this.collegeNameAr,
    this.departmentNameEn,
    this.departmentNameAr,
  });
}

class CommentModel {
  final String id;
  final String postId;
  final String authorId;
  final String content;
  final String? parentId;
  final DateTime createdAt;
  final DateTime updatedAt;

  final String? authorName;
  final String? authorAvatarUrl;
  final UserRole? authorRole;

  CommentModel({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.content,
    this.parentId,
    required this.createdAt,
    required this.updatedAt,
    this.authorName,
    this.authorAvatarUrl,
    this.authorRole,
  });
}
