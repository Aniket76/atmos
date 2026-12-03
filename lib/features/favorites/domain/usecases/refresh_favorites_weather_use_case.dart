import 'dart:collection';

import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
// Domain to domain: favourites reuse weather's fetch instead of a second one.
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/usecases/fetch_weather_use_case.dart';

/// Fetches fresh weather for every favourite at once.
///
/// Each city's outcome is its own `Result`, so one failure never hides the
/// others. At most 10 cities (D6), so a full refresh stays within the
/// free-plan quota.
@injectable
class RefreshFavoritesWeather {
  /// Creates the use case.
  const new(this._fetchWeather);

  final FetchWeather _fetchWeather;

  /// One entry per city in [cities], in input order. A duplicated city is
  /// fetched once.
  Future<Map<City, Result<WeatherBundle>>> call(List<City> cities) async {
    final unique = LinkedHashSet<City>.of(cities).toList();
    final results = await Future.wait([
      for (final city in unique) _fetchWeather(city),
    ]);
    return LinkedHashMap.fromIterables(unique, results);
  }
}
