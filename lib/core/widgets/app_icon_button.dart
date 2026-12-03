import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';

/// An icon-only button with a 48 × 48 hit area (DESIGN.md §5.1).
///
/// [tooltip] is required: it is shown on long press and is the label a
/// screen reader reads, because an icon alone says nothing. It is exposed
/// once, as the button's label, not again as a semantics tooltip.
class AppIconButton extends StatelessWidget {
  /// Creates an icon button. Set [tonal] for the `surface-2` circle used on
  /// app bars over content.
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.tonal = false,
    this.color,
    super.key,
  });

  /// The icon, drawn at the theme's 24 dp.
  final IconData icon;

  /// What the button does, in sentence case. Also the semantics label.
  final String tooltip;

  /// Called on tap. Null shows the button disabled.
  final VoidCallback? onPressed;

  /// Whether to draw the `surface-2` circle behind the icon.
  final bool tonal;

  /// The icon colour. Null uses `ink` (`onSurface`).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: IconButton(
        icon: Icon(icon, semanticLabel: tooltip),
        onPressed: onPressed,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSpacing.s12),
          backgroundColor: tonal ? scheme.surfaceContainer : null,
          foregroundColor: color ?? scheme.onSurface,
        ),
      ),
    );
  }
}
