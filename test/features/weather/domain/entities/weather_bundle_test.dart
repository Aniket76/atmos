import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/domain/entities/location_source.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';

import '../../../../helpers/weather_fixtures.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 6);

  group('WeatherBundle.assemble', () {
    WeatherBundle assemble(
      List<DateTime> times, {
      DateTime? fetchedAt,
      DateTime? at,
    }) => WeatherBundle.assemble(
      snapshot(
        fetchedAt: fetchedAt ?? now,
        forecast: [for (final t in times) slot(t)],
      ),
      now: at ?? now,
      daily: const [],
    );

    test('keeps only slots after now', () {
      final b = assemble([
        now.subtract(const Duration(hours: 3)),
        now,
        now.add(const Duration(hours: 3)),
      ]);

      expect(b.hourly.map((s) => s.time), [now.add(const Duration(hours: 3))]);
    });

    test('sorts the hourly slots by time', () {
      final a = now.add(const Duration(hours: 6));
      final c = now.add(const Duration(hours: 3));

      expect(assemble([a, c]).hourly.map((s) => s.time), [c, a]);
    });

    test('caps hourly at 8', () {
      final times = [
        for (var i = 1; i <= 12; i++) now.add(Duration(hours: 3 * i)),
      ];

      expect(assemble(times).hourly, hasLength(8));
    });

    test('is not stale at 9:59', () {
      final b = assemble(
        [],
        at: now.add(const Duration(minutes: 9, seconds: 59)),
      );

      expect(b.isStale, isFalse);
    });

    test('is not stale at exactly 10:00', () {
      final b = assemble([], at: now.add(const Duration(minutes: 10)));

      expect(b.isStale, isFalse);
    });

    test('is stale at 10:00.001', () {
      final b = assemble(
        [],
        at: now.add(const Duration(minutes: 10, milliseconds: 1)),
      );

      expect(b.isStale, isTrue);
    });

    test('copies city, current, air quality, daily and fetchedAt', () {
      final s = snapshot();
      final day = bundle().daily;

      final b = WeatherBundle.assemble(s, now: now, daily: day);

      expect(b.city, s.city);
      expect(b.current, s.current);
      expect(b.airQuality, s.airQuality);
      expect(b.daily, day);
      expect(b.fetchedAt, s.fetchedAt);
    });
  });

  group('restampedAt', () {
    test('marks a bundle stale once now passes 10 minutes', () {
      final b = bundle().copyWith(fetchedAt: now);

      expect(b.restampedAt(now.add(const Duration(minutes: 11))).isStale, true);
      expect(b.restampedAt(now.add(const Duration(minutes: 1))).isStale, false);
    });

    test('changes nothing else', () {
      final b = bundle().copyWith(fetchedAt: now);

      expect(
        b.restampedAt(now.add(const Duration(minutes: 11))),
        b.copyWith(isStale: true),
      );
    });
  });

  group('todayHighLow', () {
    DailyForecast day({required bool isToday}) => DailyForecast(
      date: DateTime.utc(2026, 12, 3),
      min: 15,
      max: 33,
      dominantCondition: condition(800),
      slots: const [],
      isToday: isToday,
    );

    test('uses the Today row when the first day is today', () {
      final b = bundle(daily: [day(isToday: true)]);

      expect(b.todayHighLow, (high: 33.0, low: 15.0));
    });

    test('falls back to current min and max when no day is today', () {
      final b = bundle(daily: [day(isToday: false)]);

      expect(b.todayHighLow, (high: b.current.tempMax, low: b.current.tempMin));
    });

    test('falls back when there are no days', () {
      final b = bundle(daily: const []);

      expect(b.todayHighLow.high, b.current.tempMax);
    });
  });

  test('placeholder builds 8 hourly slots and 5 days, fresh', () {
    final b = WeatherBundle.placeholder();

    expect(b.hourly, hasLength(8));
    expect(b.daily, hasLength(5));
    expect(b.isStale, isFalse);
  });

  test('LocationSource compares by value for each case', () {
    const c = Coordinates(lat: 1, lon: 2);

    expect(const LocationSource.device(c), const LocationSource.device(c));
    expect(
      const LocationSource.homeCity(pune),
      const LocationSource.homeCity(pune),
    );
    expect(const LocationSource.none(), const LocationSource.none());
    expect(const LocationSource.none(), isNot(const LocationSource.device(c)));
  });
}
