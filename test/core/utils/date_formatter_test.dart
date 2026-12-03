import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/date_formatter.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final en = lookupAppLocalizations(const Locale('en'));
  final hi = lookupAppLocalizations(const Locale('hi'));
  const ist = Duration(hours: 5, minutes: 30);
  // 2026-12-03 is a Thursday.
  final noon = DateTime.utc(2026, 12, 3, 12);

  test('shifts by a +05:30 offset', () {
    expect(
      DateFormatter.cityTime(noon, ist),
      DateTime.utc(2026, 12, 3, 17, 30),
    );
  });

  test('shifts by a -03:30 offset across midnight', () {
    final t = DateTime.utc(2026, 12, 3, 2);

    expect(
      DateFormatter.cityTime(t, const Duration(hours: -3, minutes: -30)),
      DateTime.utc(2026, 12, 2, 22, 30),
    );
  });

  test('formats HH:mm in en and hi', () {
    final t = DateTime.utc(2026, 12, 3, 12, 30);

    expect(DateFormatter.time(t, ist, 'en'), '18:00');
    expect(DateFormatter.time(t, ist, 'hi'), '18:00');
  });

  test('formats the short weekday in en and hi', () {
    final day = DateTime.utc(2026, 12, 3);

    expect(DateFormatter.weekdayShort(day, 'en'), 'Thu');
    expect(DateFormatter.weekdayShort(day, 'hi'), isNotEmpty);
  });

  test("says Today for the city's today", () {
    final day = DateTime.utc(2026, 12, 3);

    expect(
      DateFormatter.dayLabel(cityDate: day, isToday: true, l10n: en),
      'Today',
    );
    expect(
      DateFormatter.dayLabel(cityDate: day, isToday: false, l10n: en),
      'Thu',
    );
    expect(
      DateFormatter.dayLabel(cityDate: day, isToday: true, l10n: hi),
      hi.today,
    );
  });

  test('formats the full weekday in en and hi', () {
    final day = DateTime.utc(2026, 12);

    expect(DateFormatter.weekdayLong(day, 'en'), 'Tuesday');
    expect(DateFormatter.weekdayLong(day, 'hi'), 'मंगलवार');
  });

  test('formats a UTC-midnight city date as given, never shifted', () {
    final day = DateTime.utc(2026, 12);
    final lateDay = DateTime.utc(2026, 12, 1, 23, 59);

    expect(DateFormatter.weekdayLong(day, 'en'), 'Tuesday');
    expect(DateFormatter.dayMonth(day, 'en'), 'December 1');
    expect(DateFormatter.weekdayLong(lateDay, 'en'), 'Tuesday');
  });

  test("says Today for the city's today, else the full weekday", () {
    final day = DateTime.utc(2026, 12);

    expect(
      DateFormatter.dayName(cityDate: day, isToday: true, l10n: en),
      'Today',
    );
    expect(
      DateFormatter.dayName(cityDate: day, isToday: true, l10n: hi),
      hi.today,
    );
    expect(
      DateFormatter.dayName(cityDate: day, isToday: false, l10n: en),
      'Tuesday',
    );
    expect(
      DateFormatter.dayName(cityDate: day, isToday: false, l10n: hi),
      'मंगलवार',
    );
  });

  test('formats the day and month in en and hi', () {
    final day = DateTime.utc(2026, 12);

    expect(DateFormatter.dayMonth(day, 'en'), 'December 1');
    expect(DateFormatter.dayMonth(day, 'hi'), '1 दिसंबर');
  });

  test('formats the hero date', () {
    expect(DateFormatter.heroDate(noon, ist, 'en'), 'Thu, Dec 3');
    expect(DateFormatter.heroDate(noon, ist, 'hi'), isNotEmpty);
  });

  group('updated', () {
    String at(Duration age) =>
        DateFormatter.updated(fetchedAt: noon, now: noon.add(age), l10n: en);

    test('reads as just now under a minute and for a clock that ran back', () {
      expect(at(const Duration(seconds: 30)), 'Updated just now');
      expect(at(const Duration(seconds: 59)), 'Updated just now');
      expect(at(const Duration(seconds: -5)), 'Updated just now');
    });

    test('counts minutes up to 59', () {
      expect(at(const Duration(minutes: 1)), 'Updated 1 min ago');
      expect(at(const Duration(minutes: 25)), 'Updated 25 min ago');
      expect(at(const Duration(minutes: 59)), 'Updated 59 min ago');
    });

    test('counts hours up to 23', () {
      expect(at(const Duration(minutes: 60)), 'Updated 1 h ago');
      expect(at(const Duration(hours: 23)), 'Updated 23 h ago');
    });

    test('counts days from 24 hours', () {
      expect(at(const Duration(hours: 24)), 'Updated 1 day ago');
      expect(at(const Duration(days: 3)), 'Updated 3 days ago');
    });
  });

  group('age', () {
    String at(Duration age, {bool hindi = false}) => DateFormatter.age(
      fetchedAt: noon,
      now: noon.add(age),
      l10n: hindi ? hi : en,
    );

    test('reads 1 min for 0 and 1 minute', () {
      expect(at(Duration.zero), '1 min ago');
      expect(at(const Duration(minutes: 1)), '1 min ago');
    });

    test('reads 25 and 59 min', () {
      expect(at(const Duration(minutes: 25)), '25 min ago');
      expect(at(const Duration(minutes: 59)), '59 min ago');
    });

    test('reads 1, 3 and 23 h', () {
      expect(at(const Duration(minutes: 60)), '1 h ago');
      expect(at(const Duration(hours: 3)), '3 h ago');
      expect(at(const Duration(hours: 23)), '23 h ago');
    });

    test('reads 1 day and 3 days', () {
      expect(at(const Duration(hours: 24)), '1 day ago');
      expect(at(const Duration(days: 3)), '3 days ago');
    });

    test('reads 1 min when fetchedAt is in the future', () {
      expect(at(const Duration(minutes: -10)), '1 min ago');
    });

    test('formats in Hindi', () {
      expect(at(const Duration(minutes: 25), hindi: true), '25 मिनट पहले');
      expect(at(const Duration(hours: 3), hindi: true), '3 घंटे पहले');
      expect(at(const Duration(days: 3), hindi: true), '3 दिन पहले');
    });
  });
}
