import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

void main() {
  const pune = City(
    name: 'Pune',
    state: 'Maharashtra',
    country: 'IN',
    lat: 18.52,
    lon: 73.86,
  );

  group('City', () {
    test('two cities with the same values are equal', () {
      expect(
        pune,
        const City(
          name: 'Pune',
          state: 'Maharashtra',
          country: 'IN',
          lat: 18.52,
          lon: 73.86,
        ),
      );
      expect(pune.hashCode, pune.copyWith().hashCode);
    });

    test('state can be null', () {
      const stateless = City(
        name: 'Pune',
        country: 'IN',
        lat: 18.52,
        lon: 73.86,
      );

      expect(stateless.state, isNull);
      expect(stateless, isNot(pune));
    });

    test('copyWith changes one field and keeps the others', () {
      final renamed = pune.copyWith(name: 'Poona');

      expect(renamed.name, 'Poona');
      expect(renamed.state, pune.state);
      expect(renamed.country, pune.country);
      expect(renamed.lat, pune.lat);
      expect(renamed.lon, pune.lon);
    });
  });
}
