import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/app_colors.dart';
import 'package:weather_app/app/theme/extensions/app_shadows.dart';
import 'package:weather_app/app/theme/extensions/aqi_colors.dart';
import 'package:weather_app/app/theme/extensions/condition_colors.dart';
import 'package:weather_app/app/theme/tokens/app_palette.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/app/theme/tokens/app_typography.dart';

/// The Atmos [ThemeData] for light and dark (DESIGN.md §4).
///
/// Component themes are set here so widgets stay token-free: a plain
/// `FilledButton`, `Card` or `TextField` already looks like Atmos.
abstract final class AppTheme {
  /// The light theme.
  static ThemeData light() => _build(
    scheme: lightScheme,
    colors: AppColors.light,
    conditions: ConditionColors.light,
    aqi: AqiColors.light,
    shadows: AppShadows.light,
  );

  /// The dark theme.
  static ThemeData dark() => _build(
    scheme: darkScheme,
    colors: AppColors.dark,
    conditions: ConditionColors.dark,
    aqi: AqiColors.dark,
    shadows: AppShadows.dark,
  );

  /// Material 3 slots mapped to Atmos tokens (DESIGN.md §4.2), light.
  ///
  /// Atmos has a single accent, so the secondary slots reuse primary: that
  /// keeps Material defaults (for example the navigation indicator, which
  /// reads `secondaryContainer`) on-palette.
  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.primaryLight,
    onPrimary: AppPalette.onPrimaryLight,
    primaryContainer: AppPalette.primaryContainerLight,
    onPrimaryContainer: AppPalette.onPrimaryContainerLight,
    secondary: AppPalette.primaryLight,
    onSecondary: AppPalette.onPrimaryLight,
    secondaryContainer: AppPalette.primaryContainerLight,
    onSecondaryContainer: AppPalette.onPrimaryContainerLight,
    error: AppPalette.dangerLight,
    onError: AppPalette.onDangerLight,
    surface: AppPalette.bgLight,
    onSurface: AppPalette.inkLight,
    onSurfaceVariant: AppPalette.inkMutedLight,
    surfaceContainerLowest: AppPalette.surfaceLight,
    surfaceContainerLow: AppPalette.surfaceLight,
    surfaceContainer: AppPalette.surface2Light,
    surfaceContainerHigh: AppPalette.surface3Light,
    surfaceContainerHighest: AppPalette.surface3Light,
    outline: AppPalette.borderStrongLight,
    outlineVariant: AppPalette.borderLight,
    scrim: AppPalette.scrimLight,
    inverseSurface: AppPalette.inkLight,
    onInverseSurface: AppPalette.bgLight,
    inversePrimary: AppPalette.primaryDark,
    // Flat UI: no elevation tint anywhere.
    surfaceTint: Color(0x00000000),
  );

  /// Material 3 slots mapped to Atmos tokens (DESIGN.md §4.2), dark.
  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppPalette.primaryDark,
    onPrimary: AppPalette.onPrimaryDark,
    primaryContainer: AppPalette.primaryContainerDark,
    onPrimaryContainer: AppPalette.onPrimaryContainerDark,
    secondary: AppPalette.primaryDark,
    onSecondary: AppPalette.onPrimaryDark,
    secondaryContainer: AppPalette.primaryContainerDark,
    onSecondaryContainer: AppPalette.onPrimaryContainerDark,
    error: AppPalette.dangerDark,
    onError: AppPalette.onDangerDark,
    surface: AppPalette.bgDark,
    onSurface: AppPalette.inkDark,
    onSurfaceVariant: AppPalette.inkMutedDark,
    surfaceContainerLowest: AppPalette.surfaceDark,
    surfaceContainerLow: AppPalette.surfaceDark,
    surfaceContainer: AppPalette.surface2Dark,
    surfaceContainerHigh: AppPalette.surface3Dark,
    surfaceContainerHighest: AppPalette.surface3Dark,
    outline: AppPalette.borderStrongDark,
    outlineVariant: AppPalette.borderDark,
    scrim: AppPalette.scrimDark,
    inverseSurface: AppPalette.inkDark,
    onInverseSurface: AppPalette.bgDark,
    inversePrimary: AppPalette.primaryLight,
    surfaceTint: Color(0x00000000),
  );

  /// Height of the bottom navigation bar (DESIGN.md §4.3).
  static const double navigationBarHeight = 72;

  /// Size of the bottom-sheet drag handle (Option sheet component).
  static const Size dragHandleSize = Size(32, 4);

  /// Size of the navigation indicator pill.
  static const Size navigationIndicatorSize = Size(64, 32);

  /// Opacity of the focus overlay on list tiles, cards and other ink
  /// (DESIGN.md §7).
  static const double focusOverlayOpacity = 0.12;

  /// Width of the keyboard focus ring (DESIGN.md §7).
  static const double focusRingWidth = 2;

  // DESIGN.md §7: a visible 2 dp primary ring on keyboard focus, drawn
  // outside the shape so it never covers the label.
  static WidgetStateProperty<BorderSide?> _focusSide(
    ColorScheme scheme, {
    BorderSide? otherwise,
  }) => WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.focused)
        ? BorderSide(
            color: scheme.primary,
            width: focusRingWidth,
            strokeAlign: BorderSide.strokeAlignOutside,
          )
        : otherwise,
  );

  static ThemeData _build({
    required ColorScheme scheme,
    required AppColors colors,
    required ConditionColors conditions,
    required AqiColors aqi,
    required AppShadows shadows,
  }) {
    final text = AppTextStyles.buildTextTheme(scheme);
    const minTapTarget = Size(AppSpacing.s12, AppSpacing.s12);
    const buttonPadding = EdgeInsets.symmetric(horizontal: AppSpacing.s6);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      focusColor: scheme.primary.withValues(alpha: focusOverlayOpacity),
      dividerColor: scheme.outlineVariant,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      extensions: [colors, conditions, aqi, shadows],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minTapTarget,
          padding: buttonPadding,
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ).copyWith(side: _focusSide(scheme)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              minimumSize: minTapTarget,
              padding: buttonPadding,
              shape: const StadiumBorder(),
              foregroundColor: scheme.primary,
              textStyle: text.labelLarge,
            ).copyWith(
              side: _focusSide(
                scheme,
                otherwise: BorderSide(color: scheme.outline),
              ),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minTapTarget,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
          shape: const StadiumBorder(),
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge,
        ).copyWith(side: _focusSide(scheme)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(side: _focusSide(scheme)),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.borderLg,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: navigationBarHeight,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => _navLabel(text, scheme, states),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => _navIcon(scheme, states),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        labelType: NavigationRailLabelType.all,
        selectedLabelTextStyle: _navLabel(text, scheme, {WidgetState.selected}),
        unselectedLabelTextStyle: _navLabel(text, scheme, const {}),
        selectedIconTheme: _navIcon(scheme, {WidgetState.selected}),
        unselectedIconTheme: _navIcon(scheme, const {}),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        modalBackgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: scheme.scrim,
        elevation: 0,
        modalElevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
        showDragHandle: true,
        dragHandleColor: scheme.outline,
        dragHandleSize: dragHandleSize,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        barrierColor: scheme.scrim,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.borderLg),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.borderFull,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.borderFull,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderFull,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderFull,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderFull,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 56,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHigh,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : scheme.outline,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.outline,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainer,
        circularTrackColor: Colors.transparent,
      ),
    );
  }

  /// Nav labels: `caption` size; selected is `ink` bold, unselected
  /// `ink-muted` (Navigation component).
  static TextStyle? _navLabel(
    TextTheme text,
    ColorScheme scheme,
    Set<WidgetState> states,
  ) {
    final selected = states.contains(WidgetState.selected);
    return text.bodySmall?.copyWith(
      color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    );
  }

  static IconThemeData _navIcon(ColorScheme scheme, Set<WidgetState> states) {
    final selected = states.contains(WidgetState.selected);
    return IconThemeData(
      size: 24,
      color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
    );
  }
}
