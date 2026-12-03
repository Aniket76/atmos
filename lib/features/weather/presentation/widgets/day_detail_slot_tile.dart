import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/condition_label.dart';
import 'package:weather_app/core/utils/date_formatter.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/weather_icon_mapper.dart';
import 'package:weather_app/features/weather/domain/entities/forecast_slot.dart';

/// One 3-hour step on Day detail (DESIGN.md §5.2).
///
/// The page picks [singleLine], so the tile has no layout logic of its own. It
/// is not tappable.
class DayDetailSlotTile extends StatelessWidget {
  /// Creates a tile for [slot], with times shifted by [utcOffset] (D4).
  const new({
    required this.slot,
    required this.utcOffset,
    required this.units,
    required this.singleLine,
    super.key,
  });

  /// The minimum width of the time column. It grows with the text scale.
  static const double timeWidth = 56;

  /// Size of the condition icon.
  static const double iconSize = 32;

  /// Size of the icon inside a metric chip.
  static const double chipIconSize = 16;

  /// The tile is at least this tall.
  static const double minHeight = 56;

  /// The card width the one-line layout needs at text scale 1. It needs
  /// proportionally more as the text grows, so the page checks
  /// `cardWidth >= singleLineMinWidth * textScale` before choosing it.
  static const double singleLineMinWidth = 560;

  /// From this text scale wider screens also use two lines, and the two-line
  /// layout stacks its parts into full-width lines.
  static const double singleLineMaxTextScale = 1.6;

  /// The slot to show.
  final ForecastSlot slot;

  /// The city's offset from UTC.
  final Duration utcOffset;

  /// Formats the temperature and wind.
  final UnitFormatter units;

  /// Whether to put everything in one row instead of two lines.
  final bool singleLine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final time = DateFormatter.time(slot.time, utcOffset, l10n.localeName);
    final condition = ConditionLabel.of(slot.condition.code, l10n);
    final temp = units.temperature(slot.temp);
    final pop = UnitFormatter.popPercent(slot.pop);
    final speed = units.windSpeed(slot.windSpeed);
    final tabular = [const FontFeature.tabularFigures()];
    // Side by side, the content column gets too narrow at large text.
    final big =
        MediaQuery.textScalerOf(context).scale(1) >= singleLineMaxTextScale;

    final timeText = _Time(time: time, tabular: tabular);
    final icon = WeatherIconMapper.iconFor(
      code: slot.condition.code,
      isDay: slot.condition.isDay,
    ).svg(width: iconSize, height: iconSize, excludeFromSemantics: true);
    final conditionText = Text(condition, style: context.text.bodyMedium);
    final tempText = Text(
      l10n.degreesValue(value: temp),
      style: context.text.titleLarge?.copyWith(fontFeatures: tabular),
    );
    final chips = _Chips(
      rain: l10n.percentValue(value: '$pop'),
      wind: l10n.valueWithUnit(value: speed, unit: units.windUnit(l10n)),
      humidity: l10n.percentValue(value: units.percent(slot.humidity)),
      wrap: !singleLine,
      tabular: tabular,
    );

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: l10n.daySlotSemanticLabel(
        time: time,
        temp: temp,
        condition: condition.toLowerCase(),
        rain: pop,
        speed: speed,
        units: units.units.name,
        humidity: slot.humidity,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s3,
          ),
          child: singleLine
              ? Row(
                  children: [
                    timeText,
                    const SizedBox(width: AppSpacing.s3),
                    icon,
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(child: conditionText),
                    const SizedBox(width: AppSpacing.s2),
                    chips,
                    const SizedBox(width: AppSpacing.s3),
                    tempText,
                  ],
                )
              : big
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: timeText),
                        const SizedBox(width: AppSpacing.s2),
                        tempText,
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Row(
                      children: [
                        icon,
                        const SizedBox(width: AppSpacing.s2),
                        Expanded(child: conditionText),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    chips,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    timeText,
                    const SizedBox(width: AppSpacing.s3),
                    // The chips sit in this column, so they start under the
                    // icon at any text scale.
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              icon,
                              const SizedBox(width: AppSpacing.s2),
                              Expanded(child: conditionText),
                              const SizedBox(width: AppSpacing.s2),
                              tempText,
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          chips,
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The slot time, with a minimum width so times line up down the card.
class _Time extends StatelessWidget {
  const new({required this.time, required this.tabular});

  final String time;
  final List<FontFeature> tabular;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: DayDetailSlotTile.timeWidth),
      child: Text(
        time,
        style: context.text.titleMedium?.copyWith(fontFeatures: tabular),
      ),
    );
  }
}

/// The rain, wind and humidity chips. They wrap in the two-line layout.
class _Chips extends StatelessWidget {
  const new({
    required this.rain,
    required this.wind,
    required this.humidity,
    required this.wrap,
    required this.tabular,
  });

  final String rain;
  final String wind;
  final String humidity;
  final bool wrap;
  final List<FontFeature> tabular;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rainColor = context.colors.rain;
    final chips = [
      _MetricChip(
        icon: Icons.water_drop_rounded,
        text: rain,
        iconColor: rainColor,
        textColor: rainColor,
        tabular: tabular,
      ),
      _MetricChip(
        icon: Icons.air_rounded,
        text: wind,
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        tabular: tabular,
      ),
      _MetricChip(
        icon: Icons.water_rounded,
        text: humidity,
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        tabular: tabular,
      ),
    ];
    if (wrap) {
      return Wrap(
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s2,
        children: chips,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < chips.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.s2),
          chips[i],
        ],
      ],
    );
  }
}

/// A small pill with an icon and a value.
class _MetricChip extends StatelessWidget {
  const new({
    required this.icon,
    required this.text,
    required this.iconColor,
    required this.textColor,
    required this.tabular,
  });

  final IconData icon;
  final String text;
  final Color iconColor;
  final Color textColor;
  final List<FontFeature> tabular;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: AppRadius.borderSm,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s2,
          vertical: AppSpacing.s1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: DayDetailSlotTile.chipIconSize, color: iconColor),
            const SizedBox(width: AppSpacing.s1),
            Flexible(
              child: Text(
                text,
                style: context.text.bodySmall?.copyWith(
                  color: textColor,
                  fontFeatures: tabular,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
