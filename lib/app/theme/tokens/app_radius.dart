import 'package:flutter/painting.dart';

/// Atmos corner radii (DESIGN.md §3.6), as raw values and ready-made
/// [BorderRadius] helpers.
abstract final class AppRadius {
  /// 8: chips, icon wells, skeleton bones.
  static const double sm = 8;

  /// 12: inputs, list cards, detail tiles, snackbars.
  static const double md = 12;

  /// 20: section cards (hourly, daily, details, AQI), dialogs.
  static const double lg = 20;

  /// 28: hero card, bottom-sheet top corners.
  static const double xl = 28;

  /// Fully rounded: buttons, pills, search field, nav indicator.
  static const double full = 999;

  /// All corners [sm].
  static const BorderRadius borderSm = BorderRadius.all(Radius.circular(sm));

  /// All corners [md].
  static const BorderRadius borderMd = BorderRadius.all(Radius.circular(md));

  /// All corners [lg].
  static const BorderRadius borderLg = BorderRadius.all(Radius.circular(lg));

  /// All corners [xl].
  static const BorderRadius borderXl = BorderRadius.all(Radius.circular(xl));

  /// All corners [full].
  static const BorderRadius borderFull = BorderRadius.all(
    Radius.circular(full),
  );

  /// Top corners [xl], for bottom sheets.
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}
