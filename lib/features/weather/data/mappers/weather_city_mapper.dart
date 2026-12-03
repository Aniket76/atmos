import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/data/models/weather_city_dto.dart';

/// Converts a [City] into the form cached with its weather.
extension CityToWeatherCityDto on City {
  /// The cached form. Coordinates are kept exact: D7 rounding is only for the
  /// cache key.
  WeatherCityDto toWeatherCityDto() => WeatherCityDto(
    name: name,
    country: country,
    lat: lat,
    lon: lon,
    state: state,
  );
}

/// Converts a cached city back into a [City].
extension WeatherCityDtoToEntity on WeatherCityDto {
  /// The [City] this cached value describes.
  City toEntity() =>
      City(name: name, state: state, country: country, lat: lat, lon: lon);
}
