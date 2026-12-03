import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';

part 'weather_snapshot.freezed.dart';

/// What the repository stores and returns, as fetched.
///
/// `WeatherBundle.assemble` turns it into what the UI shows for a given
/// `now`.
@freezed
abstract class WeatherSnapshot with _$WeatherSnapshot {
  /// Creates a snapshot fetched at [fetchedAt].
  const factory({
    /// The place the weather is for.
    required City city,

    /// Weather right now.
    required CurrentWeather current,

    /// Every 3-hour slot the API returned, in UTC.
    required List<ForecastSlot> forecast,

    /// When the data was fetched, in UTC.
    required DateTime fetchedAt,

    /// Air quality, or null when it could not be fetched.
    AirQuality? airQuality,
  }) = _WeatherSnapshot;
}
