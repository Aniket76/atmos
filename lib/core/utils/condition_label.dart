import 'package:weather_app/core/l10n/l10n.dart';

/// The localized name of a weather condition (D3).
///
/// Always built from our own ARB strings by condition code, never from
/// OpenWeather's `description`, so switching language never needs a fetch.
abstract final class ConditionLabel {
  /// The label for OpenWeather condition [code]. An unknown code reads as
  /// cloudy, like the icon and tint do.
  static String of(int code, AppLocalizations l10n) => switch (code) {
    >= 200 && < 300 => l10n.condThunderstorm,
    >= 300 && < 400 => l10n.condDrizzle,
    502 || 503 || 504 || 522 || 531 => l10n.condHeavyRain,
    >= 500 && < 600 => l10n.condRain,
    >= 600 && < 700 => l10n.condSnow,
    701 => l10n.condMist,
    711 => l10n.condSmoke,
    721 => l10n.condHaze,
    731 || 751 || 761 || 762 => l10n.condDust,
    741 => l10n.condFog,
    // Squalls and tornado have no label of their own; thunderstorm is the
    // nearest storm wording.
    771 || 781 => l10n.condThunderstorm,
    800 => l10n.condClear,
    801 || 802 => l10n.condPartlyCloudy,
    _ => l10n.condCloudy,
  };
}
