import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_item.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_tile_status.dart';

import '../../../../helpers/favorites_fixtures.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  final saved = favorite(pune);

  test('is loading with no weather while loading', () {
    expect(
      FavoriteItem(favorite: saved, isLoading: true).status,
      FavoriteTileStatus.loading,
    );
  });

  test('is unavailable with no weather when not loading', () {
    expect(
      FavoriteItem(favorite: saved).status,
      FavoriteTileStatus.unavailable,
    );
  });

  test('is refreshFailed when a non-network refresh failed', () {
    final item = FavoriteItem(
      favorite: saved,
      weather: bundle(),
      refreshFailure: const Failure.server(),
    );

    expect(item.status, FavoriteTileStatus.refreshFailed);
  });

  test('is stale for stale weather with no failure or a network failure', () {
    final stale = bundle(isStale: true);

    expect(
      FavoriteItem(favorite: saved, weather: stale).status,
      FavoriteTileStatus.stale,
    );
    expect(
      FavoriteItem(
        favorite: saved,
        weather: stale,
        refreshFailure: const Failure.network(),
      ).status,
      FavoriteTileStatus.stale,
    );
  });

  test('is fresh for fresh weather, also after a network failure', () {
    expect(
      FavoriteItem(favorite: saved, weather: bundle()).status,
      FavoriteTileStatus.fresh,
    );
    expect(
      FavoriteItem(
        favorite: saved,
        weather: bundle(),
        refreshFailure: const Failure.network(),
      ).status,
      FavoriteTileStatus.fresh,
    );
  });
}
