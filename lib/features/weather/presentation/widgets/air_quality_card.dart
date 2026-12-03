import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';

/// The air quality card (DESIGN.md §6.4): the index as a coloured pill, a
/// five-step scale and the four main pollutants.
class AirQualityCard extends StatelessWidget {
  /// Creates the card for [airQuality].
  const new({required this.airQuality, super.key});

  /// Height of the active scale segment.
  static const double activeSegmentHeight = 12;

  /// Height of the other scale segments.
  static const double segmentHeight = 6;

  /// The reading to show.
  final AirQuality airQuality;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final aqi = airQuality.aqi;
    final label = _aqiLabel(aqi, l10n);
    final colors = context.aqi;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final unit = l10n.unitMicrogramsPerCubicMetre;
    final pollutants = [
      (l10n.pollutantPm25, airQuality.pm25),
      (l10n.pollutantPm10, airQuality.pm10),
      (l10n.pollutantO3, airQuality.o3),
      (l10n.pollutantNo2, airQuality.no2),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: l10n.aqiSemanticLabel(
                aqi: aqi,
                label: label.toLowerCase(),
              ),
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // A Wrap, so the pill drops below the title at large text.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.s2,
                    runSpacing: AppSpacing.s2,
                    children: [
                      Text(l10n.airQuality, style: context.text.titleMedium),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.backgroundFor(aqi),
                          borderRadius: AppRadius.borderFull,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s3,
                            vertical: AppSpacing.s1,
                          ),
                          child: Text(
                            '$aqi · $label',
                            style: context.text.labelLarge?.copyWith(
                              color: colors.foregroundFor(aqi),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  SizedBox(
                    height: activeSegmentHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 1; i <= 5; i++) ...[
                          if (i > 1) const SizedBox(width: AppSpacing.s1),
                          Expanded(
                            child: DecoratedBox(
                              key: ValueKey('aqi-segment-$i'),
                              decoration: BoxDecoration(
                                color: colors.backgroundFor(i),
                                borderRadius: AppRadius.borderFull,
                              ),
                              child: SizedBox(
                                height: i == aqi
                                    ? activeSegmentHeight
                                    : segmentHeight,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            // Wraps into two rows when large text leaves no room for four
            // columns.
            Wrap(
              spacing: AppSpacing.s4,
              runSpacing: AppSpacing.s3,
              children: [
                for (final (name, value) in pollutants)
                  MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(name, style: context.text.bodySmall),
                        Text(
                          number.format(value.round()),
                          style: context.text.titleMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          unit,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.inkFaint,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _aqiLabel(int aqi, AppLocalizations l10n) => switch (aqi) {
    1 => l10n.aqiGood,
    2 => l10n.aqiFair,
    3 => l10n.aqiModerate,
    4 => l10n.aqiPoor,
    _ => l10n.aqiVeryPoor,
  };
}
