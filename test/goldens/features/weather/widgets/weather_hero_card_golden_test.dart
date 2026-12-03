import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/presentation/widgets/weather_hero_card.dart';

import '../../../../helpers/golden_frame.dart';
import '../../../../helpers/weather_fixtures.dart';

// goldenTest only registers a test; main stays synchronous because the
// very_good test bundle calls it inside a synchronous group.
void main() {
  final now = DateTime.utc(2026, 12, 3, 12);
  const units = UnitFormatter(units: Units.metric, locale: 'en');
  const conditions = <(String, int, bool)>[
    ('clear day', 800, true),
    ('clear night', 800, false),
    ('rain', 501, true),
    ('thunder', 211, true),
    ('atmosphere', 741, true),
  ];

  Widget hero({required int code, required bool isDay, bool stale = false}) =>
      Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: WeatherHeroCard(
            city: pune,
            current: currentWeather(code: code, isDay: isDay),
            highLow: (high: 31, low: 21),
            now: now,
            fetchedAt: now.subtract(const Duration(minutes: 25)),
            isStale: stale,
            units: units,
          ),
        ),
      );

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    for (final (device, size) in [
      ('phone', GoldenDevice.phone),
      ('tablet', GoldenDevice.tablet),
    ]) {
      unawaited(
        goldenTest(
          'WeatherHeroCard on a $device ($name)',
          fileName: 'weather_hero_card_${device}_$name',
          builder: () => GoldenTestGroup(
            columns: 2,
            children: [
              for (final scale in const [1.0, 2.0])
                for (final (label, code, isDay) in conditions)
                  GoldenTestScenario(
                    name: '$label ${scale}x',
                    child: GoldenFrame(
                      theme: theme,
                      size: Size(size.width, scale == 1 ? 340 : 700),
                      textScale: scale,
                      child: hero(
                        code: code,
                        isDay: isDay,
                        stale: label == 'rain',
                      ),
                    ),
                  ),
            ],
          ),
        ),
      );
    }
  }
}
