import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/condition_tint.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/condition_label.dart';
import 'package:weather_app/core/utils/condition_tint_mapper.dart';
import 'package:weather_app/core/utils/date_formatter.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/weather_icon_mapper.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';

/// The tinted summary at the top of Day detail (DESIGN.md §5.2).
///
/// One of the four places the condition tint is allowed. The fill is solid and
/// nothing animates.
class DaySummaryHeader extends StatelessWidget {
  /// Creates the summary for [day].
  const new({required this.day, required this.units, super.key});

  /// Size of the condition icon.
  static const double iconSize = 64;

  /// From this text scale the icon moves below the text.
  static const double iconBelowTextScale = 1.6;

  /// The day to summarise.
  final DailyForecast day;

  /// Formats the temperatures.
  final UnitFormatter units;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The dominant condition is always a day one, so the tint and icon are too.
    final tint = context.conditions.of(
      ConditionTintMapper.keyFor(code: day.dominantCondition.code, isDay: true),
    );
    final dayName = DateFormatter.dayName(
      cityDate: day.date,
      isToday: day.isToday,
      l10n: l10n,
    );
    final date = DateFormatter.dayMonth(day.date, l10n.localeName);
    final condition = ConditionLabel.of(day.dominantCondition.code, l10n);
    final high = units.temperature(day.max);
    final low = units.temperature(day.min);
    final big = MediaQuery.textScalerOf(context).scale(1) >= iconBelowTextScale;

    final text = _SummaryText(
      dayName: dayName,
      date: date,
      highLow: l10n.highLow(
        high: l10n.degreesValue(value: high),
        low: l10n.degreesValue(value: low),
      ),
      condition: condition,
      tint: tint,
    );
    final icon = WeatherIconMapper.iconFor(
      code: day.dominantCondition.code,
      isDay: true,
    ).svg(width: iconSize, height: iconSize, excludeFromSemantics: true);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: l10n.daySummarySemanticLabel(
        day: dayName,
        date: date,
        condition: condition.toLowerCase(),
        high: high,
        low: low,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tint.container,
          borderRadius: AppRadius.borderXl,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s5),
          child: big
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    text,
                    const SizedBox(height: AppSpacing.s4),
                    icon,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: text),
                    const SizedBox(width: AppSpacing.s4),
                    icon,
                  ],
                ),
        ),
      ),
    );
  }
}

/// The text column of [DaySummaryHeader].
class _SummaryText extends StatelessWidget {
  const new({
    required this.dayName,
    required this.date,
    required this.highLow,
    required this.condition,
    required this.tint,
  });

  final String dayName;
  final String date;
  final String highLow;
  final String condition;
  final ConditionTint tint;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dayName,
          style: text.headlineSmall?.copyWith(color: tint.onContainer),
        ),
        Text(
          date,
          style: text.bodyMedium?.copyWith(color: tint.onContainerMuted),
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          highLow,
          style: text.titleLarge?.copyWith(
            color: tint.onContainer,
            fontFeatures: [const FontFeature.tabularFigures()],
          ),
        ),
        Text(
          condition,
          style: text.titleMedium?.copyWith(color: tint.onContainer),
        ),
      ],
    );
  }
}
