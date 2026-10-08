import 'package:horus/core/router/back_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';

part 'college_portal_overview.dart';
part 'college_portal_staff_sections.dart';
part 'college_portal_departments.dart';

class CollegePortalScreen extends ConsumerStatefulWidget {
  final StaticCollegeData college;

  const CollegePortalScreen({super.key, required this.college});

  @override
  ConsumerState<CollegePortalScreen> createState() =>
      _CollegePortalScreenState();
}

class _CollegePortalScreenState extends ConsumerState<CollegePortalScreen> {
  @override
  Widget build(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    final college = widget.college;
    final title = isArabic ? college.nameAr : college.nameEn;
    final color = college.themeColor;

    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildSliverAppBar(context, college, title, color),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsGrid(college, color, isArabic),
                    const SizedBox(height: 32),
                    _buildAboutSection(college, color, isArabic),
                    const SizedBox(height: 32),
                    _buildDeanSection(college, color, isArabic),
                    const SizedBox(height: 32),
                    _buildStaffSection(college, color, isArabic),
                    const SizedBox(height: 32),
                    _buildDepartmentsSection(college, color, isArabic),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return HorusPageScaffold(
      maxContentWidth: 1200,
      applyPagePadding: false,
      body: content,
    );
  }
}
