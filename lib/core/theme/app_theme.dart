import 'package:flutter/material.dart';

import 'app_layout.dart';
import 'horus_glass_theme.dart';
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
    colorScheme: _scheme(false),
  );

  static ThemeData darkThemeFor(Locale locale) => _build(
    locale: locale,
    brightness: Brightness.dark,
    colorScheme: _scheme(true),
  );

  static ColorScheme _scheme(bool dark) {
    return ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: dark ? AppColors.gold500 : AppColors.navy600,
      onPrimary: dark ? AppColors.navy900 : AppColors.white,
      secondary: AppColors.gold500,
      onSecondary: AppColors.navy900,
      error: dark ? AppColors.gold500 : AppColors.gold900,
      onError: dark ? AppColors.navy900 : AppColors.white,
      surface: dark ? AppColors.darkSurface : AppColors.lightSurface,
      onSurface: dark ? AppColors.neutral100 : AppColors.neutral900,
      onSurfaceVariant: (dark ? AppColors.neutral100 : AppColors.neutral900)
          .withValues(alpha: .68),
      outline: (dark ? AppColors.neutral100 : AppColors.navy900).withValues(
        alpha: .18,
      ),
      outlineVariant: (dark ? AppColors.neutral100 : AppColors.navy900)
          .withValues(alpha: .10),
      primaryContainer: AppColors.gold500,
      onPrimaryContainer: AppColors.navy900,
      secondaryContainer: dark ? AppColors.navy900 : AppColors.lightBackground,
      onSecondaryContainer: dark ? AppColors.neutral100 : AppColors.neutral900,
      surfaceContainerHighest: dark
          ? AppColors.navy900
          : AppColors.lightBackground,
      inverseSurface: dark ? AppColors.lightSurface : AppColors.navy900,
      onInverseSurface: dark ? AppColors.neutral900 : AppColors.neutral100,
      inversePrimary: AppColors.gold500,
      surfaceTint: AppColors.transparent,
      shadow: AppColors.navy900,
      scrim: AppColors.navy950,
    );
  }

  static ThemeData _build({
    required Locale locale,
    required Brightness brightness,
    required ColorScheme colorScheme,
  }) {
    final isDark = brightness == Brightness.dark;
    final semantic = isDark
        ? HorusSemanticColors.dark
        : HorusSemanticColors.light;
    final glass = isDark ? HorusGlassTheme.dark : HorusGlassTheme.light;
    final outline = colorScheme.outlineVariant;
    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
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
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: glass.surface,
      dividerColor: outline,
      disabledColor: disabled,
      hoverColor: isDark ? AppColors.darkHover : AppColors.lightHover,
      focusColor: isDark ? AppColors.darkFocus : AppColors.lightFocus,
      splashColor: isDark ? AppColors.darkPressed : AppColors.lightPressed,
      extensions: <ThemeExtension<dynamic>>[semantic, glass],
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: colorScheme.onSurface, size: 24),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: glass.surface,
        surfaceTintColor: AppColors.transparent,
        shadowColor: AppColors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: outline, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(color: outline, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        horizontalTitleGap: AppSpacing.md,
        minVerticalPadding: AppSpacing.sm,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        iconColor: colorScheme.primary,
        selectedColor: colorScheme.tertiary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            AppLayout.minimumTouchTarget,
            AppLayout.buttonHeight,
          ),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? colorScheme.surfaceContainerHigh
            : colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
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
        height: 76,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        indicatorColor: AppColors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected
                ? (isDark ? AppColors.gold500 : AppColors.gold900)
                : colorScheme.onSurface,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (isDark ? AppColors.gold500 : AppColors.gold900)
                : colorScheme.onSurface,
            size: 24,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: background,
        indicatorColor: AppColors.gold500,
        selectedIconTheme: const IconThemeData(color: AppColors.navy900),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurface),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: AppColors.gold500,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: AppColors.neutral100,
        ),
        minWidth: 88,
        groupAlignment: -1,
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
        backgroundColor: glass.opaqueSurface,
        surfaceTintColor: AppColors.transparent,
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
        backgroundColor: glass.opaqueSurface,
        modalBackgroundColor: glass.opaqueSurface,
        surfaceTintColor: AppColors.transparent,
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
          return AppColors.transparent;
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
        horizontalMargin: AppSpacing.md,
        columnSpacing: AppSpacing.lg,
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
