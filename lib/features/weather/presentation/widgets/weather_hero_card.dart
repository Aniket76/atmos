import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/app/theme/tokens/app_typography.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/condition_label.dart';
import 'package:weather_app/core/utils/condition_tint_mapper.dart';
import 'package:weather_app/core/utils/date_formatter.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/weather_icon_mapper.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/current_weather.dart';

/// The hero (DESIGN.md §6.4): the city, the temperature, the condition and
/// today's range on the condition's tint. The only tinted surface in F3.
class WeatherHeroCard extends StatelessWidget {
  /// Creates the hero for [city].
  const new({
    required this.city,
    required this.current,
    required this.highLow,
    required this.now,
    required this.fetchedAt,
    required this.isStale,
    required this.units,
    super.key,
  });

  /// Size of the condition icon.
  static const double iconSize = 96;

  /// Size of the location pin.
  static const double pinSize = 18;

  /// Size of the clock in the stale pill.
  static const double staleIconSize = 14;

  /// From this text scale the icon moves below the temperature.
  static const double iconBelowTextScale = 1.6;

  /// The place.
  final City city;

  /// Weather right now.
  final CurrentWeather current;

  /// Today's high and low in °C.
  final ({double high, double low}) highLow;

  /// The current time, in UTC.
  final DateTime now;

  /// When the data was fetched, in UTC.
  final DateTime fetchedAt;

  /// Whether to show the stale pill.
  final bool isStale;

  /// Formats the temperatures.
  final UnitFormatter units;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tint = context.conditions.of(
      ConditionTintMapper.keyFor(
        code: current.condition.code,
        isDay: current.condition.isDay,
      ),
    );
    final onTint = tint.onContainer;
    final muted = tint.onContainerMuted;
    final big = MediaQuery.textScalerOf(context).scale(1) >= iconBelowTextScale;
    final condition = ConditionLabel.of(current.condition.code, l10n);
    final temp = units.temperature(current.temp);
    final feelsLike = units.temperature(current.feelsLike);
    final high = units.temperature(highLow.high);
    final low = units.temperature(highLow.low);

    final temperature = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: temp, style: AppTextStyles.tempHero),
            WidgetSpan(
              alignment: PlaceholderAlignment.top,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s2),
                child: Text(
                  units.temperatureUnit(l10n),
                  style: context.text.titleLarge?.copyWith(color: onTint),
                ),
              ),
            ),
          ],
        ),
        style: TextStyle(color: onTint),
      ),
    );
    final icon = WeatherIconMapper.iconFor(
      code: current.condition.code,
      isDay: current.condition.isDay,
    ).svg(width: iconSize, height: iconSize, excludeFromSemantics: true);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          excludeSemantics: true,
          label: l10n.heroSemanticLabel(
            city: city.name,
            temp: temp,
            condition: condition.toLowerCase(),
            feelsLike: feelsLike,
            high: high,
            low: low,
          ),
          child: AnimatedContainer(
            duration: AppDurations.resolve(context, AppDurations.slow),
            curve: AppDurations.slowCurve,
            padding: const EdgeInsets.all(AppSpacing.s5),
            decoration: BoxDecoration(
              color: tint.container,
              borderRadius: AppRadius.borderXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.s1),
                      child: Icon(
                        Icons.location_on_rounded,
                        size: pinSize,
                        color: onTint,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s1),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            city.name,
                            style: context.text.headlineSmall?.copyWith(
                              color: onTint,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            l10n.heroCaption(
                              country: city.country,
                              date: DateFormatter.heroDate(
                                now,
                                current.timezoneOffset,
                                l10n.localeName,
                              ),
                            ),
                            style: context.text.bodyMedium?.copyWith(
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s4),
                if (big) ...[
                  temperature,
                  icon,
                ] else
                  Row(
                    children: [
                      Expanded(child: temperature),
                      icon,
                    ],
                  ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  condition,
                  style: context.text.titleMedium?.copyWith(color: onTint),
                ),
                Text(
                  l10n.feelsLikeHighLow(
                    feelsLike: l10n.degreesValue(value: feelsLike),
                    high: l10n.degreesValue(value: high),
                    low: l10n.degreesValue(value: low),
                  ),
                  style: context.text.bodyMedium?.copyWith(color: muted),
                ),
              ],
            ),
          ),
        ),
        // Outside the excluded subtree, so the pill is announced on its own.
        if (isStale) ...[
          const SizedBox(height: AppSpacing.s3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _StalePill(
              text: DateFormatter.updated(
                fetchedAt: fetchedAt,
                now: now,
                l10n: l10n,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The "Updated 25 min ago" pill for stale data: `warning` text on `surface`.
class _StalePill extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final warning = context.colors.warning;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: AppRadius.borderFull,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule_rounded,
              size: WeatherHeroCard.staleIconSize,
              color: warning,
            ),
            const SizedBox(width: AppSpacing.s1),
            Flexible(
              child: Text(
                text,
                style: context.text.bodySmall?.copyWith(color: warning),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
