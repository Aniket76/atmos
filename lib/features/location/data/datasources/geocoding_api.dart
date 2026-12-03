import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import 'package:weather_app/features/location/data/models/city_dto.dart';

part 'geocoding_api.g.dart';

/// OpenWeather's geocoding endpoints. F6 adds the name search (`direct`).
@lazySingleton
@RestApi()
abstract class GeocodingApi {
  /// Creates the client on the shared [dio].
  @factoryMethod
  factory(Dio dio) = _GeocodingApi;

  /// The places nearest [lat], [lon], at most [limit].
  @GET('/geo/1.0/reverse')
  Future<List<CityDto>> reverse(
    @Query('lat') double lat,
    @Query('lon') double lon,
    @Query('limit') int limit,
  );
}
