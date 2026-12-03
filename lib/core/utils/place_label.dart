import 'package:weather_app/core/l10n/l10n.dart';

/// Builds the "State, Country" line under a city name.
///
/// Takes plain values, not a `City`, so `core` stays free of features.
abstract final class PlaceLabel {
  /// "State, Country", or just the country code when there is no state.
  ///
  /// The country is the ISO code, not a name (spec Q1: no name table). An
  /// empty [state] counts as none: the API sometimes sends it, and it would
  /// otherwise render ", IN".
  static String of({
    required String? state,
    required String country,
    required AppLocalizations l10n,
  }) => state == null || state.isEmpty
      ? country
      : l10n.placeStateCountry(state: state, country: country);
}
