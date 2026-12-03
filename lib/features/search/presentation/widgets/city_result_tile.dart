import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/place_label.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// One search result: the name with the typed prefix in bold, "State, Country"
/// and a country chip (DESIGN.md §5.3).
class CityResultTile extends StatelessWidget {
  /// Creates the tile for [city]. [query] is what the user typed.
  const new({
    required this.city,
    required this.query,
    required this.onTap,
    super.key,
  });

  /// Tall enough for two lines and a 48 dp tap target.
  static const double minHeight = 64;

  /// The result.
  final City city;

  /// The typed text, used to bold the matching prefix.
  final String query;

  /// Called when the tile is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      minTileHeight: minHeight,
      // A two-line tile goes "compact" and ignores minTileHeight, so the
      // padding is what keeps it at least [minHeight] tall.
      minVerticalPadding: AppSpacing.s3,
      leading: Icon(Icons.location_on_outlined, color: scheme.onSurfaceVariant),
      title: _MatchedName(name: city.name, query: query),
      subtitle: Text(
        PlaceLabel.of(
          state: city.state,
          country: city.country,
          l10n: context.l10n,
        ),
      ),
      trailing: _CountryChip(code: city.country),
      onTap: onTap,
    );
  }
}

class _MatchedName extends StatelessWidget {
  const new({required this.name, required this.query});

  final String name;
  final String query;

  @override
  Widget build(BuildContext context) {
    final typed = query.trim().toLowerCase();
    if (typed.isEmpty ||
        typed.length > name.length ||
        !name.toLowerCase().startsWith(typed)) {
      return Text(name);
    }
    // 700 against 400 follows the canvas: the title style is already 600, so
    // a 600 prefix would show no difference (spec Q7).
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: name.substring(0, typed.length),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: name.substring(typed.length),
            style: const TextStyle(fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}

class _CountryChip extends StatelessWidget {
  const new({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The code is already in the subtitle, so a screen reader skips the chip.
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: AppRadius.borderSm,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s2,
            vertical: AppSpacing.s1,
          ),
          child: Text(
            code,
            style: context.text.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
