import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'academic_artwork.dart';
import 'package:horus/features/colleges/colleges.dart';

String academicFacultyLocation(String facultyId) => Uri(
  path: '/college-portal',
  queryParameters: {'collegeKey': facultyId},
).toString();
String academicDepartmentsLocation(String facultyId) => Uri(
  path: '/college-departments',
  queryParameters: {'collegeKey': facultyId},
).toString();
String academicProgramsLocation(String facultyId, {String? departmentId}) =>
    Uri(
      path: '/college-portal',
      queryParameters: {
        'collegeKey': facultyId,
        'view': 'programs',
        'departmentKey': ?departmentId,
      },
    ).toString();
String academicEntryLocation(AcademicCatalogEntry entry) => Uri(
  path: entry.kind == AcademicEntryKind.department
      ? '/department-detail'
      : '/college-portal',
  queryParameters: {
    'collegeKey': entry.facultyId,
    if (entry.kind == AcademicEntryKind.department)
      'catalogId': entry.id
    else
      'programKey': entry.id,
  },
).toString();
String academicKindLabel(AcademicEntryKind kind) => switch (kind) {
  AcademicEntryKind.department => t.academic_catalog.department,
  AcademicEntryKind.program => t.academic_catalog.program,
  AcademicEntryKind.specialization => t.academic_catalog.specialization,
  AcademicEntryKind.track => t.academic_catalog.track,
};
IconData academicKindIcon(AcademicEntryKind kind) => switch (kind) {
  AcademicEntryKind.department => Icons.account_tree_outlined,
  AcademicEntryKind.program => Icons.school_outlined,
  AcademicEntryKind.specialization => Icons.auto_awesome_outlined,
  AcademicEntryKind.track => Icons.route_outlined,
};
String academicStatusLabel(String status) =>
    t['academic_catalog.$status'] as String;
String facultyName(StaticCollegeData college) =>
    t.$meta.locale.languageCode == 'ar' ? college.nameAr : college.nameEn;

void academicBack(BuildContext context, String parent) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(parent);
  }
}

class AcademicCatalogHero extends StatelessWidget {
  const AcademicCatalogHero({
    super.key,
    required this.title,
    required this.subtitle,
    required this.facultyId,
    this.entityId,
    this.preview = false,
    this.fallbackIcon,
  });
  final String title;
  final String subtitle;
  final String facultyId;
  final String? entityId;
  final bool preview;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide =
          constraints.maxWidth >= 700 &&
          MediaQuery.textScalerOf(context).scale(16) <= 24;
      final illustration = SizedBox(
        width: wide ? 360 : double.infinity,
        child: AcademicArtwork(
          entityId: entityId ?? facultyId,
          facultyId: facultyId,
          aspectRatio: 16 / 9,
          fallbackIcon: fallbackIcon,
        ),
      );
      final media = preview
          ? InkWell(
              onTap: () => _showArtworkPreview(context),
              borderRadius: BorderRadius.circular(12),
              child: Semantics(button: true, label: title, child: illustration),
            )
          : illustration;
      final identity = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        ],
      );
      return AppCard(
        child: wide
            ? Row(
                children: [
                  Expanded(child: identity),
                  const SizedBox(width: 24),
                  media,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  media,
                  const SizedBox(height: AppSpacing.fieldSpacing),
                  identity,
                ],
              ),
      );
    },
  );

  void _showArtworkPreview(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title)),
                    const CloseButton(),
                  ],
                ),
                const SizedBox(height: 12),
                AcademicArtwork(
                  entityId: entityId ?? facultyId,
                  facultyId: facultyId,
                  aspectRatio: 4 / 3,
                  fallbackIcon: fallbackIcon,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AcademicEntryRow extends StatelessWidget {
  const AcademicEntryRow({super.key, required this.entry});
  final AcademicCatalogEntry entry;

  @override
  Widget build(BuildContext context) => AcademicEntityCard(
    key: ValueKey('academic-${entry.id}'),
    entityId: entry.id,
    facultyId: entry.facultyId,
    title: entry.name(t.$meta.locale.languageCode == 'ar'),
    subtitle: academicKindLabel(entry.kind),
    fallbackIcon: academicKindIcon(entry.kind),

    onTap: () => context.push(academicEntryLocation(entry)),
  );
}

class AcademicEntityCard extends StatelessWidget {
  const AcademicEntityCard({
    super.key,
    required this.entityId,
    required this.facultyId,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.status,
    this.fallbackIcon = Icons.account_tree_outlined,
  });

  final String entityId;
  final String facultyId;
  final String title;
  final String subtitle;
  final String? status;
  final IconData fallbackIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 24;
    final separateLabels = largeText || status != null;
    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      color: AppColors.white,
      fontWeight: FontWeight.w600,
    );
    final labels = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: separateLabels ? theme.textTheme.titleSmall : titleStyle,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: separateLabels
              ? theme.textTheme.bodySmall
              : theme.textTheme.bodySmall?.copyWith(color: AppColors.white),
        ),
        if (status != null) ...[
          const SizedBox(height: 4),
          Text(status!, style: theme.textTheme.bodySmall),
        ],
      ],
    );
    return AppCard(
      variant: AppCardVariant.academic,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Semantics(
        button: true,
        label: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AcademicArtwork(
                    entityId: entityId,
                    facultyId: facultyId,
                    aspectRatio: 1,
                    caption: false,
                    fallbackIcon: fallbackIcon,
                  ),
                  if (!separateLabels)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.navy950.withValues(alpha: .88),
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(12),
                          ),
                        ),
                        child: labels,
                      ),
                    ),
                ],
              ),
            ),
            if (separateLabels)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: labels,
              ),
          ],
        ),
      ),
    );
  }
}

class AcademicCardSliver extends StatelessWidget {
  const AcademicCardSliver({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.crossAxisExtent;
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final minimumWidth = scale > 1.4 ? 360.0 : 260.0;
      final columns = ((width + 16) / (minimumWidth + 16)).floor().clamp(1, 4);
      return SliverList.separated(
        itemCount: (itemCount / columns).ceil(),
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.fieldSpacing),
        itemBuilder: (context, row) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) const SizedBox(width: AppSpacing.gridSpacing),
                Expanded(
                  child: row * columns + column < itemCount
                      ? itemBuilder(context, row * columns + column)
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class AcademicCatalogNotice extends StatelessWidget {
  const AcademicCatalogNotice({super.key, this.note});
  final String? note;
  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, color: AppColors.gold500),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            note == null
                ? t.academic_catalog.local_notice
                : t['academic_catalog.notes.$note'] as String,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    ),
  );
}

/// One presentation of educational material for existing academic detail pages.
class AcademicEducationalSection extends StatelessWidget {
  const AcademicEducationalSection({super.key, required this.content});
  final AcademicEducationalContent content;

  @override
  Widget build(BuildContext context) {
    final copy = content.text(t.$meta.locale.languageCode == 'ar');
    final sections = [
      (t.academic_catalog.knowledge_areas, copy.knowledgeAreas),
      (t.academic_catalog.practical_skills, copy.skills),
      (t.academic_catalog.learning_activities, copy.activities),
      (t.academic_catalog.career_directions, copy.careerDirections),
    ].where((section) => section.$2.isNotEmpty).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Text(
            copy.introduction,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns =
                constraints.maxWidth >= 680 &&
                    MediaQuery.textScalerOf(context).scale(16) <= 24
                ? 2
                : 1;
            final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final section in sections)
                  SizedBox(
                    width: width,
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            section.$1,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          for (final item in section.$2)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(item),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          t.academic_catalog.educational_note,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
