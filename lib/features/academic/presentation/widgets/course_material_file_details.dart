import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/features/academic/data/repositories/course_material_audience_repository.dart';
import 'package:horus/features/academic/domain/course_material_audience.dart';
import 'package:horus/features/academic/presentation/course_file_size_format.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:intl/intl.dart' show DateFormat;

typedef _DetailsRequest = ({
  String courseId,
  String folderId,
  String fileId,
  AuthenticatedUiScope scope,
});

final _fileDetails = FutureProvider.autoDispose
    .family<CourseMaterialFileDetails?, _DetailsRequest>((ref, request) async {
      if (!ref.watch(authControllerProvider.select((actor) => actor.isReady)) ||
          ref.watch(authenticatedUiScopeProvider) != request.scope) {
        return null;
      }
      final details = await ref
          .watch(courseMaterialAudienceRepositoryProvider)
          .getFileDetails(
            courseId: request.courseId,
            folderId: request.folderId,
            fileId: request.fileId,
          );
      return ref.mounted &&
              ref.read(authenticatedUiScopeProvider) == request.scope
          ? details
          : null;
    }, retry: (_, _) => null);

class CourseMaterialFileDetailsScreen extends ConsumerWidget {
  const CourseMaterialFileDetailsScreen({
    super.key,
    required this.courseId,
    required this.folderId,
    required this.fileId,
    required this.scope,
  });

  final String courseId;
  final String folderId;
  final String fileId;
  final AuthenticatedUiScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = t.course_workspace;
    final request = _fileDetails((
      courseId: courseId,
      folderId: folderId,
      fileId: fileId,
      scope: scope,
    ));
    final allowed =
        ref.watch(authenticatedUiScopeProvider) == scope &&
        ref.watch(authControllerProvider.select((actor) => actor.isReady));
    final denied = HorusEmptyState(
      icon: Icons.lock_outline,
      title: t.resource_errors.forbidden,
    );
    return HorusPageScaffold(
      maxContentWidth: AppLayout.readingWidth,
      appBar: AppBar(title: Text(labels.material_file_details)),
      body: allowed
          ? ref
                .watch(request)
                .when(
                  skipLoadingOnRefresh: false,
                  loading: () => const HorusLoadingState(),
                  error: (_, _) => HorusErrorState(
                    message: labels.file_action_failed,
                    onRetry: () => ref.invalidate(request),
                  ),
                  data: (details) => details == null
                      ? denied
                      : _FileDetailsList(details: details),
                )
          : denied,
    );
  }
}

class _FileDetailsList extends StatelessWidget {
  const _FileDetailsList({required this.details});

  final CourseMaterialFileDetails details;

  @override
  Widget build(BuildContext context) {
    final labels = t.course_workspace;
    final size = formatCourseFileSize(details.byteCount);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateAndTime = DateFormat.yMMMd(locale).add_jm();
    final fields = [
      (labels.material_file_type, details.mime),
      if (size != null) (labels.material_file_size, size),
      (
        labels.material_file_available,
        dateAndTime.format(details.availableAt.toLocal()),
      ),
      (
        labels.material_file_modified,
        dateAndTime.format(details.modifiedAt.toLocal()),
      ),
      (
        labels.material_audience,
        switch (details.audience) {
          CourseMaterialAudience.course => labels.material_audience_course,
          CourseMaterialAudience.section => labels.material_file_scope_section,
          CourseMaterialAudience.group => labels.material_file_scope_group,
          CourseMaterialAudience.student => labels.material_file_scope_student,
          null => labels.material_file_scope_private,
        },
      ),
    ];
    return ListView(
      children: [
        Semantics(
          header: true,
          child: Text(
            details.title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final (label, value) in fields)
          ListTile(title: Text(label), subtitle: Text(value)),
      ],
    );
  }
}
