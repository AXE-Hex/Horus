import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:horus/features/shared/presentation/widgets/glass_container.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class PremiumSuccessOverlay extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onFinished;

  const PremiumSuccessOverlay({
    super.key,
    required this.title,
    required this.message,
    required this.onFinished,
  });

  static void show(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    final overlay = OverlayEntry(
      builder: (context) => PremiumSuccessOverlay(
        title: title,
        message: message,
        onFinished: () {},
      ),
    );

    Overlay.of(context).insert(overlay);
    Future.delayed(const Duration(milliseconds: 2500), () {
      overlay.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: AppColors.scrim54,
      child: Center(
        child: GlassContainer(
          width: 300,
          padding: const EdgeInsets.all(AppSpacing.xxxl),
          borderRadius: BorderRadius.circular(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: theme.primaryColor.withValues(alpha: 0.3),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      LucideIcons.check,
                      color: theme.primaryColor,
                      size: 48,
                    ),
                  )
                  .animate()
                  .scale(
                    duration: 600.ms,
                    curve: Curves.elasticOut,
                    begin: const Offset(0.5, 0.5),
                  )
                  .shimmer(delay: 600.ms, duration: 1000.ms),

              const SizedBox(height: AppSpacing.sectionSpacing),

              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

              const SizedBox(height: 12),

              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.onMedia70,
                ),
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
            ],
          ),
        ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack).fadeIn(),
      ),
    );
  }
}
