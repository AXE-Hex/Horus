import 'app_spacing.dart';

/// Shared dimensions; reading/form bounds are independent of workspace width.
abstract final class AppLayout {
  static int columnsFor(
    double availableWidth, {
    double minimumWidth = 320,
    double gap = AppSpacing.gridSpacing,
    int maximumColumns = 6,
  }) => ((availableWidth + gap) / (minimumWidth + gap)).floor().clamp(
    1,
    maximumColumns,
  );

  static const formWidth = 480.0;
  static const readingWidth = 760.0;
  static const pageWidth = 1200.0;
  static const largePageWidth = 1600.0;
  static const minimumTouchTarget = 44.0;
  static const buttonHeight = 48.0;
  static const sidebarWidth = 224.0;
  static const collapsedSidebarWidth = 72.0;
  static const railWidth = 88.0;
  static const navigationHeight = 72.0;
  static const detailPanelWidth = 420.0;
  static const minimumCardWidth = 280.0;
}
