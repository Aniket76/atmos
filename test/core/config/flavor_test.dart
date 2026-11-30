import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/config/flavor.dart';

void main() {
  group('Flavor', () {
    test('isDev is true only for dev', () {
      expect(Flavor.dev.isDev, isTrue);
      expect(Flavor.prod.isDev, isFalse);
    });
  });
}
