import 'package:flutter/material.dart';

import 'app_layout.dart';
import 'app_colors.dart';
import 'app_shadows.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';
import 'horus_theme_extensions.dart';

/// Canonical Material 3 theme factory. Legacy getters remain for consumers
/// which still request a theme without supplying the active locale.
abstract final class AppTheme {
  static ThemeData get lightTheme => lightThemeFor(const Locale('ar'));
  static ThemeData get darkTheme => darkThemeFor(const Locale('ar'));

  static ThemeData lightThemeFor(Locale locale) => _build(
    locale: locale,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: AppColors.navy600,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.navy100,
      onPrimaryContainer: AppColors.navy800,
      secondary: AppColors.navy500,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.navy050,
      onSecondaryContainer: AppColors.navy800,
      tertiary: AppColors.gold600,
      onTertiary: AppColors.navy950,
      tertiaryContainer: AppColors.gold100,
      onTertiaryContainer: AppColors.gold700,
      error: AppColors.danger,
      onError: AppColors.white,
      errorContainer: AppColors.dangerBg,
      onErrorContainer: AppColors.onDangerBg,
      surface: AppColors.white,
      onSurface: AppColors.neutral900,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.navy050,
      surfaceContainer: AppColors.neutral050,
      surfaceContainerHigh: AppColors.neutral100,
      surfaceContainerHighest: AppColors.neutral200,
      onSurfaceVariant: AppColors.neutral700,
      outline: AppColors.neutral400,
      outlineVariant: AppColors.neutral200,
      shadow: Color(0xFF0A1730),
      scrim: Color(0x990A1730),
      surfaceTint: AppColors.navy600,
    ),
  );

  static ThemeData darkThemeFor(Locale locale) => _build(
    locale: locale,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.navy300,
      onPrimary: AppColors.navy950,
      primaryContainer: Color(0xFF203B62),
      onPrimaryContainer: Color(0xFFD6E4FF),
      secondary: AppColors.navy300,
      onSecondary: AppColors.navy950,
      secondaryContainer: AppColors.darkSelected,
      onSecondaryContainer: Color(0xFFD6E4FF),
      tertiary: AppColors.gold400,
      onTertiary: AppColors.navy950,
      tertiaryContainer: Color(0xFF45350F),
      onTertiaryContainer: Color(0xFFFFE7A5),
      error: AppColors.dangerDark,
      onError: AppColors.onDangerDark,
      errorContainer: AppColors.dangerContainerDark,
      onErrorContainer: AppColors.onDangerContainerDark,
      surface: AppColors.navy900,
      onSurface: Color(0xFFF1F5F9),
      surfaceContainerLowest: AppColors.navy950,
      surfaceContainerLow: Color(0xFF0D1D33),
      surfaceContainer: AppColors.navy900,
      surfaceContainerHigh: AppColors.navy800,
      surfaceContainerHighest: Color(0xFF1A3150),
      onSurfaceVariant: Color(0xFFC5D3E5),
      outline: Color(0xFF71849F),
      outlineVariant: Color(0xFF344761),
      shadow: Color(0xFF000000),
      scrim: Color(0xB3000000),
      surfaceTint: AppColors.navy400,
    ),
  );

  static ThemeData _build({
    required Locale locale,
    required Brightness brightness,
    required ColorScheme colorScheme,
  }) {
    final isDark = brightness == Brightness.dark;
    final semantic = isDark
        ? HorusSemanticColors.dark
        : HorusSemanticColors.light;
    final outline = colorScheme.outlineVariant;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    final textTheme = AppTextStyles.forLocale(locale).apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );
    final disabled = isDark ? AppColors.disabledDark : AppColors.disabledLight;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      primaryColor: colorScheme.primary,
      scaffoldBackgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      canvasColor: isDark ? AppColors.navy950 : AppColors.white,
      cardColor: colorScheme.surface,
      dividerColor: outline,
      disabledColor: disabled,
      hoverColor: isDark ? AppColors.darkHover : AppColors.lightHover,
      focusColor: isDark ? AppColors.darkFocus : AppColors.lightFocus,
      splashColor: isDark ? AppColors.darkPressed : AppColors.lightPressed,
      extensions: <ThemeExtension<dynamic>>[semantic],
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        iconTheme: IconThemeData(color: colorScheme.onSurface, size: 24),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: outline, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(color: outline, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? colorScheme.surfaceContainerHigh
            : colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        labelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        prefixIconColor: colorScheme.primary,
        suffixIconColor: colorScheme.onSurfaceVariant,
        border: _inputBorder(outline),
        enabledBorder: _inputBorder(outline),
        focusedBorder: _inputBorder(colorScheme.primary, width: 2),
        errorBorder: _inputBorder(colorScheme.error),
        focusedErrorBorder: _inputBorder(colorScheme.error, width: 2),
        disabledBorder: _inputBorder(disabled.withValues(alpha: 0.55)),
        errorStyle: textTheme.bodySmall?.copyWith(
          color: colorScheme.error,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: colorScheme.onPrimary,
          backgroundColor: colorScheme.primary,
          disabledForegroundColor: disabled,
          disabledBackgroundColor: colorScheme.surfaceContainerHigh,
          minimumSize: const Size(
            AppLayout.minimumTouchTarget,
            AppLayout.buttonHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: buttonShape,
          elevation: 0,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          disabledForegroundColor: disabled,
          minimumSize: const Size(
            AppLayout.minimumTouchTarget,
            AppLayout.buttonHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          side: BorderSide(color: outline),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          disabledForegroundColor: disabled,
          minimumSize: const Size.square(AppLayout.minimumTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colorScheme.onSurfaceVariant,
          minimumSize: const Size.square(AppLayout.minimumTouchTarget),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: const CircleBorder(),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: colorScheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected
                ? colorScheme.onSecondaryContainer
                : colorScheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.secondaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.primary),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.primary,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        minWidth: 88,
        groupAlignment: 0,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
        indicatorColor: colorScheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: outline,
        overlayColor: WidgetStatePropertyAll(
          isDark ? AppColors.darkPressed : AppColors.lightPressed,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 0 : 3,
        shadowColor: AppShadows.level3.first.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        modalBackgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        modalElevation: isDark ? 0 : 3,
        showDragHandle: true,
        dragHandleColor: colorScheme.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.navy800 : AppColors.navy900,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.white,
        ),
        actionTextColor: AppColors.gold300,
        disabledActionTextColor: AppColors.disabledDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabled;
          if (states.contains(WidgetState.selected)) return colorScheme.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(colorScheme.onPrimary),
        side: BorderSide(color: outline, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabled;
          return states.contains(WidgetState.selected)
              ? colorScheme.primary
              : colorScheme.onSurfaceVariant;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabled;
          return states.contains(WidgetState.selected)
              ? colorScheme.onPrimary
              : colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.surfaceContainerHighest;
          }
          return states.contains(WidgetState.selected)
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStatePropertyAll(outline),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.secondaryContainer,
        disabledColor: colorScheme.surfaceContainerHigh,
        side: BorderSide(color: outline),
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.surfaceContainerHighest,
        circularTrackColor: colorScheme.surfaceContainerHighest,
        refreshBackgroundColor: colorScheme.surface,
      ),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
        dataTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        headingRowColor: WidgetStatePropertyAll(
          colorScheme.surfaceContainerLow,
        ),
        dividerThickness: 1,
        horizontalMargin: AppSpacing.lg,
        columnSpacing: AppSpacing.xxl,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.navy700 : AppColors.neutral900,
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: AppColors.white),
        waitDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );
}
