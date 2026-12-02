import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/location/coordinates.dart';

void main() {
  group('Coordinates', () {
    test('are equal when lat and lon are', () {
      expect(
        const Coordinates(lat: 28.61, lon: 77.21),
        const Coordinates(lat: 28.61, lon: 77.21),
      );
      expect(
        const Coordinates(lat: 28.61, lon: 77.21),
        isNot(const Coordinates(lat: 77.21, lon: 28.61)),
      );
    });
  });
}
