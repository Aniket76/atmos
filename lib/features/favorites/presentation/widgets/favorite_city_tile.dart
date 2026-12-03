import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:weather_app/app/theme/extensions/context_theme_x.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/app/theme/tokens/app_spacing.dart';
import 'package:weather_app/app/theme/tokens/app_typography.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/utils/condition_label.dart';
import 'package:weather_app/core/utils/condition_tint_mapper.dart';
import 'package:weather_app/core/utils/date_formatter.dart';
import 'package:weather_app/core/utils/unit_formatter.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/core/utils/weather_icon_mapper.dart';
import 'package:weather_app/core/widgets/app_loader.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_tile_status.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';

/// One saved city in the Favourites list (DESIGN.md §5.4): a drag handle, the
/// name with "Country · condition" or a status line, the condition icon in a
/// tinted well, and the temperature.
///
/// It reads as one button to a screen reader, with a "Remove" action. The
/// handle is its own node, labelled "Reorder Mumbai".
class FavoriteCityTile extends StatelessWidget {
  /// Creates a tile for [city]. [index] is its place in the reorderable list.
  const new({
    required this.city,
    required this.weather,
    required this.units,
    required this.now,
    required this.status,
    required this.index,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  /// The tile is at least this tall, so it is an easy tap target.
  static const double minHeight = 80;

  /// Size of the condition well.
  static const double wellSize = 44;

  /// Size of the condition icon inside the well.
  static const double iconSize = 32;

  /// The temperature is at least this wide, so the numbers line up.
  static const double tempMinWidth = AppSpacing.s12;

  /// Size of the clock icon on a status line.
  static const double statusIconSize = 14;

  /// From this text scale the temperature moves under the well, the same rule
  /// as the Home hero.
  static const double stackedTextScale = 1.6;

  /// The saved place.
  final City city;

  /// Cached or fetched weather, or null when there is none.
  final WeatherBundle? weather;

  /// Which unit system to show.
  final Units units;

  /// The current time, so the "Saved … ago" age matches the whole list.
  final DateTime now;

  /// Which line the tile shows under the name.
  final FavoriteTileStatus status;

  /// Position in the reorderable list, for the drag handle.
  final int index;

  /// Called when the tile is tapped.
  final VoidCallback onTap;

  /// Called by the "Remove" screen reader action, which does what a swipe
  /// does.
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >= stackedTextScale;
    final copy = _TileCopy(
      l10n: context.l10n,
      city: city,
      weather: weather,
      units: units,
      now: now,
      status: status,
    );
    final nameAndLine = Expanded(
      child: _NameAndLine(city: city, copy: copy, status: status),
    );
    final well = _Well(weather: weather);
    final temp = _Temp(copy: copy, status: status);

    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderMd,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.s1,
              end: AppSpacing.s4,
              top: AppSpacing.s3,
              bottom: AppSpacing.s3,
            ),
            child: Row(
              children: [
                _Handle(city: city, index: index),
                const SizedBox(width: AppSpacing.s1),
                Expanded(
                  child: Semantics(
                    button: true,
                    onTap: onTap,
                    label: copy.semanticLabel,
                    customSemanticsActions: {
                      CustomSemanticsAction(label: context.l10n.remove):
                          onRemove,
                    },
                    excludeSemantics: true,
                    child: stacked
                        ? Row(
                            children: [
                              nameAndLine,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  well,
                                  const SizedBox(height: AppSpacing.s1),
                                  temp,
                                ],
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              nameAndLine,
                              const SizedBox(width: AppSpacing.s3),
                              well,
                              const SizedBox(width: AppSpacing.s3),
                              temp,
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The words a tile shows and reads out, built once per build so the visible
/// text and the merged label can't drift apart.
class _TileCopy {
  const new({
    required this.l10n,
    required this.city,
    required this.weather,
    required this.units,
    required this.now,
    required this.status,
  });

  final AppLocalizations l10n;
  final City city;
  final WeatherBundle? weather;
  final Units units;
  final DateTime now;
  final FavoriteTileStatus status;

  /// "26°", or null when there is no weather.
  String? get temperature => switch (weather) {
    final WeatherBundle w => _format(w.current.temp),
    null => null,
  };

  /// A temperature for the loading bone, which is never read.
  String get placeholderTemperature =>
      _format(WeatherBundle.placeholder().current.temp);

  String _format(double celsius) => l10n.degreesValue(value: _number(celsius));

  // The label adds "degrees" itself, so it takes the number without the °.
  String _number(double celsius) =>
      UnitFormatter(units: units, locale: l10n.localeName).temperature(celsius);

  /// "IN · Rain", or null when there is no weather.
  String? get subtitle => switch (weather) {
    final WeatherBundle w => l10n.favoriteSubtitle(
      country: city.country,
      condition: ConditionLabel.of(w.current.condition.code, l10n),
    ),
    null => null,
  };

  /// "Saved 25 min ago" or "Couldn't refresh · saved 3 h ago", or null for the
  /// other statuses.
  String? get warningLine {
    final fetchedAt = weather?.fetchedAt;
    if (fetchedAt == null) return null;
    final age = DateFormatter.age(fetchedAt: fetchedAt, now: now, l10n: l10n);
    return switch (status) {
      FavoriteTileStatus.stale => l10n.favoriteSavedAgo(age: age),
      FavoriteTileStatus.refreshFailed => l10n.favoriteRefreshFailed(age: age),
      FavoriteTileStatus.fresh ||
      FavoriteTileStatus.loading ||
      FavoriteTileStatus.unavailable => null,
    };
  }

  /// The one label a screen reader hears for the tile.
  String get semanticLabel {
    final w = weather;
    final fresh = w == null
        ? city.name
        : l10n.favoriteTileSemanticLabel(
            city: city.name,
            country: city.country,
            temp: _number(w.current.temp),
            condition: ConditionLabel.of(w.current.condition.code, l10n),
          );
    return switch (status) {
      FavoriteTileStatus.fresh => fresh,
      FavoriteTileStatus.stale ||
      FavoriteTileStatus.refreshFailed => switch (warningLine) {
        final String line => l10n.favoriteTileStatusSemanticLabel(
          label: fresh,
          status: line,
        ),
        null => fresh,
      },
      FavoriteTileStatus.loading => l10n.favoriteLoadingSemanticLabel(
        city: city.name,
      ),
      FavoriteTileStatus.unavailable => l10n.favoriteTileStatusSemanticLabel(
        label: city.name,
        status: l10n.favoriteLoadFailed,
      ),
    };
  }
}

class _Handle extends StatelessWidget {
  const new({required this.city, required this.index});

  final City city;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.l10n.reorderCity(city: city.name),
      child: ReorderableDragStartListener(
        index: index,
        child: SizedBox.square(
          dimension: AppSpacing.s12,
          child: Icon(
            Icons.drag_indicator_rounded,
            color: context.colors.inkFaint,
          ),
        ),
      ),
    );
  }
}

class _NameAndLine extends StatelessWidget {
  const new({required this.city, required this.copy, required this.status});

  final City city;
  final _TileCopy copy;
  final FavoriteTileStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = context.text.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          city.name,
          style: context.text.titleMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        switch (status) {
          FavoriteTileStatus.fresh => Text(copy.subtitle ?? '', style: muted),
          FavoriteTileStatus.stale || FavoriteTileStatus.refreshFailed =>
            _StatusLine(text: copy.warningLine ?? ''),
          // The bone stands in for the subtitle; its text is never read.
          FavoriteTileStatus.loading => AppLoader(
            child: Text(_placeholderSubtitle(context), style: muted),
          ),
          FavoriteTileStatus.unavailable => Text(
            context.l10n.favoriteLoadFailed,
            style: muted,
          ),
        },
      ],
    );
  }

  static String _placeholderSubtitle(BuildContext context) {
    final placeholder = WeatherBundle.placeholder();
    return context.l10n.favoriteSubtitle(
      country: placeholder.city.country,
      condition: ConditionLabel.of(
        placeholder.current.condition.code,
        context.l10n,
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final warning = context.colors.warning;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          // Lines the 14 icon up with the first line of text.
          padding: const EdgeInsets.only(top: AppSpacing.s1),
          child: Icon(
            Icons.schedule_rounded,
            size: FavoriteCityTile.statusIconSize,
            color: warning,
          ),
        ),
        const SizedBox(width: AppSpacing.s1),
        Flexible(
          child: Text(
            text,
            style: context.text.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: warning,
            ),
          ),
        ),
      ],
    );
  }
}

class _Well extends StatelessWidget {
  const new({required this.weather});

  final WeatherBundle? weather;

  @override
  Widget build(BuildContext context) {
    final w = weather;
    final color = switch (w) {
      final WeatherBundle b =>
        context.conditions
            .of(
              ConditionTintMapper.keyFor(
                code: b.current.condition.code,
                isDay: b.current.condition.isDay,
              ),
            )
            .container,
      null => Theme.of(context).colorScheme.surfaceContainer,
    };

    return SizedBox.square(
      dimension: FavoriteCityTile.wellSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppRadius.borderSm,
        ),
        child: switch (w) {
          final WeatherBundle b => Center(
            child:
                WeatherIconMapper.iconFor(
                  code: b.current.condition.code,
                  isDay: b.current.condition.isDay,
                ).svg(
                  width: FavoriteCityTile.iconSize,
                  height: FavoriteCityTile.iconSize,
                  excludeFromSemantics: true,
                ),
          ),
          null => null,
        },
      ),
    );
  }
}

class _Temp extends StatelessWidget {
  const new({required this.copy, required this.status});

  final _TileCopy copy;
  final FavoriteTileStatus status;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.tempTile.copyWith(
      color: Theme.of(context).colorScheme.onSurface,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: FavoriteCityTile.tempMinWidth,
      ),
      child: switch (status) {
        FavoriteTileStatus.unavailable => const SizedBox.shrink(),
        FavoriteTileStatus.loading => AppLoader(
          child: Text(
            copy.placeholderTemperature,
            style: style,
            textAlign: TextAlign.end,
          ),
        ),
        FavoriteTileStatus.fresh ||
        FavoriteTileStatus.stale ||
        FavoriteTileStatus.refreshFailed => Text(
          copy.temperature ?? '',
          style: style,
          textAlign: TextAlign.end,
        ),
      },
    );
  }
}
