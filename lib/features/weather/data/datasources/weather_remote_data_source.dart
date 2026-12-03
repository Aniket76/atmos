import 'package:injectable/injectable.dart';
import 'package:weather_app/core/network/guard_request.dart';
import 'package:weather_app/features/weather/data/datasources/weather_api.dart';
import 'package:weather_app/features/weather/data/models/air_pollution_dto.dart';
import 'package:weather_app/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_response_dto.dart';

/// Calls the weather endpoints and throws typed `AppException`s, so nothing
/// above it sees a `DioException`.
@lazySingleton
class WeatherRemoteDataSource {
  /// Creates a data source on [_api].
  new(this._api);

  final WeatherApi _api;

  /// Current weather at [lat], [lon].
  Future<CurrentWeatherDto> current(double lat, double lon) =>
      guardRequest(() => _api.current(lat, lon));

  /// The forecast at [lat], [lon].
  Future<ForecastResponseDto> forecast(double lat, double lon) =>
      guardRequest(() => _api.forecast(lat, lon));

  /// Air quality at [lat], [lon].
  Future<AirPollutionDto> airPollution(double lat, double lon) =>
      guardRequest(() => _api.airPollution(lat, lon));
}
