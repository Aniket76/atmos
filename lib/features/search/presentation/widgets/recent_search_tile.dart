import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/place_label.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';

/// One recent search: a history icon, the city and "State, Country".
class RecentSearchTile extends StatelessWidget {
  /// Creates the tile for [recent].
  const new({required this.recent, required this.onTap, super.key});

  /// Tall enough for two lines and a 48 dp tap target.
  static const double minHeight = 64;

  /// The history icon's size.
  static const double iconSize = 20;

  /// The recent search.
  final RecentSearch recent;

  /// Called when the tile is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final city = recent.city;
    return ListTile(
      minTileHeight: minHeight,
      // A two-line tile goes "compact" and ignores minTileHeight, so the
      // padding is what keeps it at least [minHeight] tall.
      minVerticalPadding: AppSpacing.s3,
      leading: Icon(
        Icons.history_rounded,
        size: iconSize,
        color: scheme.onSurfaceVariant,
      ),
      title: Text(city.name),
      subtitle: Text(
        PlaceLabel.of(
          state: city.state,
          country: city.country,
          l10n: context.l10n,
        ),
      ),
      onTap: onTap,
    );
  }
}
