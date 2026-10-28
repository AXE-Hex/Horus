import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:horus/core/theme/app_animations.dart';

class AnimatedMeshBackground extends StatelessWidget {
  const AnimatedMeshBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final reduceMotion = AppMotion.reduceMotionOf(context);

    final upperOrb = Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: primary.withValues(alpha: isDark ? 0.35 : 0.25),
      ),
    );
    final lowerOrb = Container(
      width: 400,
      height: 400,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark
            ? HorusSemanticColors.of(context).info.withValues(alpha: 0.2)
            : HorusSemanticColors.of(context).info.withValues(alpha: 0.15),
      ),
    );

    return Stack(
      children: [
        Container(
          color: isDark ? AppColors.navy950 : AppColors.lightBackground,
        ),

        Positioned(
          top: -100,
          right: -50,
          child: reduceMotion
              ? upperOrb
              : upperOrb
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.3, 1.3),
                      duration: 4.seconds,
                      curve: Curves.easeInOutSine,
                    ),
        ),
        Positioned(
          bottom: -150,
          left: -100,
          child: reduceMotion
              ? lowerOrb
              : lowerOrb
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(1.2, 1.2),
                      end: const Offset(1, 1),
                      duration: 5.seconds,
                      curve: Curves.easeInOutSine,
                    ),
        ),

        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(color: AppColors.transparent),
          ),
        ),

        Positioned.fill(
          child: Container(
            color: isDark
                ? AppColors.navy950.withValues(alpha: 0.2)
                : AppColors.white.withValues(alpha: 0.1),
          ),
        ),
      ],
    );
  }
}
