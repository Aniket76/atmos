import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/domain/entities/condition_group.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';
import 'package:weather_app/features/weather/domain/usecases/aggregate_daily_forecast_use_case.dart';

import '../../../../helpers/weather_fixtures.dart';

void main() {
  const aggregate = AggregateDailyForecast();
  const ist = Duration(hours: 5, minutes: 30);
  // 2026-12-03 06:00 UTC = 11:30 in Pune.
  final now = DateTime.utc(2026, 12, 3, 6);

  List<ForecastSlot> every3h(DateTime start, int count, {int code = 800}) => [
    for (var i = 0; i < count; i++)
      slot(start.add(Duration(hours: 3 * i)), code: code),
  ];

  test('returns an empty list for no slots', () {
    expect(aggregate([], utcOffset: ist, now: now), isEmpty);
  });

  test('builds 5 days from 40 slots spanning 6 local days', () {
    final slots = every3h(DateTime.utc(2026, 12, 3, 6), 40);

    final days = aggregate(slots, utcOffset: ist, now: now);

    expect(days, hasLength(5));
    expect(days.first.date, DateTime.utc(2026, 12, 3));
    expect(days.last.date, DateTime.utc(2026, 12, 7));
  });

  for (final offset in const [
    Duration(hours: 5, minutes: 30),
    Duration(hours: -8),
    Duration(hours: 5, minutes: 45),
    Duration.zero,
  ]) {
    test('puts a slot at local midnight on the new day ($offset)', () {
      final localMidnightUtc = DateTime.utc(2026, 12, 4).subtract(offset);
      final nowLocal = DateTime.utc(2026, 12, 3, 12).subtract(offset);

      final days = aggregate(
        [slot(localMidnightUtc)],
        utcOffset: offset,
        now: nowLocal,
      );

      expect(days.single.date, DateTime.utc(2026, 12, 4));
    });

    test('groups by the city-local date ($offset)', () {
      final before = DateTime.utc(
        2026,
        12,
        4,
      ).subtract(offset).subtract(const Duration(hours: 1));
      final after = DateTime.utc(
        2026,
        12,
        4,
      ).subtract(offset).add(const Duration(hours: 1));
      final nowLocal = DateTime.utc(2026, 12, 3, 12).subtract(offset);

      final days = aggregate(
        [slot(before), slot(after)],
        utcOffset: offset,
        now: nowLocal,
      );

      expect(days.map((d) => d.date), [
        DateTime.utc(2026, 12, 3),
        DateTime.utc(2026, 12, 4),
      ]);
    });
  }

  test('drops days before the local today', () {
    final days = aggregate(
      [slot(DateTime.utc(2026, 12, 1, 6)), slot(DateTime.utc(2026, 12, 3, 9))],
      utcOffset: ist,
      now: now,
    );

    expect(days.single.date, DateTime.utc(2026, 12, 3));
  });

  test('keeps a partial today with one slot', () {
    final days = aggregate(
      [slot(DateTime.utc(2026, 12, 3, 18))],
      utcOffset: ist,
      now: now,
    );

    expect(days.single.slots, hasLength(1));
    expect(days.single.isToday, isTrue);
  });

  test('folds currentTemp into today only', () {
    final slots = [
      slot(DateTime.utc(2026, 12, 3, 9)),
      slot(DateTime.utc(2026, 12, 4, 9)),
    ];

    final hot = aggregate(slots, utcOffset: ist, now: now, currentTemp: 30);
    final cold = aggregate(slots, utcOffset: ist, now: now, currentTemp: 10);

    expect(hot.first.max, 30);
    expect(hot.last.max, 20);
    expect(cold.first.min, 10);
    expect(cold.last.min, 20);
  });

  test('computes min and max from slot temps', () {
    final days = aggregate(
      [
        slot(DateTime.utc(2026, 12, 4, 3), temp: 12),
        slot(DateTime.utc(2026, 12, 4, 6), temp: 25),
        slot(DateTime.utc(2026, 12, 4, 9), temp: 18),
      ],
      utcOffset: ist,
      now: now,
    );

    expect(days.single.min, 12);
    expect(days.single.max, 25);
  });

  group('dominant condition', () {
    test('picks the most frequent group', () {
      final day = DateTime.utc(2026, 12, 4, 3);
      final days = aggregate(
        [
          slot(day),
          slot(day.add(const Duration(hours: 1)), code: 801),
          slot(day.add(const Duration(hours: 2)), code: 802),
          slot(day.add(const Duration(hours: 3)), code: 500),
        ],
        utcOffset: ist,
        now: now,
      );

      expect(days.single.dominantCondition.group, ConditionGroup.clouds);
    });

    test('breaks a group tie by severity', () {
      final day = DateTime.utc(2026, 12, 4, 3);
      final days = aggregate(
        [
          slot(day),
          slot(day.add(const Duration(hours: 1)), code: 500),
          slot(day.add(const Duration(hours: 2))),
          slot(day.add(const Duration(hours: 3)), code: 500),
        ],
        utcOffset: ist,
        now: now,
      );

      expect(days.single.dominantCondition.group, ConditionGroup.rain);
    });

    test('breaks a group tie by severity when the worse group is first', () {
      final day = DateTime.utc(2026, 12, 4, 3);
      final days = aggregate(
        [slot(day, code: 500), slot(day.add(const Duration(hours: 1)))],
        utcOffset: ist,
        now: now,
      );

      expect(days.single.dominantCondition.group, ConditionGroup.rain);
    });

    test('picks the most frequent code within the group, highest on a tie', () {
      final day = DateTime.utc(2026, 12, 4, 3);
      Duration h(int n) => Duration(hours: n);

      final frequent = aggregate(
        [
          slot(day, code: 500),
          slot(day.add(h(1)), code: 501),
          slot(day.add(h(2)), code: 501),
        ],
        utcOffset: ist,
        now: now,
      );
      final tie = aggregate(
        [slot(day, code: 501), slot(day.add(h(1)), code: 500)],
        utcOffset: ist,
        now: now,
      );
      final tieOtherOrder = aggregate(
        [slot(day, code: 500), slot(day.add(h(1)), code: 501)],
        utcOffset: ist,
        now: now,
      );

      expect(frequent.single.dominantCondition.code, 501);
      expect(tie.single.dominantCondition.code, 501);
      expect(tieOtherOrder.single.dominantCondition.code, 501);
    });

    test('always reports the dominant condition as day', () {
      final days = aggregate(
        [slot(DateTime.utc(2026, 12, 4, 3), isDay: false)],
        utcOffset: ist,
        now: now,
      );

      expect(days.single.dominantCondition.isDay, isTrue);
    });
  });

  test('pop is the highest slot pop', () {
    final day = DateTime.utc(2026, 12, 4, 3);
    final days = aggregate(
      [slot(day, pop: 0.2), slot(day.add(const Duration(hours: 3)), pop: 0.8)],
      utcOffset: ist,
      now: now,
    );

    expect(days.single.pop, 0.8);
  });

  test('ignores input order and sorts a day slots by time', () {
    final a = slot(DateTime.utc(2026, 12, 4, 3));
    final b = slot(DateTime.utc(2026, 12, 4, 6));

    final days = aggregate([b, a], utcOffset: ist, now: now);

    expect(days.single.slots.map((s) => s.time), [a.time, b.time]);
  });

  test('counts a slot exactly at now', () {
    final days = aggregate([slot(now)], utcOffset: ist, now: now);

    expect(days.single.slots, hasLength(1));
  });

  test('marks only the local today as isToday', () {
    final days = aggregate(
      every3h(DateTime.utc(2026, 12, 3, 6), 16),
      utcOffset: ist,
      now: now,
    );

    expect(days.map((d) => d.isToday), [true, false, false]);
  });

  test(
    'treats an after-midnight now before the first slot as no Today row',
    () {
      // 19:00 UTC on the 3rd is 00:30 on the 4th in Pune.
      final late = DateTime.utc(2026, 12, 3, 19);

      final days = aggregate(
        [slot(DateTime.utc(2026, 12, 4, 12))],
        utcOffset: ist,
        now: late,
      );

      expect(days.single.date, DateTime.utc(2026, 12, 4));
      expect(days.single.isToday, isTrue);
    },
  );
}
