import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:weather_app/features/weather/data/models/air_pollution_dto.dart';
import 'package:weather_app/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_app/features/weather/data/models/forecast_response_dto.dart';

part 'weather_api.g.dart';

/// OpenWeather's weather endpoints.
///
/// The base URL, `appid` and `units=metric` come from core's `Dio` and its
/// `ApiKeyInterceptor`; `lang` is never sent (D3).
@lazySingleton
@RestApi()
abstract class WeatherApi {
  /// Creates the client on the shared [dio].
  @factoryMethod
  factory(Dio dio) = _WeatherApi;

  /// Current weather at [lat], [lon].
  @GET('/data/2.5/weather')
  Future<CurrentWeatherDto> current(
    @Query('lat') double lat,
    @Query('lon') double lon,
  );

  /// The 5-day forecast in 3-hour steps at [lat], [lon].
  @GET('/data/2.5/forecast')
  Future<ForecastResponseDto> forecast(
    @Query('lat') double lat,
    @Query('lon') double lon,
  );

  /// Air quality at [lat], [lon].
  @GET('/data/2.5/air_pollution')
  Future<AirPollutionDto> airPollution(
    @Query('lat') double lat,
    @Query('lon') double lon,
  );
}
