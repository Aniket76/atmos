import 'package:flutter/material.dart';
import 'package:weather_app/gen/fonts.gen.dart';

/// Atmos type scale (DESIGN.md §3.4).
///
/// Display and numerals use Anek Latin, text and UI use Mukta. Every style
/// carries [fontFamilyFallback] so Hindi never drops to a system font. Styles
/// that fit a Material slot are exposed through [buildTextTheme]; the two
/// temperature styles have no slot and are used directly.
abstract final class AppTextStyles {
  /// Fallback chain on every style: both families cover Devanagari.
  static const List<String> fontFamilyFallback = [
    FontFamily.anekDevanagari,
    FontFamily.mukta,
  ];

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// `temp-hero`, Anek 96/96 500, -2: the hero temperature. Tabular figures.
  static const TextStyle tempHero = TextStyle(
    fontFamily: FontFamily.anekLatin,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 96,
    height: 96 / 96,
    fontWeight: FontWeight.w500,
    letterSpacing: -2,
    fontFeatures: _tabular,
  );

  /// `temp-lg`, Anek 40/44 500, -0.5: tablet secondary temps, large numerals.
  /// Tabular figures.
  static const TextStyle tempLarge = TextStyle(
    fontFamily: FontFamily.anekLatin,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 40,
    height: 44 / 40,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.5,
    fontFeatures: _tabular,
  );

  /// `temp-tile`, Anek 28/32 500, -0.25: the favourite tile temperature.
  /// Tabular figures.
  static const TextStyle tempTile = TextStyle(
    fontFamily: FontFamily.anekLatin,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 28,
    height: 32 / 28,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.25,
    fontFeatures: _tabular,
  );

  /// `display`, Anek 34/40 600, -0.5 → `displaySmall`.
  static const TextStyle display = TextStyle(
    fontFamily: FontFamily.anekLatin,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
  );

  /// `headline`, Anek 26/32 600, -0.25 → `headlineSmall`.
  static const TextStyle headline = TextStyle(
    fontFamily: FontFamily.anekLatin,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 26,
    height: 32 / 26,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
  );

  /// `title-lg`, Mukta 20/28 600 → `titleLarge`.
  static const TextStyle titleLarge = TextStyle(
    fontFamily: FontFamily.mukta,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  /// `title`, Mukta 17/24 600 → `titleMedium`.
  static const TextStyle title = TextStyle(
    fontFamily: FontFamily.mukta,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  /// `body-lg`, Mukta 16/24 400 → `bodyLarge`.
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: FontFamily.mukta,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// `body`, Mukta 14/20 400 → `bodyMedium`.
  static const TextStyle body = TextStyle(
    fontFamily: FontFamily.mukta,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// `label`, Mukta 14/20 600, 0.1 → `labelLarge`.
  static const TextStyle label = TextStyle(
    fontFamily: FontFamily.mukta,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  /// `caption`, Mukta 12/16 500, 0.2 → `bodySmall`.
  static const TextStyle caption = TextStyle(
    fontFamily: FontFamily.mukta,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
  );

  /// `overline`, Mukta 11/16 700, 0.8 → `labelSmall`.
  ///
  /// Uppercase is applied in the English ARB string, not here, because Hindi
  /// section headers are written in sentence form.
  static const TextStyle overline = TextStyle(
    fontFamily: FontFamily.mukta,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );

  /// The Material [TextTheme] for [scheme], with every slot in Atmos fonts
  /// and coloured `ink` (`onSurface`).
  ///
  /// Slots the Atmos scale doesn't name keep Material 3 sizes but switch to
  /// Mukta, so nothing in the app falls back to Roboto / SF.
  static TextTheme buildTextTheme(ColorScheme scheme) {
    final base = Typography.englishLike2021.apply(
      fontFamily: FontFamily.mukta,
      fontFamilyFallback: fontFamilyFallback,
    );
    return base
        .merge(
          const TextTheme(
            displaySmall: display,
            headlineSmall: headline,
            titleLarge: titleLarge,
            titleMedium: title,
            bodyLarge: bodyLarge,
            bodyMedium: body,
            bodySmall: caption,
            labelLarge: label,
            labelSmall: overline,
          ),
        )
        .apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
          decorationColor: scheme.onSurface,
        );
  }
}
