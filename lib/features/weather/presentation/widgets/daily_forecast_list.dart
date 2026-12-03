import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/widgets/section_header.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_row.dart';

/// The 5-day forecast card: a header and one row per day (DESIGN.md §6.4).
class DailyForecastList extends StatelessWidget {
  /// Creates the list for [days].
  const new({
    required this.days,
    required this.units,
    required this.onDayTap,
    super.key,
  });

  /// The days, in order.
  final List<DailyForecast> days;

  /// Formats the temperatures.
  final UnitFormatter units;

  /// Called with the tapped day.
  final ValueChanged<DailyForecast> onDayTap;

  @override
  Widget build(BuildContext context) {
    final rangeMin = days.map((d) => d.min).reduce(math.min);
    final rangeMax = days.map((d) => d.max).reduce(math.max);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.s3,
              left: AppSpacing.s3,
              right: AppSpacing.s3,
            ),
            child: SectionHeader(title: context.l10n.fiveDayForecast),
          ),
          for (var i = 0; i < days.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            DailyForecastRow(
              day: days[i],
              units: units,
              rangeMin: rangeMin,
              rangeMax: rangeMax,
              onTap: () => onDayTap(days[i]),
            ),
          ],
        ],
      ),
    );
  }
}
