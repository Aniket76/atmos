import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/data/mappers/home_city_mapper.dart';
import 'package:weather_app/features/settings/data/models/home_city_dto.dart';

void main() {
  group('home city mapper', () {
    test('City to DTO and back gives the same City', () {
      const pune = City(
        name: 'Pune',
        state: 'Maharashtra',
        country: 'IN',
        lat: 18.52,
        lon: 73.86,
      );

      expect(
        pune.toHomeCityDto(),
        const HomeCityDto(
          name: 'Pune',
          state: 'Maharashtra',
          country: 'IN',
          lat: 18.52,
          lon: 73.86,
        ),
      );
      expect(pune.toHomeCityDto().toEntity(), pune);
    });

    test('City without a state to DTO and back gives the same City', () {
      const pune = City(name: 'Pune', country: 'IN', lat: 18.52, lon: 73.86);

      expect(pune.toHomeCityDto().state, isNull);
      expect(pune.toHomeCityDto().toEntity(), pune);
    });
  });
}
