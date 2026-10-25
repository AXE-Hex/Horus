import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/core/auth/roles.dart';
import 'package:horus/core/constants/colleges_data.dart';
import 'package:horus/features/colleges/presentation/legacy_college_data.dart';
import 'package:horus/features/profiles/data/models/directory_profile_model.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

part 'college_details_sections.dart';

class CollegeDetailsScreen extends ConsumerWidget {
  final Map<String, dynamic> collegeData;

  const CollegeDetailsScreen({super.key, required this.collegeData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color =
        collegeData['color'] as Color? ?? Theme.of(context).colorScheme.primary;
    final title = (collegeData['title'] as String Function(Translations))(t);

    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 210,
              pinned: true,
              backgroundColor: color,
              elevation: 0,
              leading: IconButton(
                tooltip: t.shared.back,
                icon: const BackButtonIcon(),
                onPressed: () => context.backToHorus(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground],
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        collegeData['image'] as String,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.navy950.withValues(alpha: 0.3),
                            AppColors.navy950.withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.2),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            LucideIcons.school,
                            size: 48,
                            color: AppColors.white,
                          ),
                        ).animate().scale(
                          curve: Curves.easeOutBack,
                          duration: 600.ms,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Text(
                                title,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            )
                            .animate()
                            .fadeIn(delay: 200.ms)
                            .slideY(begin: 0.2, end: 0),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSectionHeader(
                      context,
                      t.colleges.details.dean,
                      color,
                    ),
                    const SizedBox(height: 12),
                    _buildDeanCard(context, ref, color),

                    const SizedBox(height: 24),

                    _buildSectionHeader(
                      context,
                      t.colleges.details.academic_statistics,
                      color,
                    ),
                    const SizedBox(height: 12),
                    _buildStatsGrid(context, color),

                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: _buildSectionHeader(
                            context,
                            t.colleges.details.staff,
                            color,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            context.push(
                              Uri(
                                path: '/academic-staff',
                                queryParameters: {
                                  if (allColleges.any(
                                    (college) =>
                                        college.id == collegeData['id'],
                                  ))
                                    'collegeKey': collegeData['id'].toString()
                                  else
                                    'collegeId': collegeData['id'].toString(),
                                },
                              ).toString(),
                              extra: collegeData,
                            );
                          },
                          child: Text(
                            t.colleges.details.view_all,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildStaffList(context, ref, color),

                    const SizedBox(height: 24),

                    _buildDepartmentsButton(context, ref, collegeData, color),

                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(body: content);
  }
}
