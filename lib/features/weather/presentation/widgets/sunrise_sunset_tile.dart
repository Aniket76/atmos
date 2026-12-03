import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/date_formatter.dart';

/// The full-width sunrise and sunset tile (DESIGN.md §6.4): both times in the
/// city's time and an arc with the sun's position along it.
class SunriseSunsetTile extends StatelessWidget {
  /// Creates the tile. [at] is "now", which places the sun on the arc.
  const new({
    required this.sunrise,
    required this.sunset,
    required this.at,
    required this.utcOffset,
    super.key,
  });

  /// Height of the arc.
  static const double arcHeight = 56;

  /// Stroke width of the arc.
  static const double arcStroke = 2;

  /// Radius of the sun dot.
  static const double sunRadius = 6;

  /// Sunrise, in UTC.
  final DateTime sunrise;

  /// Sunset, in UTC.
  final DateTime sunset;

  /// The current time, in UTC.
  final DateTime at;

  /// The city's offset from UTC.
  final Duration utcOffset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final locale = l10n.localeName;
    final rise = DateFormatter.time(sunrise, utcOffset, locale);
    final set = DateFormatter.time(sunset, utcOffset, locale);
    final total = sunset.difference(sunrise).inMilliseconds;
    final progress = total <= 0
        ? null
        : at.difference(sunrise).inMilliseconds / total;

    return Semantics(
      label: l10n.sunriseSunsetSemanticLabel(sunrise: rise, sunset: set),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: AppRadius.borderMd,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            children: [
              SizedBox(
                height: arcHeight,
                width: double.infinity,
                child: CustomPaint(
                  painter: SunArcPainter(
                    progress: progress,
                    arcColor: scheme.outlineVariant,
                    sunColor: context.colors.sun,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              // A Wrap, so the two times stack when large text leaves no room.
              // Full width, or the Wrap shrinks to its content and the two
              // times sit together in the middle.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: AppSpacing.s2,
                  children: [
                    _TimeLabel(caption: l10n.sunrise, time: rise),
                    _TimeLabel(caption: l10n.sunset, time: set, alignEnd: true),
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

class _TimeLabel extends StatelessWidget {
  const new({required this.caption, required this.time, this.alignEnd = false});

  final String caption;
  final String time;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(caption, style: context.text.bodySmall?.copyWith(color: muted)),
        Text(
          time,
          style: context.text.titleMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Paints the sun's half-circle path and the sun on it.
///
/// Colours come in as fields, so `paint` does no theme lookups.
class SunArcPainter extends CustomPainter {
  /// Creates a painter. [progress] is 0 at sunrise and 1 at sunset, or null
  /// when unknown.
  const new({
    required this.progress,
    required this.arcColor,
    required this.sunColor,
  });

  /// How far along the day the sun is, or null when unknown.
  final double? progress;

  /// Colour of the arc stroke.
  final Color arcColor;

  /// Colour of the sun dot.
  final Color sunColor;

  /// Whether the sun is up, so the dot is drawn: only between sunrise and
  /// sunset.
  bool get showDot {
    final p = progress;
    return p != null && p >= 0 && p <= 1;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The top half of an ellipse as wide as the tile and as tall as the box.
    final centre = Offset(size.width / 2, size.height);
    final radii = Offset(size.width / 2, size.height);
    final rect = Rect.fromCenter(
      center: centre,
      width: radii.dx * 2,
      height: radii.dy * 2,
    );
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = SunriseSunsetTile.arcStroke
        ..color = arcColor,
    );
    final p = progress;
    if (showDot && p != null) {
      final angle = math.pi + math.pi * p;
      final dot =
          centre +
          Offset(math.cos(angle) * radii.dx, math.sin(angle) * radii.dy);
      canvas.drawCircle(
        dot,
        SunriseSunsetTile.sunRadius,
        Paint()..color = sunColor,
      );
    }
  }

  @override
  bool shouldRepaint(SunArcPainter old) =>
      old.progress != progress ||
      old.arcColor != arcColor ||
      old.sunColor != sunColor;
}
