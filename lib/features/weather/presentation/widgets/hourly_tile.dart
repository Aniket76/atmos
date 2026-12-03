import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/weather_icon_mapper.dart';
import 'package:weather_app/features/weather/presentation/widgets/daily_forecast_row.dart';

/// One step of the next-24-hours strip (DESIGN.md §6.4): time, icon,
/// temperature and a rain chance.
///
/// The width is fixed and the height follows the content, so larger text
/// grows the tile downwards and never clips.
class HourlyTile extends StatelessWidget {
  /// Creates a tile. [semanticLabel] is the one merged label it exposes.
  const new({
    required this.timeLabel,
    required this.temp,
    required this.code,
    required this.isDay,
    required this.units,
    required this.semanticLabel,
    this.pop,
    this.isNow = false,
    super.key,
  });

  /// Width of every tile.
  static const double width = 52;

  /// Size of the condition icon.
  static const double iconSize = 32;

  /// The time, already formatted, or "Now".
  final String timeLabel;

  /// Temperature in °C.
  final double temp;

  /// OpenWeather condition code, for the icon.
  final int code;

  /// Whether to draw the day icon.
  final bool isDay;

  /// Formats the temperature.
  final UnitFormatter units;

  /// The screen reader label for the whole tile.
  final String semanticLabel;

  /// Chance of precipitation, 0–1, or null when unknown.
  final double? pop;

  /// Whether this is the "Now" tile, drawn on `primary-container`.
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chance = pop;
    final popPercent = chance == null ? 0 : UnitFormatter.popPercent(chance);
    final tabular = [const FontFeature.tabularFigures()];

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
        decoration: BoxDecoration(
          color: isNow ? scheme.primaryContainer : null,
          borderRadius: AppRadius.borderMd,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              timeLabel,
              style: context.text.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s1),
            WeatherIconMapper.iconFor(code: code, isDay: isDay).svg(
              width: iconSize,
              height: iconSize,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              context.l10n.degreesValue(value: units.temperature(temp)),
              style: context.text.titleMedium?.copyWith(fontFeatures: tabular),
            ),
            if (popPercent >= DailyForecastRow.minShownPopPercent)
              Text(
                context.l10n.percentValue(value: '$popPercent'),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.rain,
                  fontFeatures: tabular,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
