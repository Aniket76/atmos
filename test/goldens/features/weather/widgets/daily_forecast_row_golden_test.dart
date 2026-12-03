import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_row.dart';

import '../../../../helpers/golden_frame.dart';
import '../../../../helpers/weather_fixtures.dart';

// goldenTest only registers a test; main stays synchronous because the
// very_good test bundle calls it inside a synchronous group.
void main() {
  const units = UnitFormatter(units: Units.metric, locale: 'en');
  DailyForecast day({required bool today, required double pop}) =>
      DailyForecast(
        date: DateTime.utc(2026, 12, today ? 3 : 4),
        min: 21,
        max: 31,
        dominantCondition: condition(pop > 0 ? 501 : 800),
        slots: [slot(DateTime.utc(2026, 12, today ? 3 : 4, 12), pop: pop)],
        isToday: today,
      );

  Widget frame(
    ThemeData theme,
    Widget child, {
    double scale = 1,
    double height = 200,
  }) => GoldenFrame(
    theme: theme,
    size: Size(GoldenDevice.phone.width, height),
    textScale: scale,
    child: Scaffold(
      body: Padding(padding: const EdgeInsets.all(AppSpacing.s4), child: child),
    ),
  );

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    unawaited(
      goldenTest(
        'DailyForecastRow ($name)',
        fileName: 'daily_forecast_row_$name',
        builder: () => GoldenTestGroup(
          columns: 2,
          children: [
            for (final scale in const [1.0, 2.0])
              for (final (label, today, pop) in const [
                ('today, no rain', true, 0.0),
                ('weekday, rain', false, 0.6),
              ])
                GoldenTestScenario(
                  name: '$label ${scale}x',
                  child: frame(
                    theme,
                    DailyForecastRow(
                      day: day(today: today, pop: pop),
                      units: units,
                      rangeMin: 18,
                      rangeMax: 34,
                      onTap: () {},
                    ),
                    scale: scale,
                    height: scale == 1 ? 160 : 260,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
