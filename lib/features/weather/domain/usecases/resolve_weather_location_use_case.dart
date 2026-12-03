import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/location/domain/usecases/get_current_position_use_case.dart';
import 'package:weather_app/features/settings/domain/usecases/get_home_city_use_case.dart';
import 'package:weather_app/features/weather/domain/entities/location_source.dart';

/// Decides where Home gets its location from: GPS when it works, otherwise
/// the saved home city, otherwise nothing. It never prompts for permission.
@injectable
class ResolveWeatherLocation {
  /// Creates the use case.
  const new(this._getCurrentPosition, this._getHomeCity);

  final GetCurrentPosition _getCurrentPosition;
  final GetHomeCity _getHomeCity;

  /// The location to show weather for.
  Future<LocationSource> call() async {
    switch (await _getCurrentPosition()) {
      case Success(:final value):
        return LocationSource.device(value);
      case Err():
        break;
    }
    return switch (await _getHomeCity()) {
      Success(value: final City city) => LocationSource.homeCity(city),
      Success(value: null) || Err() => const LocationSource.none(),
    };
  }
}
