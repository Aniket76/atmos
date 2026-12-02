import 'package:weather_app/gen/assets.gen.dart';

/// Maps an OpenWeather condition code to its Atmos weather icon
/// (DESIGN.md §3.8).
///
/// Pure: same input, same icon. Codes are grouped by hundreds, as OpenWeather
/// defines them (2xx thunderstorm, 3xx drizzle, …). Only clear and partly
/// cloudy have night variants.
abstract final class WeatherIconMapper {
  /// The icon for [code], using the night variant when [isDay] is false.
  ///
  /// An unknown code falls back to `clouds`: a neutral
  /// icon is better than a blank space if OpenWeather adds a code.
  static SvgGenImage iconFor({required int code, required bool isDay}) {
    final icons = Assets.icons.weather;
    return switch (code) {
      >= 200 && < 300 => icons.thunderstorm,
      >= 300 && < 400 => icons.drizzle,
      >= 500 && < 600 => icons.rain,
      >= 600 && < 700 => icons.snow,
      >= 700 && < 800 => icons.mist,
      800 => isDay ? icons.clearDay : icons.clearNight,
      801 || 802 => isDay ? icons.partlyCloudyDay : icons.partlyCloudyNight,
      803 || 804 => icons.clouds,
      _ => icons.clouds,
    };
  }
}
