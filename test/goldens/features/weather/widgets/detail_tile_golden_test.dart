import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/features/weather/presentation/widgets/detail_tile.dart';
import 'package:weather_app/features/weather/presentation/widgets/sunrise_sunset_tile.dart';

import '../../../../helpers/golden_frame.dart';
import '../../../../helpers/weather_fixtures.dart';

// goldenTest only registers a test; main stays synchronous because the
// very_good test bundle calls it inside a synchronous group.
void main() {
  final now = DateTime.utc(2026, 12, 3, 8);
  final current = currentWeather();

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
        'DetailTile and SunriseSunsetTile ($name)',
        fileName: 'detail_tile_$name',
        builder: () => GoldenTestGroup(
          columns: 2,
          children: [
            GoldenTestScenario(
              name: 'humidity',
              child: frame(
                theme,
                const DetailTile(
                  icon: Icons.water_drop_rounded,
                  label: 'Humidity',
                  value: '64%',
                ),
              ),
            ),
            GoldenTestScenario(
              name: 'wind with arrow',
              child: frame(
                theme,
                const DetailTile(
                  icon: Icons.air_rounded,
                  label: 'Wind',
                  value: '12 km/h',
                  subValue: 'NW',
                  trailing: Icon(Icons.navigation_rounded),
                ),
              ),
            ),
            GoldenTestScenario(
              name: 'sunrise and sunset',
              child: frame(
                theme,
                SunriseSunsetTile(
                  sunrise: current.sunrise,
                  sunset: current.sunset,
                  at: now,
                  utcOffset: current.timezoneOffset,
                ),
                height: 260,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
