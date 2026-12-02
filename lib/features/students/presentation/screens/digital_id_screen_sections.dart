part of 'digital_id_screen.dart';

extension _DigitalIDScreenSections on _DigitalIDScreenState {
  Widget _buildThemeSelector(bool isArabic) {
    final colors = Theme.of(context).colorScheme;
    final selectedCollegeId = _overrideCollegeId ?? _identityData['college'];
    final selectedCollege = _collegesData.firstWhere(
      (c) => c['id'] == selectedCollegeId,
      orElse: () => _collegesData.last,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 55,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _collegesData.length,
            physics: const BouncingScrollPhysics(),
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final college = _collegesData[index];
              final isSelected = selectedCollegeId == college['id'];

              return GestureDetector(
                onTap: () => _updateState(() {
                  _overrideCollegeId = college['id'] as String;
                  _overrideSpecId = null;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutQuint,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.primaryContainer
                        : colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? colors.primary
                          : colors.outlineVariant,
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: HorusSemanticColors.of(
                                context,
                              ).info.withValues(alpha: 0.3),
                              blurRadius: 15,
                              spreadRadius: -5,
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        college['icon'] as IconData,
                        color: isSelected
                            ? colors.onPrimaryContainer
                            : colors.onSurface,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isArabic
                            ? college['nameAr'] as String
                            : college['nameEn'] as String,
                        style:
                            (isArabic
                                    ? GoogleFonts.tajawal()
                                    : GoogleFonts.outfit())
                                .copyWith(
                                  color: isSelected
                                      ? colors.onPrimaryContainer
                                      : colors.onSurface,
                                  fontWeight: isSelected
                                      ? FontWeight.w900
                                      : FontWeight.w600,
                                  fontSize: 13,
                                ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        _buildDepartmentSelector(isArabic, selectedCollege, selectedCollegeId),
      ],
    );
  }

  Widget _buildDepartmentSelector(
    bool isArabic,
    Map<String, dynamic> selectedCollege,
    dynamic selectedCollegeId,
  ) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: SizedBox(
        key: ValueKey(selectedCollegeId),
        height: 45,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: (selectedCollege['departments'] as List).length,
          physics: const BouncingScrollPhysics(),
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final dept = (selectedCollege['departments'] as List)[index];
            final isSelected =
                (_overrideSpecId ?? _identityData['specialization']) ==
                dept['id'];

            return GestureDetector(
              onTap: () =>
                  _updateState(() => _overrideSpecId = dept['id'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutQuint,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isSelected ? colors.primaryContainer : colors.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isSelected ? colors.primary : colors.outlineVariant,
                  ),
                ),
                child: Center(
                  child: Text(
                    isArabic
                        ? dept['nameAr'] as String
                        : dept['nameEn'] as String,
                    style:
                        (isArabic
                                ? GoogleFonts.tajawal()
                                : GoogleFonts.outfit())
                            .copyWith(
                              color: isSelected
                                  ? colors.onPrimaryContainer
                                  : colors.onSurface,
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSecurityStatus(bool isArabic) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: HorusSemanticColors.of(
              context,
            ).success.withValues(alpha: 0.1),
            blurRadius: 30,
            spreadRadius: -10,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: HorusSemanticColors.of(context).success,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: HorusSemanticColors.of(context).success,
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              )
              .animate(onPlay: (c) => c.repeat())
              .scale(
                duration: 1.seconds,
                begin: const Offset(1, 1),
                end: const Offset(1.5, 1.5),
              )
              .fadeOut(),
          const SizedBox(width: AppSpacing.gridSpacing),
          Flexible(
            child: Text(
              t.students.identity_active_secure,
              style: (isArabic ? GoogleFonts.tajawal() : GoogleFonts.outfit())
                  .copyWith(
                    color: colors.onSurface,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                  ),
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            LucideIcons.shieldCheck,
            color: HorusSemanticColors.of(context).success,
            size: 18,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.5, end: 0);
  }

  Widget _buildActionGrid(BuildContext context, bool isArabic) {
    const gap = 16.0;
    final textScale = MediaQuery.textScalerOf(context).scale(13) / 13;
    final cards = [
      _buildActionCard(
        LucideIcons.nfc,
        t.students.nfc_pass,
        HorusSemanticColors.of(context).info,
        isArabic,
      ),
      _buildActionCard(
        LucideIcons.download,
        t.students.offline_copy,
        AppColors.gold500,
        isArabic,
      ),
      _buildActionCard(
        LucideIcons.history,
        t.students.access_logs,
        HorusSemanticColors.of(context).warning,
        isArabic,
      ),
      _buildActionCard(
        LucideIcons.settings,
        t.students.settings,
        HorusSemanticColors.of(context).info,
        isArabic,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 2 * 120 * textScale + gap;
        final width = twoColumns
            ? (constraints.maxWidth - gap) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards)
              ConstrainedBox(
                constraints: BoxConstraints.tightFor(
                  width: width,
                ).copyWith(minHeight: twoColumns ? width / 1.6 : 96),
                child: card,
              ),
          ],
        );
      },
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildActionCard(
    IconData icon,
    String label,
    Color color,
    bool isArabic,
  ) {
    return GlassContainer(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(16),
      border: Border.all(color: color.withValues(alpha: 0.2)),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color.withValues(alpha: 0.1), AppColors.transparent],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: (isArabic ? GoogleFonts.tajawal() : GoogleFonts.outfit())
                .copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    ).animate().shimmer(
      delay: 2.seconds,
      duration: 1.5.seconds,
      color: color.withValues(alpha: 0.1),
    );
  }

  void _showShareDialog(BuildContext context) {
    final isArabic = t.$meta.locale.languageCode == 'ar';
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t.students.share_identity,
                textAlign: TextAlign.center,
                style: (isArabic ? GoogleFonts.tajawal() : GoogleFonts.outfit())
                    .copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: AppSpacing.sectionSpacing),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 24,
                runSpacing: 16,
                children: [
                  _ShareOption(
                    icon: LucideIcons.download,
                    label: t.students.download,
                    color: HorusSemanticColors.of(context).info,
                  ),
                  _ShareOption(
                    icon: LucideIcons.copy,
                    label: t.students.copy,
                    color: HorusSemanticColors.of(context).warning,
                  ),
                  _ShareOption(
                    icon: LucideIcons.send,
                    label: t.students.send,
                    color: HorusSemanticColors.of(context).success,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
