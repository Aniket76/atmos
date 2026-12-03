import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/widgets/app_icon_button.dart';

/// The City weather star (DESIGN.md §5.2): an outline star to save the city,
/// a filled `sun` star once it is saved.
///
/// At the limit the outline star turns `inkFaint` but stays tappable, so a
/// screen reader can still reach it and hear why nothing was added. Colour is
/// not the only signal: the filled shape and the `toggled` semantics carry the
/// state too. The star bounces when [isFavorite] changes, and not under
/// reduce motion.
class FavoriteStarButton extends StatefulWidget {
  /// Creates the star. A null [onPressed] shows it disabled, for the moment
  /// before the favourite state is known.
  const new({
    required this.isFavorite,
    required this.isAtLimit,
    required this.onPressed,
    super.key,
  });

  /// How far the star grows during its bounce.
  static const double bounceScale = 1.2;

  /// Whether the city is saved.
  final bool isFavorite;

  /// Whether the maximum number of favourites is saved.
  final bool isAtLimit;

  /// Called on tap. Null disables the star.
  final VoidCallback? onPressed;

  @override
  State<FavoriteStarButton> createState() => _FavoriteStarButtonState();
}

class _FavoriteStarButtonState extends State<FavoriteStarButton> {
  double _scale = 1;

  @override
  void didUpdateWidget(FavoriteStarButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite &&
        AppDurations.resolve(context, AppDurations.fast) != Duration.zero) {
      _scale = FavoriteStarButton.bounceScale;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final isFavorite = widget.isFavorite;
    return MergeSemantics(
      child: Semantics(
        toggled: isFavorite,
        child: AnimatedScale(
          scale: _scale,
          duration: AppDurations.resolve(context, AppDurations.fast),
          curve: AppDurations.fastCurve,
          onEnd: () {
            if (_scale != 1) setState(() => _scale = 1);
          },
          child: AppIconButton(
            icon: isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
            tooltip: isFavorite
                ? l10n.removeFromFavorites
                : l10n.addToFavorites,
            color: isFavorite
                ? colors.sun
                : (widget.isAtLimit ? colors.inkFaint : null),
            onPressed: widget.onPressed,
          ),
        ),
      ),
    );
  }
}
