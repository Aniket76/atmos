import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_tile_status.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';

part 'favorite_item.freezed.dart';

/// One row of the Favourites list: the saved city and what is known about its
/// weather.
@freezed
abstract class FavoriteItem with _$FavoriteItem {
  /// Creates an item.
  const factory({
    /// The saved city and its place in the list.
    required FavoriteCity favorite,

    /// Cached or fetched weather, or null when there is none.
    WeatherBundle? weather,

    /// Whether a fetch for this city is running.
    @Default(false) bool isLoading,

    /// Why the last refresh failed, or null.
    Failure? refreshFailure,
  }) = _FavoriteItem;

  const new _();

  /// What the tile shows besides the name.
  FavoriteTileStatus get status => switch ((weather, refreshFailure)) {
    (null, _) =>
      isLoading ? FavoriteTileStatus.loading : FavoriteTileStatus.unavailable,
    // A network failure doesn't mark the tile: the stale line (or the
    // offline snackbar) already says so.
    (WeatherBundle(:final isStale), NetworkFailure() || null) =>
      isStale ? FavoriteTileStatus.stale : FavoriteTileStatus.fresh,
    (WeatherBundle(), _?) => FavoriteTileStatus.refreshFailed,
  };
}
