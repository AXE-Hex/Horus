import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/features/academic/data/repositories/academic_draft_folder_repository.dart';

typedef AcademicDraftFolderPage = ({
  String courseId,
  String? parentId,
  int offset,
  bool archived,
  String query,
  AcademicDraftSort sort,
  AuthenticatedUiScope scope,
});

final academicDraftFoldersProvider = FutureProvider.autoDispose
    .family<List<AcademicDraftFolder>, AcademicDraftFolderPage>((ref, page) {
      if (ref.watch(authenticatedUiScopeProvider) != page.scope ||
          !ref
              .watch(authControllerProvider)
              .hasPermission(RolePermission.uploadMaterials)) {
        return const [];
      }
      return ref
          .watch(academicDraftFolderRepositoryProvider)
          .list(
            courseId: page.courseId,
            parentId: page.parentId,
            offset: page.offset,
            archived: page.archived,
            query: page.query,
            sort: page.sort,
          );
    }, retry: (attempt, error) => null);
