import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/presentation/widgets/air_quality_card.dart';

import '../../../../helpers/golden_frame.dart';

// goldenTest only registers a test; main stays synchronous because the
// very_good test bundle calls it inside a synchronous group.
void main() {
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
        'AirQualityCard ($name)',
        fileName: 'air_quality_card_$name',
        builder: () => GoldenTestGroup(
          columns: 2,
          children: [
            for (final aqi in const [1, 3, 5])
              GoldenTestScenario(
                name: 'AQI $aqi',
                child: frame(
                  theme,
                  AirQualityCard(
                    airQuality: AirQuality(
                      aqi: aqi,
                      pm25: 12.5,
                      pm10: 20,
                      o3: 60,
                      no2: 15,
                      so2: 5,
                      co: 220,
                    ),
                  ),
                  height: 300,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
