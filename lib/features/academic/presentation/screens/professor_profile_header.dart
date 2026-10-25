part of 'professor_profile_screen.dart';

extension _ProfessorProfileHeader on ProfessorProfileScreen {
  Widget _buildGlassSliverAppBar(
    BuildContext context,
    bool isGlass,
    Color color,
  ) {
    return GlassSliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: isGlass ? AppColors.transparent : color,
      elevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.navy950.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child: const Icon(LucideIcons.chevronLeft, color: AppColors.white),
        ),
        onPressed: () => context.backToHorus(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.navy800, AppColors.navy500],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Hero(
                    tag: 'staff_${profile.name}',
                    child: CircleAvatar(
                      radius: 45,
                      backgroundColor: AppColors.onMedia24,
                      child: const Icon(
                        LucideIcons.user,
                        size: 45,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profile.name,
                    style: GoogleFonts.outfit(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  Text(
                    '${profile.role} • ${profile.department}',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildMiniTag(
                        LucideIcons.star,
                        profile.totalRatings > 0
                            ? '${profile.generalRating}'
                            : '—',
                        AppColors.gold500,
                      ),
                      const SizedBox(width: 8),
                      _buildMiniTag(
                        LucideIcons.mapPin,
                        profile.officeSymbol,
                        AppColors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniTag(IconData icon, String text, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.navy950.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(
    BuildContext context,
    bool isGlass,
    Color color,
    bool isArabic,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildActionBtn(
            context,
            t.professor.message,
            LucideIcons.messageSquare,
            isGlass,
            color,
            isArabic,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionBtn(
            context,
            t.professor.stats.office_hours,
            LucideIcons.calendarClock,
            isGlass,
            HorusSemanticColors.of(context).info,
            isArabic,
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildActionBtn(
    BuildContext context,
    String title,
    IconData icon,
    bool isGlass,
    Color baseColor,
    bool isArabic,
  ) {
    final block = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: isGlass ? null : baseColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );

    return InkWell(
      onTap: () {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${t.academic.clicked} $title'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: isGlass
          ? GlassContainer(padding: EdgeInsets.zero, child: block)
          : block,
    );
  }
}
