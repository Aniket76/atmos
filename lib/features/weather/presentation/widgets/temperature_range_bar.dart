import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';

/// A day's temperature span drawn inside the whole forecast's span
/// (DESIGN.md §6.4). Decorative: the numbers beside it carry the meaning.
class TemperatureRangeBar extends StatelessWidget {
  /// Creates a bar for a day from [min] to [max], inside [rangeMin] to
  /// [rangeMax].
  const new({
    required this.min,
    required this.max,
    required this.rangeMin,
    required this.rangeMax,
    super.key,
  });

  /// Height of the track.
  static const double height = 4;

  /// The day's lowest temperature.
  final double min;

  /// The day's highest temperature.
  final double max;

  /// The lowest temperature across every day shown.
  final double rangeMin;

  /// The highest temperature across every day shown.
  final double rangeMax;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final span = rangeMax - rangeMin;
    // With no spread at all, the bar is simply full.
    final start = span == 0 ? 0.0 : ((min - rangeMin) / span).clamp(0.0, 1.0);
    final end = span == 0 ? 1.0 : ((max - rangeMin) / span).clamp(0.0, 1.0);

    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: AppRadius.borderFull,
                    ),
                  ),
                ),
                Positioned(
                  left: width * start,
                  width: width * (end - start),
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: AppRadius.borderFull,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
