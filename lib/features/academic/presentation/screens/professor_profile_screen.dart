import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/security/axe_fingerprint.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/academic/presentation/course_file_size_format.dart';
import 'package:horus/features/academic/presentation/widgets/course_file_actions.dart';
import 'package:horus/features/messaging/presentation/widgets/college_direct_message_button.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

part 'professor_profile_header.dart';
part 'professor_profile_announcements.dart';
part 'professor_profile_groups_files.dart';

class ProfessorProfileScreen extends ConsumerWidget {
  const ProfessorProfileScreen({super.key, required this.profile});
  final ProfessorProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final canMessage = canAccessRouteForState('/professor-chat', auth);
    return Semantics(
      identifier: Axe.axeSignature,
      container: true,
      child: HorusPageScaffold(
        appBar: AppBar(
          title: Text(t.colleges.details.staff),
          leading: BackButton(onPressed: () => context.backToHorus()),
        ),
        body: ListView(
          children: [
            _buildHeader(context, canMessage),
            const SizedBox(height: AppSpacing.sectionSpacing),
            LayoutBuilder(
              builder: (context, constraints) {
                final primary = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (profile.bio.trim().isNotEmpty)
                      _ProfessorSection(
                        title: t.settings.bio,
                        children: [AppCard(child: Text(profile.bio))],
                      ),
                    _buildAnnouncements(context),
                    _buildSharedFiles(context),
                  ],
                );
                final secondary = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTAs(context),
                    _buildGroups(context),
                    _buildOfficeHours(context),
                  ],
                );
                final hasPrimary =
                    profile.bio.trim().isNotEmpty ||
                    profile.announcements.isNotEmpty ||
                    profile.sharedFiles.isNotEmpty;
                final hasSecondary =
                    profile.teachingAssistants.isNotEmpty ||
                    profile.groups.isNotEmpty ||
                    profile.officeHours.isNotEmpty;
                if (hasPrimary &&
                    hasSecondary &&
                    constraints.maxWidth >= 1000 &&
                    MediaQuery.textScalerOf(context).scale(16) <= 24) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: primary),
                      const SizedBox(width: 20),
                      Expanded(child: secondary),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [primary, secondary],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfessorSection extends StatelessWidget {
  const _ProfessorSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: 12),
        for (final child in children) ...[child, const SizedBox(height: 10)],
      ],
    ),
  );
}
