import 'package:flutter/material.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/core/l10n/l10n.dart';

/// The Favourites title and the "5 of 10" counter (DESIGN.md §5.4).
///
/// [count] is null while loading, which hides the counter.
class FavoritesHeader extends StatelessWidget {
  /// Creates the header for [count] saved cities out of [max].
  const new({required this.max, this.count, super.key});

  /// Canvas `FavoritesFull`: the limit icon. Text and colour carry the state,
  /// so the icon is decorative.
  static const double iconSize = 14;

  /// How many cities are saved, or null while loading.
  final int? count;

  /// The most cities that can be saved (D6).
  final int max;

  @override
  Widget build(BuildContext context) {
    final count = this.count;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2, bottom: AppSpacing.s4),
      // A Wrap, so at large text the counter drops under the title.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s1,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.l10n.tabFavorites,
              style: context.text.headlineSmall,
            ),
          ),
          if (count != null) _Counter(count: count, max: max),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const new({required this.count, required this.max});

  final int count;
  final int max;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final full = count >= max;
    final color = full
        ? context.colors.warning
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Semantics(
      label: l10n.favoritesCountSemanticLabel(count: count, max: max),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (full) ...[
            Icon(
              Icons.info_outline_rounded,
              size: FavoritesHeader.iconSize,
              color: color,
            ),
            const SizedBox(width: AppSpacing.s1),
          ],
          Text(
            l10n.favoritesCount(count: count, max: max),
            style: context.text.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
