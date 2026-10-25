part of 'subject_results_screen.dart';

class _ImmersiveLayout extends StatelessWidget {
  final Map<String, dynamic> subject;
  final bool isArabic;

  const _ImmersiveLayout({
    super.key,
    required this.subject,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final color = subject['color'] as Color;
    return Column(
      children: [
        GlassContainer(
          borderRadius: BorderRadius.circular(32),
          padding: const EdgeInsets.all(32),
          border: Border.all(color: color.withValues(alpha: 0.2)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject['code'],
                        style: GoogleFonts.shareTechMono(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        subject['name'],
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  _buildGradeBadge(subject['grade'], color),
                ],
              ),
              const SizedBox(height: 32),
              _buildCircularProgress(
                context,
                subject['totalScore'],
                subject['maxScore'],
                color,
                isArabic,
              ),
              const SizedBox(height: 32),
              _buildInsights(context, isArabic),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ...List.generate((subject['components'] as List).length, (index) {
          return _ComponentCard(
            component: subject['components'][index],
            isArabic: isArabic,
            index: index,
          );
        }),
      ],
    );
  }

  Widget _buildGradeBadge(String grade, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        grade,
        style: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _buildCircularProgress(
    BuildContext context,
    int? score,
    int max,
    Color color,
    bool isAr,
  ) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: CircularProgressIndicator(
            value: score == null ? 0 : score / max,
            strokeWidth: 10,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        Column(
          children: [
            Text(
              score?.toString() ?? '—',
              style: GoogleFonts.shareTechMono(
                fontSize: 44,
                fontWeight: FontWeight.w900,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Text(
              t.ui.formats.out_of(value: (max).toString()),
              style: GoogleFonts.outfit(
                fontSize: 10,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInsights(BuildContext context, bool isAr) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Row(
          children: [
            Icon(
              LucideIcons.trendingUp,
              size: 14,
              color: HorusSemanticColors.of(context).success,
            ),
            const SizedBox(width: 8),
            Text(
              '—',
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Container(
          width: 1,
          height: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        Row(
          children: [
            Icon(LucideIcons.award, size: 14, color: AppColors.gold500),
            const SizedBox(width: 8),
            Text(
              '—',
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
