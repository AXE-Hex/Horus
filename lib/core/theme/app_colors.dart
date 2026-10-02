import 'package:flutter/material.dart';

class AppColors {
  // 🔵 Navy Family (Primary)
  static const Color navy950 = Color(0xFF040D1A);
  static const Color navy900 = Color(0xFF0A1730);
  static const Color navy800 = Color(0xFF0E2347);
  static const Color navy700 = Color(0xFF16294F);
  static const Color navy600 = Color(0xFF1B3A6B);
  static const Color navy500 = Color(0xFF2C4E8A);
  static const Color navy400 = Color(0xFF3A6BC4);
  static const Color navy300 = Color(0xFF6F91D0);
  static const Color navy200 = Color(0xFFB9C9E8);
  static const Color navy100 = Color(0xFFE8EEFA);
  static const Color navy050 = Color(0xFFF2F5FD);

  // 🟡 Gold Family (Accent / Achievement)
  static const Color gold700 = Color(0xFF815F16);
  static const Color gold600 = Color(0xFFA07820);
  static const Color gold500 = Color(0xFFD4AF37);
  static const Color gold400 = Color(0xFFE8C766);
  static const Color gold300 = Color(0xFFF4E5A8);
  static const Color gold100 = Color(0xFFFBF1D8);
  static const Color gold050 = Color(0xFFFEF9EC);

  // ⚪ Neutral Family
  static const Color neutral900 = Color(0xFF111827);
  static const Color neutral700 = Color(0xFF374151);
  static const Color neutral500 = Color(0xFF6B7280);
  static const Color neutral600 = Color(0xFF5D6878);
  static const Color neutral800 = Color(0xFF293342);
  static const Color neutral400 = Color(
    0xFF9CA3AF,
  ); // Added neutral-400 as per 9.3 and 10.2
  static const Color neutral300 = Color(0xFFD1D5DB);
  static const Color neutral200 = Color(0xFFE5E7EB);
  static const Color neutral100 = Color(0xFFF3F4F6);
  static const Color neutral050 = Color(0xFFF9FAFB);
  static const Color white = Color(0xFFFFFFFF);
  static const Color warmWhite = Color(0xFFFFFEFC);

  // Semantic colors are independent of the Horus brand accent. Theme-specific
  // foreground/container pairs live in HorusSemanticColors.
  static const Color success = Color(0xFF16804A);
  static const Color successBg = Color(0xFFE5F4EC);
  static const Color warning = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFFF3D9);
  static const Color danger = Color(0xFFB42318);
  static const Color dangerBg = Color(0xFFFCE9E7);
  static const Color info = Color(0xFF175CD3);
  static const Color infoBg = Color(0xFFE6F1F8);
  static const Color onSuccessBg = Color(0xFF14532D);
  static const Color onWarningBg = Color(0xFF78350F);
  static const Color onDangerBg = Color(0xFF7A271A);
  static const Color onInfoBg = Color(0xFF1849A9);

  // Dark-theme semantic pairs. Kept as tokens so ColorScheme and status
  // components resolve the same values.
  static const Color successDark = Color(0xFF70D69A);
  static const Color onSuccessDark = Color(0xFF092E1C);
  static const Color successContainerDark = Color(0xFF153B2B);
  static const Color onSuccessContainerDark = Color(0xFFB7F0CC);
  static const Color warningDark = Color(0xFFFFB95C);
  static const Color onWarningDark = Color(0xFF3C2108);
  static const Color warningContainerDark = Color(0xFF4A3216);
  static const Color onWarningContainerDark = Color(0xFFFFD9A6);
  static const Color dangerDark = Color(0xFFFF9D96);
  static const Color onDangerDark = Color(0xFF4A1013);
  static const Color dangerContainerDark = Color(0xFF4A1F25);
  static const Color onDangerContainerDark = Color(0xFFFFDAD6);
  static const Color infoDark = Color(0xFF88B4FF);
  static const Color onInfoDark = Color(0xFF102A50);
  static const Color infoContainerDark = Color(0xFF162E4D);
  static const Color onInfoContainerDark = Color(0xFFD6E4FF);

  // Theme interaction states.
  static const Color lightHover = Color(0x0A1B3A6B);
  static const Color lightPressed = Color(0x141B3A6B);
  static const Color lightSelected = Color(0xFFE8EEFA);
  static const Color lightFocus = Color(0x801B3A6B);
  static const Color darkHover = Color(0x14B9C9E8);
  static const Color darkPressed = Color(0x1FB9C9E8);
  static const Color darkSelected = Color(0xFF1A2E4A);
  static const Color darkFocus = Color(0xB93A6BC4);
  static const Color disabledLight = Color(0xFF9CA3AF);
  static const Color disabledDark = Color(0xFF64748B);

  // 🟢🔴🧡 Semantic States
  static const Color successContainer = successBg;
  static const Color warningContainer = warningBg;
  static const Color dangerContainer = dangerBg;
  static const Color infoContainer = infoBg;

  // Compatibility surfaces used by later feature screens.
  static const Color lightBackground = Color(0xFFF6F7F9);
  static const Color lightSurface = white;
  static const Color darkBackground = Color(0xFF081421);
  static const Color darkSurface = navy900;
  static const Color darkSurfaceElevated = navy800;

  // Gradients
  static const universityCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy900, navy700],
  );

  static const goldGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [gold500, gold400],
  );

  static const goldTextGradient = LinearGradient(
    colors: [gold500, gold300, gold500],
    stops: [0.0, 0.5, 1.0],
  );
}
