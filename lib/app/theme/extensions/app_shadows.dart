import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_palette.dart';

/// Atmos elevation tokens (DESIGN.md §3.7). Read via `context.shadows`.
///
/// The UI is flat by default (cards are `surface` on `bg` with a 1 dp
/// border); shadows are only for things that float.
@immutable
class AppShadows extends ThemeExtension<AppShadows> {
  /// Creates a set of shadows. Use [light] or [dark] instead of building one
  /// by hand.
  const new({required this.float, required this.sheet});

  /// Light theme shadows.
  static const light = AppShadows(
    float: [
      BoxShadow(
        color: AppPalette.shadowFloatLight,
        offset: Offset(0, 4),
        blurRadius: 16,
      ),
    ],
    sheet: [
      BoxShadow(
        color: AppPalette.shadowSheetLight,
        offset: Offset(0, -8),
        blurRadius: 24,
      ),
    ],
  );

  /// Dark theme shadows.
  static const dark = AppShadows(
    float: [
      BoxShadow(
        color: AppPalette.shadowFloatDark,
        offset: Offset(0, 4),
        blurRadius: 16,
      ),
    ],
    sheet: [
      BoxShadow(
        color: AppPalette.shadowSheetDark,
        offset: Offset(0, -8),
        blurRadius: 24,
      ),
    ],
  );

  /// `shadow-float`: snackbar, favourite tile while dragging.
  final List<BoxShadow> float;

  /// `shadow-sheet`: bottom sheets.
  final List<BoxShadow> sheet;

  @override
  AppShadows copyWith({List<BoxShadow>? float, List<BoxShadow>? sheet}) {
    return AppShadows(float: float ?? this.float, sheet: sheet ?? this.sheet);
  }

  @override
  AppShadows lerp(covariant ThemeExtension<AppShadows>? other, double t) {
    if (other is! AppShadows) return this;
    return AppShadows(
      float: BoxShadow.lerpList(float, other.float, t)!,
      sheet: BoxShadow.lerpList(sheet, other.sheet, t)!,
    );
  }
}
