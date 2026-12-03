import 'dart:collection';

import 'package:injectable/injectable.dart';
import 'package:weather_app/features/weather/domain/entities/condition_group.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';

/// Builds the daily forecast from 3-hour slots (D5). This is the forecast
/// aggregator named in CLAUDE.md.
///
/// Rules:
/// 1. Slots group by city-local calendar date (`time + utcOffset`). A slot at
///    local midnight belongs to the new day.
/// 2. Days before the local today are dropped, and the first
///    [WeatherBundle.dailyCount] days are kept. Partial days stay as they are.
/// 3. `min` and `max` come from the slot temperatures. Today also folds in
///    `currentTemp`, so the hero and the "Today" row agree.
/// 4. The dominant condition is the most frequent group; a tie goes to the
///    more severe group. Inside it, the most frequent code wins, and a tie
///    goes to the higher code. It is always shown as day.
/// 5. A day's slots are sorted by time; `isToday` marks the local today.
/// 6. Input order does not matter, and a slot exactly at `now` counts.
///
/// All `DateTime`s are UTC-flagged. `toLocal()` is never used: the device's
/// time zone must not leak in (D4).
@injectable
class AggregateDailyForecast {
  /// Creates the aggregator.
  const new();

  /// The days for [slots] as seen at [now] in a city at [utcOffset].
  List<DailyForecast> call(
    List<ForecastSlot> slots, {
    required Duration utcOffset,
    required DateTime now,
    double? currentTemp,
  }) {
    DateTime localDate(DateTime utc) {
      final local = utc.toUtc().add(utcOffset);
      return DateTime.utc(local.year, local.month, local.day);
    }

    final today = localDate(now);
    final byDate = SplayTreeMap<DateTime, List<ForecastSlot>>();
    for (final slot in slots) {
      final date = localDate(slot.time);
      if (date.isBefore(today)) continue;
      byDate.putIfAbsent(date, () => []).add(slot);
    }

    return [
      for (final MapEntry(key: date, value: daySlots) in byDate.entries.take(
        WeatherBundle.dailyCount,
      ))
        _day(
          date,
          daySlots,
          isToday: date == today,
          currentTemp: date == today ? currentTemp : null,
        ),
    ];
  }

  DailyForecast _day(
    DateTime date,
    List<ForecastSlot> slots, {
    required bool isToday,
    required double? currentTemp,
  }) {
    final sorted = [...slots]..sort((a, b) => a.time.compareTo(b.time));
    final temps = [for (final s in sorted) s.temp, ?currentTemp];
    return DailyForecast(
      date: date,
      min: temps.reduce((a, b) => a < b ? a : b),
      max: temps.reduce((a, b) => a > b ? a : b),
      dominantCondition: _dominant(sorted),
      slots: sorted,
      isToday: isToday,
    );
  }

  WeatherCondition _dominant(List<ForecastSlot> slots) {
    final groupCounts = <ConditionGroup, int>{};
    for (final s in slots) {
      groupCounts.update(s.condition.group, (n) => n + 1, ifAbsent: () => 1);
    }
    final group = groupCounts.entries
        .reduce(
          (a, b) => switch (a.value.compareTo(b.value)) {
            > 0 => a,
            < 0 => b,
            _ => a.key.severity >= b.key.severity ? a : b,
          },
        )
        .key;

    final codeCounts = <int, int>{};
    for (final s in slots.where((s) => s.condition.group == group)) {
      codeCounts.update(s.condition.code, (n) => n + 1, ifAbsent: () => 1);
    }
    final code = codeCounts.entries
        .reduce(
          (a, b) => switch (a.value.compareTo(b.value)) {
            > 0 => a,
            < 0 => b,
            _ => a.key >= b.key ? a : b,
          },
        )
        .key;

    return WeatherCondition(code: code, group: group, isDay: true);
  }
}
