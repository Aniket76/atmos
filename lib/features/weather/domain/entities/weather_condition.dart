import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/weather/domain/entities/condition_group.dart';

part 'weather_condition.freezed.dart';

/// What the sky is doing: an OpenWeather condition code with day or night.
@freezed
abstract class WeatherCondition with _$WeatherCondition {
  /// Creates a condition for [code] in [group].
  const factory({
    /// The OpenWeather condition code, for example `802`.
    required int code,

    /// The family of [code].
    required ConditionGroup group,

    /// Whether it is daytime. From the icon suffix (current weather) or
    /// `sys.pod` (forecast), so night icons and the clear-night tint work.
    required bool isDay,
  }) = _WeatherCondition;
}
