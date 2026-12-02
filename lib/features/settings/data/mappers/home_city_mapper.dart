import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/data/models/home_city_dto.dart';

/// Converts a [City] into the form saved as the home city.
extension CityToHomeCityDto on City {
  /// The stored form of this city. Coordinates are kept as given: D7 rounding
  /// is only for cache keys.
  HomeCityDto toHomeCityDto() => HomeCityDto(
    name: name,
    country: country,
    lat: lat,
    lon: lon,
    state: state,
  );
}

/// Converts a stored home city back into a [City].
extension HomeCityDtoToEntity on HomeCityDto {
  /// The [City] this stored value describes.
  City toEntity() =>
      City(name: name, state: state, country: country, lat: lat, lon: lon);
}
