import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/data/repositories/professor_repository.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AcademicStaffScreen extends ConsumerWidget {
  const AcademicStaffScreen({super.key, required this.collegeData});

  final Map<String, dynamic> collegeData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final collegeId = collegeData['id']?.toString() ?? '';
    final staffAsync = ref.watch(legacyCollegeStaffProvider(collegeId));

    return HorusPageScaffold(
      maxContentWidth: 960,
      applyPagePadding: false,
      appBar: HorusAppBar(
        title: Text(t.colleges.details.staff),
        leading: IconButton(
          tooltip: t.shared.back,
          onPressed: () => context.backToHorus(),
          icon: const Icon(LucideIcons.arrowLeft),
        ),
      ),
      body: staffAsync.when(
        loading: () => const HorusLoadingState(),
        error: (error, stackTrace) => HorusErrorState(
          message: t.academic.error,
          onRetry: () => ref.invalidate(legacyCollegeStaffProvider(collegeId)),
        ),
        data: (staff) {
          if (staff.isEmpty) {
            return HorusEmptyState(
              icon: LucideIcons.users,
              title: t.academic.no_data,
            );
          }
          return ListView.separated(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 32),
            itemCount: staff.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final member = staff[index];
              final name = isArabic
                  ? member.fullNameAr ?? member.fullName
                  : member.fullName;
              final role = member.roles
                  .map((role) => role.displayName())
                  .join(' · ');

              return AppCard(
                variant: AppCardVariant.academic,
                padding: EdgeInsets.zero,
                onTap: () => _openProfile(context, ref, member.id, {
                  'id': member.id,
                  'name': name,
                  'role': role,
                  'dept': member.departmentId ?? '—',
                  'generalRating': null,
                  'curriculumRating': null,
                }),
                child: Semantics(
                  button: true,
                  label: '$name, $role',
                  child: ListTile(
                    minTileHeight: 72,
                    leading: CircleAvatar(
                      foregroundImage: member.avatarUrl == null
                          ? null
                          : NetworkImage(member.avatarUrl!),
                      child: member.avatarUrl == null
                          ? const Icon(LucideIcons.userRound)
                          : null,
                    ),
                    title: Text(name),
                    subtitle: Text(role),
                    trailing: Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? LucideIcons.chevronLeft
                          : LucideIcons.chevronRight,
                    ),
                  ),
                ),
              );
            },
          );
        },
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

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Dialog(child: HorusLoadingState()),
    );
    try {
      final profile = await ref
          .read(professorRepositoryProvider)
          .getFullProfessorProfile(id);
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      if (profile != null) {
        context.push(
          Uri(
            path: '/professor-profile',
            queryParameters: {'professorId': profile.id},
          ).toString(),
          extra: profile,
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.academic.error)));
      }
    } catch (_) {
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.academic.error)));
    }
  }
}
