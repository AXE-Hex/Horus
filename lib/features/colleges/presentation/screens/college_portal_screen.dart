import 'package:horus/core/theme/app_colors.dart';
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

    final content = CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(context, college, title, color),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final overview = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildStatsGrid(college, color, isArabic),
                    const SizedBox(height: 32),
                    _buildAboutSection(college, color, isArabic),
                  ],
                );
                final people = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildDeanSection(college, color, isArabic),
                    const SizedBox(height: 32),
                    _buildStaffSection(college, color, isArabic),
                    const SizedBox(height: 32),
                    _buildDepartmentsSection(college, color, isArabic),
                  ],
                );
                final wide =
                    constraints.maxWidth >= 1200 &&
                    MediaQuery.textScalerOf(context).scale(16) <= 24;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 80),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: overview),
                            const SizedBox(width: 32),
                            Expanded(flex: 5, child: people),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            overview,
                            const SizedBox(height: 32),
                            people,
                          ],
                        ),
                );
              },
            ),
          ),
        ),
      ],
    );

    return HorusPageScaffold(applyPagePadding: false, body: content);
  }
}
