import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/units.dart';

/// Formats metric values in the user's units (D2).
///
/// The app always fetches metric and converts only here, so switching units
/// never triggers a fetch. Methods return the number only; the unit label
/// comes from ARB through the `…Unit` methods.
@immutable
class UnitFormatter {
  /// Creates a formatter for [units], with numbers written for [locale]
  /// (`AppLocalizations.localeName`).
  const new({required this.units, required this.locale});

  /// The unit system to show.
  final Units units;

  /// The locale numbers are written in.
  final String locale;

  /// A temperature in °C, rounded, in °C or °F. `-0` is shown as `0`.
  String temperature(double celsius) {
    final value = switch (units) {
      Units.metric => celsius,
      Units.imperial => celsius * 9 / 5 + 32,
    }.round();
    return NumberFormat.decimalPattern(locale).format(value == 0 ? 0 : value);
  }

  /// The label for [temperature].
  String temperatureUnit(AppLocalizations l10n) => switch (units) {
    Units.metric => l10n.unitCelsius,
    Units.imperial => l10n.unitFahrenheit,
  };

  /// A wind speed in m/s, rounded, in km/h or mph.
  String windSpeed(double metresPerSecond) {
    final value = switch (units) {
      Units.metric => metresPerSecond * 3.6,
      Units.imperial => metresPerSecond * 2.236936,
    }.round();
    return NumberFormat.decimalPattern(locale).format(value);
  }

  /// The label for [windSpeed].
  String windUnit(AppLocalizations l10n) => switch (units) {
    Units.metric => l10n.unitKmh,
    Units.imperial => l10n.unitMph,
  };

  /// A pressure in hPa: a whole number, or inHg with two decimals.
  String pressure(int hectopascals) => switch (units) {
    Units.metric => NumberFormat.decimalPattern(locale).format(hectopascals),
    Units.imperial => NumberFormat(
      '0.00',
      locale,
    ).format(hectopascals * 0.0295299830714),
  };

  /// The label for [pressure].
  String pressureUnit(AppLocalizations l10n) => switch (units) {
    Units.metric => l10n.unitHpa,
    Units.imperial => l10n.unitInHg,
  };

  /// A visibility in metres, in km or mi. One decimal under 10, else whole.
  String visibility(int metres) {
    final value = switch (units) {
      Units.metric => metres / 1000,
      Units.imperial => metres / 1609.344,
    };
    final pattern = value < 10 ? '0.#' : '0';
    return NumberFormat(pattern, locale).format(value);
  }

  /// The label for [visibility].
  String visibilityUnit(AppLocalizations l10n) => switch (units) {
    Units.metric => l10n.unitKm,
    Units.imperial => l10n.unitMi,
  };

  /// A percentage, rounded to a whole number.
  String percent(num value) =>
      NumberFormat.decimalPattern(locale).format(value.round());

  /// A chance of precipitation, 0–1, as a whole percentage.
  static int popPercent(double pop) => (pop * 100).round();
}
