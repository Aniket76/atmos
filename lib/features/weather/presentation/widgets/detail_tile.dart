import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/app/theme/tokens/app_typography.dart';

/// One value in the details grid (DESIGN.md §6.4): an icon and caption, a
/// large value and an optional sub-line.
class DetailTile extends StatelessWidget {
  /// Creates a tile. Pass [semanticLabel] to replace the default merged
  /// label-plus-value reading.
  const new({
    required this.icon,
    required this.label,
    required this.value,
    this.subValue,
    this.trailing,
    this.semanticLabel,
    super.key,
  });

  /// Size of the leading icon.
  static const double iconSize = 20;

  /// The value text: there is no TextTheme slot for a 24 dp tabular value, so
  /// it is derived from the large temperature style.
  static final TextStyle valueStyle = AppTextStyles.tempLarge.copyWith(
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  /// The leading icon.
  final IconData icon;

  /// The caption, for example "Humidity".
  final String label;

  /// The value, already formatted with its unit.
  final String value;

  /// A small line under the value, for example the compass direction.
  final String? subValue;

  /// A widget at the end of the value row, for example the wind arrow.
  final Widget? trailing;

  /// A full screen reader label, or null to read the caption and value.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sub = subValue;
    final end = trailing;

    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: AppRadius.borderMd,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: iconSize, color: scheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    label,
                    style: context.text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
            Row(
              children: [
                Flexible(child: Text(value, style: valueStyle)),
                if (end != null) ...[const SizedBox(width: AppSpacing.s2), end],
              ],
            ),
            if (sub != null)
              Text(
                sub,
                style: context.text.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );

    final custom = semanticLabel;
    return custom == null
        ? MergeSemantics(child: content)
        : Semantics(label: custom, excludeSemantics: true, child: content);
  }
}
