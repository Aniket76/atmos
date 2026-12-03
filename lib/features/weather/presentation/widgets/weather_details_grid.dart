import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_breakpoints.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/compass_direction.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/widgets/section_header.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';
import 'package:weather_app/features/weather/presentation/widgets/detail_tile.dart';
import 'package:weather_app/features/weather/presentation/widgets/sunrise_sunset_tile.dart';

/// The details section (DESIGN.md §6.4): humidity, wind, pressure,
/// visibility, cloud cover and the sun times.
///
/// Tiles sit in rows that share a height rather than in a fixed-ratio grid,
/// which would clip at large text.
class WeatherDetailsGrid extends StatelessWidget {
  /// Creates the grid for [current]. [now] places the sun on its arc.
  const new({
    required this.current,
    required this.now,
    required this.units,
    super.key,
  });

  /// From this text scale the grid is one column.
  static const double oneColumnTextScale = 1.6;

  /// Size of the wind arrow.
  static const double windArrowSize = 20;

  /// Weather right now.
  final CurrentWeather current;

  /// The current time, in UTC.
  final DateTime now;

  /// Formats the values.
  final UnitFormatter units;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final direction = CompassDirection.fromDegrees(current.windDeg);
    final visibility = current.visibility;
    final speed = units.windSpeed(current.windSpeed);

    final tiles = [
      DetailTile(
        icon: Icons.water_drop_rounded,
        label: l10n.humidity,
        value: l10n.percentValue(value: units.percent(current.humidity)),
      ),
      DetailTile(
        icon: Icons.air_rounded,
        label: l10n.wind,
        value: l10n.valueWithUnit(value: speed, unit: units.windUnit(l10n)),
        subValue: l10n.compassShort(direction: direction.name),
        // The reading is where the wind comes from; the arrow points the way
        // it blows. Decorative.
        trailing: ExcludeSemantics(
          child: Transform.rotate(
            angle: (current.windDeg + 180) * math.pi / 180,
            child: const Icon(Icons.navigation_rounded, size: windArrowSize),
          ),
        ),
        semanticLabel: l10n.windSemanticLabel(
          speed: speed,
          units: units.units.name,
          direction: l10n.compassLong(direction: direction.name),
        ),
      ),
      DetailTile(
        icon: Icons.speed_rounded,
        label: l10n.pressure,
        value: l10n.valueWithUnit(
          value: units.pressure(current.pressure),
          unit: units.pressureUnit(l10n),
        ),
      ),
      if (visibility != null)
        DetailTile(
          icon: Icons.visibility_rounded,
          label: l10n.visibility,
          value: l10n.valueWithUnit(
            value: units.visibility(visibility),
            unit: units.visibilityUnit(l10n),
          ),
        ),
      DetailTile(
        icon: Icons.cloud_rounded,
        label: l10n.cloudCover,
        value: l10n.percentValue(value: units.percent(current.clouds)),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.details),
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final columns = textScale >= oneColumnTextScale
                ? 1
                : AppBreakpoints.windowSizeOf(constraints.maxWidth) ==
                      WindowSizeClass.expanded
                ? 3
                : 2;
            return Column(
              children: [
                for (var i = 0; i < tiles.length; i += columns) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.s3),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var j = 0; j < columns; j++) ...[
                          if (j > 0) const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: i + j < tiles.length
                                ? tiles[i + j]
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s3),
                SunriseSunsetTile(
                  sunrise: current.sunrise,
                  sunset: current.sunset,
                  at: now,
                  utcOffset: current.timezoneOffset,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
