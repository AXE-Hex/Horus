import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/route_arguments.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_text_field.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/features/colleges/colleges.dart';
import 'academic_catalog_widgets.dart';

class AcademicDepartmentsScreen extends StatelessWidget {
  const AcademicDepartmentsScreen({super.key, required this.college});
  final StaticCollegeData college;
  @override
  Widget build(BuildContext context) =>
      _AcademicDirectory(college: college, departments: true);
}

class AcademicProgramsScreen extends StatelessWidget {
  const AcademicProgramsScreen({
    super.key,
    required this.college,
    this.departmentId,
  });
  final StaticCollegeData college;
  final String? departmentId;
  @override
  Widget build(BuildContext context) =>
      _AcademicDirectory(college: college, departmentId: departmentId);
}

class _AcademicDirectory extends ConsumerStatefulWidget {
  const _AcademicDirectory({
    required this.college,
    this.departments = false,
    this.departmentId,
  });
  final StaticCollegeData college;
  final bool departments;
  final String? departmentId;
  @override
  ConsumerState<_AcademicDirectory> createState() => _AcademicDirectoryState();
}

class _AcademicDirectoryState extends ConsumerState<_AcademicDirectory> {
  final _search = TextEditingController();
  AcademicEntryKind? _kind;
  @override
  void didUpdateWidget(covariant _AcademicDirectory oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.college.id != widget.college.id ||
        oldWidget.departmentId != widget.departmentId ||
        oldWidget.departments != widget.departments) {
      _search.clear();
      _kind = null;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final college = widget.college;
    final resource = ref.watch(academicCatalogProvider);
    final candidate = resource.asData?.value.entry(
      widget.departmentId,
      facultyId: college.id,
    );
    final parentDepartment = candidate?.kind == AcademicEntryKind.department
        ? candidate
        : null;
    final title = widget.departments
        ? t.academic_catalog.departments
        : t.academic_catalog.programs;
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(title),
        leading: BackButton(
          onPressed: () => academicBack(
            context,
            parentDepartment == null
                ? academicFacultyLocation(college.id)
                : academicEntryLocation(parentDepartment),
          ),
        ),
      ),
      body: resource.when(
        loading: () => const HorusLoadingState(),
        error: (_, _) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(academicCatalogProvider),
        ),
        data: (catalog) {
          final department = catalog.entry(
            widget.departmentId,
            facultyId: college.id,
          );
          if (widget.departmentId != null &&
              (department == null ||
                  department.kind != AcademicEntryKind.department)) {
            return const RouteArgumentRecoveryScreen();
          }
          final records = widget.departments
              ? catalog.departments(college.id)
              : catalog.offerings(college.id, parentId: widget.departmentId);
          final entries = records
              .where(
                (entry) =>
                    entry.matches(_search.text) &&
                    (_kind == null || entry.kind == _kind),
              )
              .toList();
          return CustomScrollView(
            key: ValueKey(
              'academic-directory-${college.id}-${widget.departments}-${widget.departmentId}',
            ),
            primary: false,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AcademicCatalogHero(
                      title:
                          department?.name(
                            t.$meta.locale.languageCode == 'ar',
                          ) ??
                          facultyName(college),
                      subtitle: title,
                      facultyId: college.id,
                      entityId: department?.id,
                      fallbackIcon: department == null
                          ? null
                          : academicKindIcon(department.kind),
                    ),
                    const SizedBox(height: AppSpacing.fieldSpacing),
                    AppTextField(
                      key: const ValueKey('academic-catalog-search'),
                      controller: _search,
                      hintText: t.academic.search,
                      prefixIcon: const Icon(Icons.search),
                      onChanged: (_) => setState(() {}),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).deleteButtonTooltip,
                              onPressed: () => setState(_search.clear),
                              icon: const Icon(Icons.close),
                            ),
                    ),
                    if (!widget.departments) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: AppSpacing.itemSpacing,
                        runSpacing: AppSpacing.itemSpacing,
                        children: [
                          for (final kind in <AcademicEntryKind?>[
                            null,
                            ...AcademicEntryKind.values.where(
                              (kind) => kind != AcademicEntryKind.department,
                            ),
                          ])
                            if (kind == null ||
                                records.any((entry) => entry.kind == kind))
                              ChoiceChip(
                                key: ValueKey(
                                  'academic-kind-${kind?.name ?? 'all'}',
                                ),
                                label: Text(
                                  kind == null
                                      ? t.academic.all
                                      : academicKindLabel(kind),
                                ),
                                selected: _kind == kind,
                                showCheckmark: false,
                                selectedColor: AppColors.gold500,
                                labelStyle: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: _kind == kind
                                          ? AppColors.navy900
                                          : Theme.of(
                                              context,
                                            ).colorScheme.onSurface,
                                    ),
                                onSelected: (_) => setState(() => _kind = kind),
                              ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.fieldSpacing),
                  ],
                ),
              ),
              if (entries.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: HorusEmptyState(
                    icon: Icons.school_outlined,
                    title: records.isEmpty
                        ? (widget.departments
                              ? t.academic_catalog.empty_departments
                              : t.academic_catalog.empty_programs)
                        : t.academic_catalog.no_results,
                  ),
                )
              else
                AcademicCardSliver(
                  itemCount: entries.length,
                  itemBuilder: (context, index) =>
                      AcademicEntryRow(entry: entries[index]),
                ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.sectionSpacing),
              ),
            ],
          );
        },
      ),
    );
  }
}

class AcademicDepartmentDetailScreen extends StatelessWidget {
  const AcademicDepartmentDetailScreen({
    super.key,
    required this.college,
    required this.entry,
    required this.catalog,
  });
  final StaticCollegeData college;
  final AcademicCatalogEntry entry;
  final AcademicCatalog catalog;
  @override
  Widget build(BuildContext context) =>
      _AcademicDetail(college: college, entry: entry, catalog: catalog);
}

class AcademicProgramDetailScreen extends StatelessWidget {
  const AcademicProgramDetailScreen({
    super.key,
    required this.college,
    required this.entry,
    required this.catalog,
  });
  final StaticCollegeData college;
  final AcademicCatalogEntry entry;
  final AcademicCatalog catalog;
  @override
  Widget build(BuildContext context) =>
      _AcademicDetail(college: college, entry: entry, catalog: catalog);
}

class AcademicEntryRouteScreen extends ConsumerWidget {
  const AcademicEntryRouteScreen({
    super.key,
    required this.college,
    required this.entryId,
    required this.department,
  });
  final StaticCollegeData college;
  final String entryId;
  final bool department;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(academicCatalogProvider)
      .when(
        loading: () => HorusPageScaffold(
          appBar: AppBar(
            title: Text(t.academic_catalog.title),
            leading: BackButton(
              onPressed: () =>
                  academicBack(context, academicFacultyLocation(college.id)),
            ),
          ),
          body: const HorusLoadingState(),
        ),
        error: (_, _) => HorusPageScaffold(
          appBar: AppBar(
            title: Text(t.academic_catalog.title),
            leading: BackButton(
              onPressed: () =>
                  academicBack(context, academicFacultyLocation(college.id)),
            ),
          ),
          body: HorusErrorState(
            message: t.academic.error,
            onRetry: () => ref.invalidate(academicCatalogProvider),
          ),
        ),
        data: (catalog) {
          final entry = catalog.entry(entryId, facultyId: college.id);
          if (entry == null ||
              (entry.kind == AcademicEntryKind.department) != department) {
            return const RouteArgumentRecoveryScreen();
          }
          return department
              ? AcademicDepartmentDetailScreen(
                  college: college,
                  entry: entry,
                  catalog: catalog,
                )
              : AcademicProgramDetailScreen(
                  college: college,
                  entry: entry,
                  catalog: catalog,
                );
        },
      );
}

class _AcademicDetail extends StatelessWidget {
  const _AcademicDetail({
    required this.college,
    required this.entry,
    required this.catalog,
  });
  final StaticCollegeData college;
  final AcademicCatalogEntry entry;
  final AcademicCatalog catalog;
  @override
  Widget build(BuildContext context) {
    final isDepartment = entry.kind == AcademicEntryKind.department;
    final parent = catalog.entry(entry.parentId, facultyId: college.id);
    final parentLocation = isDepartment
        ? academicDepartmentsLocation(college.id)
        : academicProgramsLocation(college.id, departmentId: entry.parentId);
    final related = isDepartment
        ? catalog.offerings(college.id, parentId: entry.id)
        : <AcademicCatalogEntry>[];
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.itemSpacing,
          runSpacing: AppSpacing.itemSpacing,
          children: [
            TextButton.icon(
              onPressed: () =>
                  context.push(academicFacultyLocation(college.id)),
              icon: const Icon(Icons.school_outlined),
              label: Text(facultyName(college)),
            ),
            if (parent != null)
              TextButton.icon(
                onPressed: () => context.push(academicEntryLocation(parent)),
                icon: const Icon(Icons.account_tree_outlined),
                label: Text(parent.name(t.$meta.locale.languageCode == 'ar')),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (entry.educationalContent case final content?)
          AcademicEducationalSection(
            key: ValueKey('academic-education-${entry.id}'),
            content: content,
          ),
        if (isDepartment) ...[
          const SizedBox(height: AppSpacing.fieldSpacing),
          FilledButton.tonalIcon(
            key: const ValueKey('department-programs'),
            onPressed: () => context.push(
              academicProgramsLocation(college.id, departmentId: entry.id),
            ),
            icon: const Icon(Icons.school_outlined),
            label: Text(t.academic_catalog.programs),
          ),
        ],
      ],
    );
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(academicKindLabel(entry.kind)),
        leading: BackButton(
          onPressed: () => academicBack(context, parentLocation),
        ),
      ),
      body: CustomScrollView(
        key: ValueKey('academic-detail-${entry.id}'),
        primary: false,
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AcademicCatalogHero(
                  title: entry.name(t.$meta.locale.languageCode == 'ar'),
                  subtitle: academicKindLabel(entry.kind),
                  facultyId: college.id,
                  entityId: entry.id,
                  preview: true,
                  fallbackIcon: academicKindIcon(entry.kind),
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
                details,
                const SizedBox(height: AppSpacing.fieldSpacing),
              ],
            ),
          ),
          if (related.isNotEmpty)
            AcademicCardSliver(
              itemCount: related.length,
              itemBuilder: (context, index) =>
                  AcademicEntryRow(entry: related[index]),
            ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.sectionSpacing),
          ),
        ],
      ),
    );
  }
}
