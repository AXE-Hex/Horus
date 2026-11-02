import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';

abstract final class PostMapper {
  static PostModel fromJson(Map<String, dynamic> json) {
    final row = DbRow(json, context: 'posts');
    final profile = row.optionalRow('profiles');
    final college = row.optionalRow('colleges');
    final department = row.optionalRow('departments');

    const UserRole? parsedRole = null;
    final likes = row.rowsOrEmpty('post_likes');

    return PostModel(
      id: row.requiredString('id'),
      authorId: row.requiredString('author_id'),
      collegeId: row.optionalString('college_id'),
      departmentId: row.optionalString('department_id'),
      content: row.requiredString('content'),
      mediaUrls: row.stringsOrEmpty('media_urls'),
      linkUrl: row.optionalString('link_url'),
      type: row.enumValue('type', PostType.values, PostType.text),
      createdAt: row.requiredDateTime('created_at'),
      updatedAt: row.requiredDateTime('updated_at'),
      likesCount: row.intOr('likes_count', 0),
      commentsCount: row.intOr('comments_count', 0),
      isLiked: likes.isNotEmpty,
      authorName: profile?.optionalString('full_name'),
      authorAvatarUrl: profile?.optionalString('avatar_url'),
      authorRole: parsedRole,
      collegeNameEn: college?.optionalString('name_en'),
      collegeNameAr: college?.optionalString('name_ar'),
      departmentNameEn: department?.optionalString('name_en'),
      departmentNameAr: department?.optionalString('name_ar'),
    );
  }
}

abstract final class CommentMapper {
  static CommentModel fromJson(Map<String, dynamic> json) {
    final row = DbRow(json, context: 'post_comments');
    final profile = row.optionalRow('profiles');

    const UserRole? parsedRole = null;

    return CommentModel(
      id: row.requiredString('id'),
      postId: row.requiredString('post_id'),
      authorId: row.requiredString('author_id'),
      content: row.requiredString('content'),
      parentId: row.optionalString('parent_id'),
      createdAt: row.requiredDateTime('created_at'),
      updatedAt: row.requiredDateTime('updated_at'),
      authorName: profile?.optionalString('full_name'),
      authorAvatarUrl: profile?.optionalString('avatar_url'),
      authorRole: parsedRole,
    );
  }
}
