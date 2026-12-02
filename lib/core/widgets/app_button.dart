import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';

enum _AppButtonVariant { primary, secondary, text }

/// The app's one button, in the three Atmos variants (DESIGN.md §5.1).
///
/// Shape, colours and type come from the button themes in `AppTheme`; this
/// widget only adds the Atmos height, the optional leading icon, the loading
/// state and full-width layout.
class AppButton extends StatelessWidget {
  /// A filled button for the main action of a screen. Use one per screen.
  const new primary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expanded = false,
    super.key,
  }) : _variant = _AppButtonVariant.primary;

  /// An outlined button for the alternative to the primary action.
  const new secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expanded = false,
    super.key,
  }) : _variant = _AppButtonVariant.secondary;

  /// A text-only button for low-emphasis actions such as "Clear all".
  const new text({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expanded = false,
    super.key,
  }) : _variant = _AppButtonVariant.text;

  /// Height of primary and secondary buttons. Text buttons keep the 48 dp
  /// minimum from the theme.
  static const double height = 52;

  /// Size of the leading icon and of the loading indicator.
  static const double iconSize = 20;

  static const double _progressStrokeWidth = 2;

  /// The button text, in sentence case.
  final String label;

  /// Called on tap. Null shows the button disabled; say why elsewhere, never
  /// disable silently.
  final VoidCallback? onPressed;

  /// Optional leading icon, drawn at [iconSize].
  final IconData? icon;

  /// Swaps the label for a progress indicator and ignores taps. The button
  /// keeps its width so the layout doesn't jump.
  final bool isLoading;

  /// Fills the available width.
  final bool expanded;

  final _AppButtonVariant _variant;

  @override
  Widget build(BuildContext context) {
    final callback = onPressed;
    // Stays enabled while loading so the colours don't flip to "disabled";
    // the tap is ignored instead.
    final handler = callback == null
        ? null
        : () {
            if (!isLoading) callback();
          };
    final content = _AppButtonContent(
      label: label,
      icon: icon,
      isLoading: isLoading,
    );
    final width = expanded ? double.infinity : AppSpacing.s12;

    return switch (_variant) {
      _AppButtonVariant.primary => FilledButton(
        onPressed: handler,
        style: FilledButton.styleFrom(minimumSize: Size(width, height)),
        child: content,
      ),
      _AppButtonVariant.secondary => OutlinedButton(
        onPressed: handler,
        style: OutlinedButton.styleFrom(minimumSize: Size(width, height)),
        child: content,
      ),
      _AppButtonVariant.text => TextButton(
        onPressed: handler,
        style: TextButton.styleFrom(minimumSize: Size(width, AppSpacing.s12)),
        child: content,
      ),
    };
  }
}

class _AppButtonContent extends StatelessWidget {
  const new({required this.label, required this.icon, required this.isLoading});

  final String label;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final leadingIcon = icon;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leadingIcon != null) ...[
          Icon(leadingIcon, size: AppButton.iconSize),
          const SizedBox(width: AppSpacing.s2),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    if (!isLoading) return row;

    // The label stays in the layout (invisible) so the width is kept, and in
    // the semantics tree so a screen reader still says what is loading.
    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(opacity: 0, alwaysIncludeSemantics: true, child: row),
        SizedBox.square(
          dimension: AppButton.iconSize,
          child: CircularProgressIndicator(
            strokeWidth: AppButton._progressStrokeWidth,
            color: DefaultTextStyle.of(context).style.color,
            semanticsLabel: context.l10n.loading,
          ),
        ),
      ],
    );
  }
}
