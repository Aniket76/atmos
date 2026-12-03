import 'package:weather_app/app/theme/extensions/condition_tint.dart';

/// Maps an OpenWeather condition code to its tint (DESIGN.md §3.2).
///
/// Takes a code, not the weather feature's `ConditionGroup`, so core imports
/// no feature.
abstract final class ConditionTintMapper {
  /// The tint key for [code]. Clear sky has a day and a night tint; unknown
  /// codes and every cloud level use clouds.
  static ConditionTintKey keyFor({required int code, required bool isDay}) =>
      switch (code) {
        >= 200 && < 300 => ConditionTintKey.thunder,
        >= 300 && < 400 => ConditionTintKey.drizzle,
        >= 500 && < 600 => ConditionTintKey.rain,
        >= 600 && < 700 => ConditionTintKey.snow,
        >= 700 && < 800 => ConditionTintKey.atmosphere,
        800 => isDay ? ConditionTintKey.clearDay : ConditionTintKey.clearNight,
        _ => ConditionTintKey.clouds,
      };
}
