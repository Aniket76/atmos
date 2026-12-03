import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// One row of a Settings section (DESIGN.md §5.5): an icon well, a label, the
/// current value and a chevron.
///
/// A null [onTap] makes it informational: no ink, no chevron, not a button.
class SettingsTile extends StatelessWidget {
  /// Creates a row.
  const new({
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.showChevron = true,
    this.isDestructive = false,
    super.key,
  });

  /// DESIGN.md §5.5: the leading `surface-2` circle is 36 dp.
  static const double wellSize = 36;

  /// DESIGN.md §5.5: the glyph inside the well is 20 dp.
  static const double iconSize = 20;

  /// DESIGN.md §5.5: the trailing chevron is 20 dp.
  static const double chevronSize = 20;

  /// From this text scale the value moves under the label (DESIGN.md §7), the
  /// same threshold as the hero and the favourite tile.
  static const double stackedTextScale = 1.6;

  /// The leading glyph.
  final IconData icon;

  /// What the row is about, such as "Units".
  final String label;

  /// The current value, such as "Metric (°C)", or null for none.
  final String? value;

  /// Called on tap. Null makes the row informational.
  final VoidCallback? onTap;

  /// Whether to draw a chevron. Only read when [onTap] is set; false for
  /// actions that open a dialog instead of a page.
  final bool showChevron;

  /// Draws the icon and label in `danger`, for an action that can't be undone.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >= stackedTextScale;
    final value = this.value;
    final hasValue = value != null && value.isNotEmpty;
    final hasChevron = onTap != null && showChevron;
    // Null keeps listTileTheme's `titleMedium`.
    final labelStyle = isDestructive
        ? context.text.titleMedium?.copyWith(color: scheme.error)
        : null;

    return Semantics(
      container: true,
      button: onTap != null,
      onTap: onTap,
      label: hasValue
          ? context.l10n.settingsValueSemanticLabel(label: label, value: value)
          : label,
      excludeSemantics: true,
      child: ListTile(
        onTap: onTap,
        horizontalTitleGap: AppSpacing.s4,
        leading: _Well(
          icon: icon,
          color: isDestructive ? scheme.error : scheme.onSurface,
        ),
        title: hasValue && !stacked
            ? _LabelAndValue(label: label, value: value, labelStyle: labelStyle)
            : Text(label, style: labelStyle),
        subtitle: hasValue && stacked ? Text(value) : null,
        trailing: hasChevron
            ? Icon(
                Icons.chevron_right_rounded,
                size: chevronSize,
                color: scheme.onSurfaceVariant,
              )
            : null,
      ),
    );
  }
}

class _Well extends StatelessWidget {
  const new({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: SettingsTile.wellSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainer,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(icon, size: SettingsTile.iconSize, color: color),
        ),
      ),
    );
  }
}

// The value sits in the title row, not in `ListTile.trailing`: trailing may
// take the tile's full width, which would squeeze a long value's label away.
class _LabelAndValue extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.labelStyle,
  });

  final String label;
  final String value;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      // Both are loose Flexibles: each takes only the width it needs, so the
      // value sits at the trailing edge, and a long one shares the row.
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(label, style: labelStyle)),
        const SizedBox(width: AppSpacing.s3),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
