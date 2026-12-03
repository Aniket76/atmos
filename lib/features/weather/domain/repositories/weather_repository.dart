import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/weather_snapshot.dart';

/// Weather for a place, from the cache or the network.
abstract interface class WeatherRepository {
  /// The cached snapshot for [coordinates]' D7 key, or null when none.
  Future<Result<WeatherSnapshot?>> getCached(Coordinates coordinates);

  /// Current weather, forecast and air quality for [city], fetched in
  /// parallel and cached under [city]'s coordinates (D7).
  Future<Result<WeatherSnapshot>> fetch(City city);

  /// Deletes every cached snapshot. Favourites, recent searches and settings
  /// are not touched.
  Future<Result<void>> clearCache();
}
