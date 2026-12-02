import 'package:horus/core/theme/app_spacing.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/academic.dart' show ProfessorProfile;
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/profiles/profiles.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AcademicStaffScreen extends ConsumerStatefulWidget {
  const AcademicStaffScreen({super.key, required this.collegeData});

  final Map<String, dynamic> collegeData;

  @override
  ConsumerState<AcademicStaffScreen> createState() =>
      _AcademicStaffScreenState();
}

class _AcademicStaffScreenState extends ConsumerState<AcademicStaffScreen> {
  final _search = TextEditingController();
  Map<String, dynamic> get collegeData => widget.collegeData;

  @override
  void didUpdateWidget(covariant AcademicStaffScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collegeData['id'] != collegeData['id']) _search.clear();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final collegeId = collegeData['id']?.toString() ?? '';
    final staffAsync = ref.watch(legacyCollegeStaffProvider(collegeId));
    final title = collegeData['title'];
    final collegeTitle = title is String Function(Translations)
        ? title(t)
        : t.home.colleges;

    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.colleges.details.staff),
        leading: BackButton(onPressed: () => context.backToHorus()),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  collegeTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
                TextField(
                  key: const ValueKey('academic-staff-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: t.academic.search,
                    prefixIcon: const Icon(LucideIcons.search),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).deleteButtonTooltip,
                            icon: const Icon(LucideIcons.x),
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 24),
            sliver: staffAsync.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: HorusLoadingState(),
              ),
              error: (error, stackTrace) => SliverFillRemaining(
                hasScrollBody: false,
                child: HorusErrorState(
                  message: t.academic.error,
                  onRetry: () =>
                      ref.invalidate(legacyCollegeStaffProvider(collegeId)),
                ),
              ),
              data: (records) {
                final query = _search.text.trim().toLowerCase();
                final staff = records
                    .where(
                      (member) =>
                          query.isEmpty ||
                          member.fullName.toLowerCase().contains(query) ||
                          (member.fullNameAr?.toLowerCase().contains(query) ??
                              false) ||
                          member.roles.any(
                            (role) => role.displayName().toLowerCase().contains(
                              query,
                            ),
                          ),
                    )
                    .toList();
                if (staff.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: HorusEmptyState(
                      icon: LucideIcons.users,
                      title: t.academic.no_data,
                    ),
                  );
                }
                return SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.crossAxisExtent;
                    final scale = MediaQuery.textScalerOf(context).scale(1);
                    final columns = scale > 1.4 || width < 600
                        ? 1
                        : width < 1000
                        ? 2
                        : 3;
                    final rows = (staff.length / columns).ceil();
                    return SliverList.separated(
                      itemCount: rows,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, row) {
                        final first = row * columns;
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (
                                var column = 0;
                                column < columns;
                                column++
                              ) ...[
                                if (column > 0) const SizedBox(width: 12),
                                Expanded(
                                  child: first + column >= staff.length
                                      ? const SizedBox()
                                      : _staffCard(
                                          staff[first + column],
                                          isArabic,
                                        ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _staffCard(DirectoryProfileModel member, bool isArabic) {
    final name = isArabic
        ? member.fullNameAr ?? member.fullName
        : member.fullName;
    final role = member.roles.map((role) => role.displayName()).join(' · ');
    final theme = Theme.of(context);
    final avatarUrl = member.avatarUrl?.trim();
    return AppCard(
      key: ValueKey('academic-staff-${member.id}'),
      variant: AppCardVariant.academic,
      onTap: () => _openProfile(context, ref, member.id, {
        'id': member.id,
        'name': name,
        'role': role,
        'dept': member.departmentId ?? '—',
        'generalRating': null,
        'curriculumRating': null,
      }),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 30,
            foregroundImage: avatarUrl == null || avatarUrl.isEmpty
                ? null
                : NetworkImage(avatarUrl),
            child: const Icon(LucideIcons.userRound),
          ),
          const SizedBox(width: AppSpacing.gridSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(name, style: theme.textTheme.titleMedium),
                if (role.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(role, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Directionality.of(context) == TextDirection.rtl
                ? LucideIcons.chevronLeft
                : LucideIcons.chevronRight,
            size: 18,
          ),
        ],
      ),
    );
  }

  Future<void> _openProfile(
    BuildContext context,
    WidgetRef ref,
    String? id,
    Map<String, dynamic> staffMember,
  ) async {
    if (id == null) {
      context.push('/staff-rating-detail', extra: staffMember);
      return;
    }

    final navigator = Navigator.of(context, rootNavigator: true);
    final loadingRoute = DialogRoute<void>(
      context: context,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierDismissible: false,
      builder: (context) => const Dialog(child: HorusLoadingState()),
    );
    var dialogClosed = false;
    unawaited(navigator.push(loadingRoute).then((_) => dialogClosed = true));
    bool ownsLoadingRoute() =>
        context.mounted &&
        navigator.mounted &&
        !dialogClosed &&
        loadingRoute.isActive &&
        loadingRoute.isCurrent;
    void closeLoadingRoute() {
      if (dialogClosed || !navigator.mounted || !loadingRoute.isActive) return;
      dialogClosed = true;
      if (loadingRoute.isCurrent) {
        navigator.pop();
      } else {
        navigator.removeRoute(loadingRoute);
      }
    }

    ProfessorProfile? profile;
    var failed = false;
    try {
      profile = await ref
          .read(professorRepositoryProvider)
          .getFullProfessorProfile(id);
    } catch (_) {
      // Lookup failures are rendered as the existing localized error state.
      failed = true;
    }
    final canComplete = ownsLoadingRoute();
    closeLoadingRoute();
    if (!context.mounted || !canComplete) return;
    if (failed || profile == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.academic.error)));
      return;
    }
    context.push(
      Uri(
        path: '/professor-profile',
        queryParameters: {'professorId': profile.id},
      ).toString(),
      extra: profile,
    );
  }
}
