import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/condition_label.dart';
import 'package:weather_app/core/utils/date_formatter.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/widgets/section_header.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_row.dart';
import 'package:weather_app/features/weather/presentation/widgets/hourly_tile.dart';

/// The next-24-hours card: a "Now" tile from the current weather, then the
/// next forecast slots in the city's time (DESIGN.md §6.4).
class HourlyForecastStrip extends StatelessWidget {
  /// Creates the strip. [slots] are the forecast steps after now.
  const new({
    required this.current,
    required this.slots,
    required this.units,
    super.key,
  });

  /// Weather right now, for the first tile and the city's time offset.
  final CurrentWeather current;

  /// The upcoming slots, in time order.
  final List<ForecastSlot> slots;

  /// Formats the temperatures.
  final UnitFormatter units;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = l10n.localeName;

    String label(String time, double temp, int code, {double? pop}) {
      final t = units.temperature(temp);
      final condition = ConditionLabel.of(code, l10n);
      final percent = pop == null ? 0 : UnitFormatter.popPercent(pop);
      return percent >= DailyForecastRow.minShownPopPercent
          ? l10n.hourlySemanticLabelWithRain(
              time: time,
              temp: t,
              condition: condition,
              percent: percent,
            )
          : l10n.hourlySemanticLabel(time: time, temp: t, condition: condition);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: l10n.next24Hours),
            // Fixed-width tiles keep intrinsic sizing cheap, and the strip is
            // as tall as its tallest tile, so nothing clips at large text.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HourlyTile(
                      timeLabel: l10n.now,
                      temp: current.temp,
                      code: current.condition.code,
                      isDay: current.condition.isDay,
                      units: units,
                      isNow: true,
                      semanticLabel: label(
                        l10n.now,
                        current.temp,
                        current.condition.code,
                      ),
                    ),
                    for (final slot in slots.take(
                      WeatherBundle.hourlyCount - 1,
                    ))
                      Builder(
                        builder: (context) {
                          final time = DateFormatter.time(
                            slot.time,
                            current.timezoneOffset,
                            locale,
                          );
                          return HourlyTile(
                            timeLabel: time,
                            temp: slot.temp,
                            code: slot.condition.code,
                            isDay: slot.condition.isDay,
                            units: units,
                            pop: slot.pop,
                            semanticLabel: label(
                              time,
                              slot.temp,
                              slot.condition.code,
                              pop: slot.pop,
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
