import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/date_formatter.dart';

/// The footer line "Updated 5 min ago". Stale data turns it `warning` with a
/// clock icon (DESIGN.md §5.2).
class LastUpdatedLabel extends StatelessWidget {
  /// Creates the label for data fetched at [fetchedAt], seen at [now].
  const new({
    required this.fetchedAt,
    required this.now,
    required this.isStale,
    super.key,
  });

  /// Size of the clock icon shown when stale.
  static const double iconSize = 16;

  /// When the data was fetched.
  final DateTime fetchedAt;

  /// The current time, from the state, so the widget stays pure.
  final DateTime now;

  /// Whether the data is older than ten minutes.
  final bool isStale;

  @override
  Widget build(BuildContext context) {
    final color = isStale ? context.colors.warning : context.colors.inkFaint;
    final text = DateFormatter.updated(
      fetchedAt: fetchedAt,
      now: now,
      l10n: context.l10n,
    );

    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isStale) ...[
            Icon(Icons.schedule_rounded, size: iconSize, color: color),
            const SizedBox(width: AppSpacing.s1),
          ],
          Flexible(
            child: Text(
              text,
              style: context.text.bodySmall?.copyWith(color: color),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
