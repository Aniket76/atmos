import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/weather/presentation/widgets/hourly_tile.dart';

import '../../../../helpers/golden_frame.dart';

// goldenTest only registers a test; main stays synchronous because the
// very_good test bundle calls it inside a synchronous group.
void main() {
  const units = UnitFormatter(units: Units.metric, locale: 'en');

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
        'HourlyTile ($name)',
        fileName: 'hourly_tile_$name',
        builder: () => GoldenTestGroup(
          columns: 2,
          children: [
            for (final (label, time, code, isDay, pop, isNow) in const [
              ('now', 'Now', 802, true, null, true),
              ('day with rain', '3 PM', 501, true, 0.6, false),
              ('night without rain', '9 PM', 800, false, null, false),
            ])
              GoldenTestScenario(
                name: label,
                child: frame(
                  theme,
                  Align(
                    alignment: Alignment.centerLeft,
                    child: HourlyTile(
                      timeLabel: time,
                      temp: 24,
                      code: code,
                      isDay: isDay,
                      units: units,
                      pop: pop,
                      isNow: isNow,
                      semanticLabel: label,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
