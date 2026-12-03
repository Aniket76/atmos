import 'dart:math';

import 'package:intl/intl.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// Formats dates and times in the city's own time (D4).
///
/// [cityTime] is the only place the offset shift happens. The device's time
/// zone must never leak in, so `toLocal()` is not used anywhere.
abstract final class DateFormatter {
  /// [utc] shifted by the city's [offset]. The result is UTC-flagged, so
  /// `DateFormat` prints its fields unchanged.
  static DateTime cityTime(DateTime utc, Duration offset) =>
      utc.toUtc().add(offset);

  /// The clock time in the city, 24-hour (`18:00`).
  static String time(DateTime utc, Duration offset, String locale) =>
      DateFormat.Hm(locale).format(cityTime(utc, offset));

  /// The short weekday of [cityDate], which is already city-local.
  static String weekdayShort(DateTime cityDate, String locale) =>
      DateFormat.E(locale).format(cityDate);

  /// "Today" for the city's current date, otherwise the short weekday.
  static String dayLabel({
    required DateTime cityDate,
    required bool isToday,
    required AppLocalizations l10n,
  }) => isToday ? l10n.today : weekdayShort(cityDate, l10n.localeName);

  /// The full weekday of [cityDate], which is already city-local, so no shift
  /// happens (D4).
  static String weekdayLong(DateTime cityDate, String locale) =>
      DateFormat.EEEE(locale).format(cityDate);

  /// The full-weekday twin of [dayLabel], for Day detail (DESIGN.md §8.4).
  static String dayName({
    required DateTime cityDate,
    required bool isToday,
    required AppLocalizations l10n,
  }) => isToday ? l10n.today : weekdayLong(cityDate, l10n.localeName);

  /// The day and month of [cityDate] (`December 3`). [cityDate] is already
  /// city-local, so no shift happens (D4).
  static String dayMonth(DateTime cityDate, String locale) =>
      DateFormat.MMMMd(locale).format(cityDate);

  /// The hero date in the city (`Tue, Dec 3`).
  static String heroDate(DateTime utc, Duration offset, String locale) =>
      DateFormat.MMMEd(locale).format(cityTime(utc, offset));

  /// How long ago the data was fetched. Under a minute, or a clock that ran
  /// backwards, reads as just now.
  static String updated({
    required DateTime fetchedAt,
    required DateTime now,
    required AppLocalizations l10n,
  }) {
    final age = now.difference(fetchedAt);
    return switch (age) {
      Duration(inMinutes: < 1) => l10n.updatedJustNow,
      Duration(inMinutes: < 60) => l10n.updatedAgo(minutes: age.inMinutes),
      Duration(inHours: < 24) => l10n.updatedHoursAgo(hours: age.inHours),
      _ => l10n.updatedDaysAgo(days: age.inDays),
    };
  }

  /// How long ago [fetchedAt] was, as a short phrase ("25 min ago") for status
  /// lines. Under a minute, or a clock behind [fetchedAt], reads as 1 min.
  static String age({
    required DateTime fetchedAt,
    required DateTime now,
    required AppLocalizations l10n,
  }) {
    final age = now.difference(fetchedAt);
    return switch (age) {
      Duration(inMinutes: < 60) => l10n.ageMinutes(
        minutes: max(1, age.inMinutes),
      ),
      Duration(inHours: < 24) => l10n.ageHours(hours: age.inHours),
      _ => l10n.ageDays(days: age.inDays),
    };
  }
}
