import 'package:weather_app/features/location/data/models/city_dto.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Converts a geocoding result into a [City].
extension CityDtoToEntity on CityDto {
  /// The [City] this result describes.
  City toEntity() =>
      City(name: name, state: state, country: country, lat: lat, lon: lon);
}
