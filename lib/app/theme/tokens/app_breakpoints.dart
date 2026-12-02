import 'package:weather_app/app/theme/tokens/app_spacing.dart';

/// Width classes from DESIGN.md §3.10. Layout branches on these, never on
/// `Platform`.
enum WindowSizeClass {
  /// Phone, < 600: bottom `NavigationBar`, single column.
  compact,

  /// Small tablet, 600–839: `NavigationRail`, centred 640 column.
  medium,

  /// Tablet, ≥ 840: `NavigationRail` and the two-pane weather view.
  expanded,
}

/// Atmos layout breakpoints and the values that change with them.
///
/// Use with `LayoutBuilder` (or `MediaQuery.sizeOf`) and pass the available
/// width to [windowSizeOf].
abstract final class AppBreakpoints {
  /// Lower bound of [WindowSizeClass.medium].
  static const double medium = 600;

  /// Lower bound of [WindowSizeClass.expanded].
  static const double expanded = 840;

  /// From this width the navigation rail shows labels (extended).
  static const double railExtended = 1200;

  /// Maximum content width of the single column on medium screens and of the
  /// pushed routes on tablets.
  static const double maxContentWidth = 640;

  /// Gap between the two panes on expanded screens.
  static const double paneGutter = AppSpacing.s6;

  /// The size class for an available [width] in logical pixels.
  static WindowSizeClass windowSizeOf(double width) {
    if (width >= expanded) return WindowSizeClass.expanded;
    if (width >= medium) return WindowSizeClass.medium;
    return WindowSizeClass.compact;
  }

  /// Whether the navigation rail should be extended at [width].
  static bool isRailExtended(double width) => width >= railExtended;

  /// Horizontal page padding for a size class: 16 / 24 / 32.
  static double pagePadding(WindowSizeClass sizeClass) {
    return switch (sizeClass) {
      WindowSizeClass.compact => AppSpacing.s4,
      WindowSizeClass.medium => AppSpacing.s6,
      WindowSizeClass.expanded => AppSpacing.s8,
    };
  }
}
