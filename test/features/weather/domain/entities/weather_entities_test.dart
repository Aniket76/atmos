import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';

import '../../../../helpers/weather_fixtures.dart';

void main() {
  final t = DateTime.utc(2026, 12, 3, 6);

  test('WeatherCondition compares by value', () {
    expect(condition(802), condition(802));
    expect(condition(802), isNot(condition(802, isDay: false)));
  });

  test('CurrentWeather compares by value', () {
    expect(currentWeather(), currentWeather());
    expect(currentWeather(), isNot(currentWeather(temp: 30)));
  });

  test('ForecastSlot compares by value', () {
    expect(slot(t), slot(t));
    expect(slot(t), isNot(slot(t, temp: 21)));
  });

  test('AirQuality compares by value', () {
    const a = AirQuality(
      aqi: 3,
      pm25: 1,
      pm10: 2,
      o3: 3,
      no2: 4,
      so2: 5,
      co: 6,
    );

    expect(a, a.copyWith());
    expect(a, isNot(a.copyWith(aqi: 4)));
  });

  group('DailyForecast', () {
    DailyForecast day(List<double> pops) => DailyForecast(
      date: DateTime.utc(2026, 12, 3),
      min: 10,
      max: 20,
      dominantCondition: condition(800),
      slots: [for (final p in pops) slot(t, pop: p)],
      isToday: true,
    );

    test('compares by value', () {
      expect(day([0.1]), day([0.1]));
      expect(day([0.1]), isNot(day([0.2])));
    });

    test('pop is the highest slot pop', () {
      expect(day([0.1, 0.7, 0.3]).pop, 0.7);
    });

    test('pop is 0 with no slots', () {
      expect(day([]).pop, 0);
    });
  });
}
