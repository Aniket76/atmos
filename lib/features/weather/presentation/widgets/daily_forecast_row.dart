import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/condition_label.dart';
import 'package:weather_app/core/utils/date_formatter.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/weather_icon_mapper.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/presentation/widgets/temperature_range_bar.dart';

/// One tappable day in the 5-day list (DESIGN.md §6.4): weekday, icon, rain
/// chance, low, range bar, high and a chevron.
class DailyForecastRow extends StatelessWidget {
  /// Creates a row for [day]. [rangeMin] and [rangeMax] span every day shown.
  const new({
    required this.day,
    required this.units,
    required this.rangeMin,
    required this.rangeMax,
    required this.onTap,
    super.key,
  });

  /// The row is at least this tall, so it is an easy tap target.
  static const double minHeight = 56;

  /// Size of the condition icon.
  static const double iconSize = 28;

  /// Size of the trailing chevron.
  static const double chevronSize = 20;

  /// Width of the temperature range bar.
  static const double rangeBarWidth = AppSpacing.s10 * 2;

  /// From this text scale the range bar is dropped to make room.
  static const double hideBarTextScale = 1.6;

  /// Rain chances under this percentage are not shown.
  static const int minShownPopPercent = 10;

  /// The day to show.
  final DailyForecast day;

  /// Formats the temperatures.
  final UnitFormatter units;

  /// The lowest temperature across every day shown.
  final double rangeMin;

  /// The highest temperature across every day shown.
  final double rangeMax;

  /// Called when the row is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final tabular = [const FontFeature.tabularFigures()];
    final dayLabel = DateFormatter.dayLabel(
      cityDate: day.date,
      isToday: day.isToday,
      l10n: l10n,
    );
    final pop = UnitFormatter.popPercent(day.pop);
    final showBar =
        MediaQuery.textScalerOf(context).scale(1) < hideBarTextScale;
    final low = l10n.degreesValue(value: units.temperature(day.min));
    final high = l10n.degreesValue(value: units.temperature(day.max));

    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      label: l10n.dailySemanticLabel(
        day: dayLabel,
        high: units.temperature(day.max),
        low: units.temperature(day.min),
        condition: ConditionLabel.of(day.dominantCondition.code, l10n),
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s2,
            ),
            child: Row(
              children: [
                // Takes the spare width, so large text wraps the label instead
                // of overflowing the row.
                Expanded(
                  child: Text(dayLabel, style: context.text.titleMedium),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    WeatherIconMapper.iconFor(
                      code: day.dominantCondition.code,
                      isDay: true,
                    ).svg(
                      width: iconSize,
                      height: iconSize,
                      excludeFromSemantics: true,
                    ),
                    if (pop >= minShownPopPercent)
                      Text(
                        l10n.percentValue(value: '$pop'),
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.rain,
                          fontFeatures: tabular,
                        ),
                      ),
                  ],
                ),
                Text(
                  low,
                  style: context.text.bodyMedium?.copyWith(
                    color: muted,
                    fontFeatures: tabular,
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                // The bar is decorative, so large text gets the room instead.
                if (showBar) ...[
                  SizedBox(
                    width: rangeBarWidth,
                    child: TemperatureRangeBar(
                      min: day.min,
                      max: day.max,
                      rangeMin: rangeMin,
                      rangeMax: rangeMax,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                ],
                Text(
                  high,
                  style: context.text.titleMedium?.copyWith(
                    fontFeatures: tabular,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: chevronSize,
                  color: muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
