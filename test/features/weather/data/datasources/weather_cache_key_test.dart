import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/data/datasources/weather_cache_key.dart';

void main() {
  test('rounds to 2 decimals', () {
    expect(weatherCacheKey(18.5204, 73.8567), '18.52,73.86');
  });

  test('gives GPS jitter the same key', () {
    expect(
      weatherCacheKey(18.52041, 73.85671),
      weatherCacheKey(18.52049, 73.85669),
    );
  });

  test('keeps negative coordinates', () {
    expect(weatherCacheKey(-33.8688, -151.2093), '-33.87,-151.21');
  });

  test('writes -0.00 as 0.00', () {
    expect(weatherCacheKey(-0.001, 0.001), '0.00,0.00');
  });
}
