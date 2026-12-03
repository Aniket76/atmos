import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/location/coordinates.dart';
import 'package:weather_app/core/utils/clock.dart';
import 'package:weather_app/features/favorites/domain/entities/add_favorite_outcome.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/favorites/domain/usecases/refresh_favorites_weather_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/remove_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/reorder_favorites_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/restore_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_use_case.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorite_item.dart';
import 'package:weather_app/features/favorites/presentation/cubit/favorites_state.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/domain/entities/weather_bundle.dart';
import 'package:weather_app/features/weather/domain/usecases/get_cached_weather_use_case.dart';

typedef _Key = (double, double);

/// A list from the database with the cached weather read for new cities.
typedef _Listing = ({
  List<FavoriteCity> list,
  Map<_Key, WeatherBundle> weather,
});

/// Drives the Favourites tab: follows the saved cities in Drift (D1 cache
/// first), refreshes their weather, and removes (with Undo) and reorders them.
@injectable
class FavoritesCubit extends Cubit<FavoritesState> {
  /// Creates the cubit.
  new(
    this._watchFavorites,
    this._getCachedWeather,
    this._refreshWeather,
    this._removeFavorite,
    this._restoreFavorite,
    this._reorderFavorites,
    this._clock,
  ) : super(const FavoritesState.loading());

  final WatchFavorites _watchFavorites;
  final GetCachedWeather _getCachedWeather;
  final RefreshFavoritesWeather _refreshWeather;
  final RemoveFavorite _removeFavorite;
  final RestoreFavorite _restoreFavorite;
  final ReorderFavorites _reorderFavorites;
  final Clock _clock;

  StreamSubscription<void>? _subscription;
  _Listing _lastListing = (list: const [], weather: const {});

  // Removals whose write hasn't finished: the stream may still list them, but
  // a Dismissible left in the tree would throw, so they stay hidden.
  final _pendingRemovals = <_Key>{};

  // The last removed item, so Undo shows its weather without a cache read.
  final _removed = <_Key, FavoriteItem>{};

  // While a reorder is being written the stream's list is held back, so the
  // dragged order doesn't flicker back.
  bool _reorderPending = false;
  _Listing? _deferred;

  bool _openRefreshDone = false;
  Future<void>? _refreshing;

  static _Key _key(City city) => (city.lat, city.lon);

  static bool _isNetworkFailure(Result<WeatherBundle> result) =>
      switch (result) {
        Err(failure: NetworkFailure()) => true,
        Err() || Success() => false,
      };

  /// Starts following the database. Called once by the page's
  /// `BlocProvider.create`.
  void start() {
    // asyncMap handles one list at a time, in order, so two quick database
    // changes can't apply out of order while a cache read is awaited.
    _subscription = _watchFavorites()
        .asyncMap(_withCachedWeather)
        .listen(_onList);
  }

  /// Fetches fresh weather for every favourite (pull to refresh). A second
  /// pull while one runs joins it.
  Future<void> refreshAll() {
    if (_refreshing case final running?) return running;
    final cities = [for (final item in _items) item.favorite.city];
    if (cities.isEmpty) return Future.value();
    return _refreshing = _refresh(
      cities,
      all: true,
    ).whenComplete(() => _refreshing = null);
  }

  /// Re-reads the cache for every favourite, with no network. Called when the
  /// user comes back from City weather, which may have refreshed some.
  Future<void> cacheReloaded() async {
    final items = _items;
    final reads = await Future.wait([
      for (final item in items) _readCache(item.favorite.city),
    ]);
    if (isClosed) return;
    final fresh = {
      for (final (index, bundle) in reads.indexed)
        _key(items[index].favorite.city): ?bundle,
    };
    if (_loaded case final loaded?) {
      _emitLoaded([
        for (final item in loaded.items)
          if (fresh[_key(item.favorite.city)] case final bundle?)
            item.copyWith(weather: bundle, refreshFailure: null)
          else
            item,
      ], isRefreshing: loaded.isRefreshing);
    }
  }

  /// Hides [favorite] at once and removes it. The page shows "removed" with
  /// Undo, or "failed" when the write fails and the tile comes back.
  Future<void> remove(FavoriteCity favorite) async {
    final loaded = _loaded;
    if (loaded == null) return;
    final key = _key(favorite.city);
    final index = loaded.items.indexWhere((i) => _key(i.favorite.city) == key);
    if (index < 0) return;
    final item = loaded.items[index];
    _removed
      ..clear()
      ..[key] = item;
    _pendingRemovals.add(key);
    // Before the first await: a swiped Dismissible must leave the list now.
    _emitLoaded([
      ...loaded.items.take(index),
      ...loaded.items.skip(index + 1),
    ], isRefreshing: loaded.isRefreshing);

    final result = await _removeFavorite(favorite.city);
    _pendingRemovals.remove(key);
    if (isClosed) return;
    switch (result) {
      case Success():
        _emitNotice(FavoritesNotice.removed(favorite));
      case Err(:final failure):
        if (_loaded case final current?) {
          final items = [...current.items]
            ..insert(index.clamp(0, current.items.length), item);
          _emitLoaded(
            items,
            isRefreshing: current.isRefreshing,
            notice: FavoritesNotice.failed(failure),
          );
        }
    }
  }

  /// Puts back [favorite], removed moments ago. The database stream brings
  /// the tile back with its old weather.
  Future<void> undoRemove(FavoriteCity favorite) async {
    final result = await _restoreFavorite(favorite);
    if (isClosed) return;
    switch (result) {
      case Success(value: AddFavoriteOutcome.added):
        break;
      case Success(value: AddFavoriteOutcome.limitReached):
        _emitNotice(const FavoritesNotice.limitReached());
      case Err(:final failure):
        _emitNotice(FavoritesNotice.failed(failure));
    }
  }

  /// Moves the tile at [oldIndex] to [newIndex], where [newIndex] is the
  /// tile's final place (what `ReorderableListView.onReorderItem` reports),
  /// and saves the order.
  Future<void> reorder(int oldIndex, int newIndex) async {
    final loaded = _loaded;
    if (loaded == null) return;
    if (newIndex == oldIndex) return;
    final items = [...loaded.items];
    items.insert(newIndex, items.removeAt(oldIndex));
    _reorderPending = true;
    // Before the first await, so the dropped tile doesn't jump back.
    _emitLoaded(items, isRefreshing: loaded.isRefreshing);

    final result = await _reorderFavorites([
      for (final item in items) item.favorite.city,
    ]);
    _reorderPending = false;
    final deferred = _deferred;
    _deferred = null;
    if (isClosed) return;
    switch (result) {
      case Success():
        if (deferred != null) _applyListing(deferred);
      case Err(:final failure):
        // Back to the database order, as the stream last reported it.
        _applyListing(
          deferred ?? _lastListing,
          notice: FavoritesNotice.failed(failure),
        );
    }
  }

  FavoritesLoaded? get _loaded => switch (state) {
    final FavoritesLoaded loaded => loaded,
    FavoritesLoading() => null,
  };

  List<FavoriteItem> get _items => _loaded?.items ?? const [];

  Future<WeatherBundle?> _readCache(City city) async =>
      switch (await _getCachedWeather(
        Coordinates(lat: city.lat, lon: city.lon),
      )) {
        Success(:final value) => value,
        // The repository logs it; no cache is the same as a miss here.
        Err() => null,
      };

  Future<_Listing> _withCachedWeather(List<FavoriteCity> list) async {
    final known = {
      for (final item in _items) _key(item.favorite.city),
      ..._removed.keys,
    };
    final unknown = [
      for (final f in list)
        if (!known.contains(_key(f.city))) f.city,
    ];
    final reads = await Future.wait([for (final c in unknown) _readCache(c)]);
    return (
      list: list,
      weather: {
        for (final (index, bundle) in reads.indexed)
          _key(unknown[index]): ?bundle,
      },
    );
  }

  void _onList(_Listing listing) {
    if (isClosed) return;
    _lastListing = listing;
    if (_reorderPending) {
      _deferred = listing;
      return;
    }
    _applyListing(listing);
  }

  void _applyListing(_Listing listing, {FavoritesNotice? notice}) {
    final current = {for (final i in _items) _key(i.favorite.city): i};
    final now = _clock.now();
    final items = <FavoriteItem>[];
    final added = <_Key>{};
    for (final favorite in listing.list) {
      final key = _key(favorite.city);
      if (_pendingRemovals.contains(key)) continue;
      if (current[key] case final existing?) {
        items.add(existing.copyWith(favorite: favorite));
      } else {
        added.add(key);
        items.add(
          FavoriteItem(
            favorite: favorite,
            weather: _removed[key]?.weather ?? listing.weather[key],
          ),
        );
      }
    }

    // First list: everything missing or stale (D1). Later: only new cities
    // with no cache.
    final firstList = !_openRefreshDone;
    _openRefreshDone = true;
    bool needsFetch(FavoriteItem item) => switch (item.weather) {
      null => firstList || added.contains(_key(item.favorite.city)),
      final bundle => firstList && bundle.restampedAt(now).isStale,
    };
    final fetching = {
      for (final item in items)
        if (needsFetch(item)) _key(item.favorite.city),
    };
    final marked = [
      for (final item in items)
        if (fetching.contains(_key(item.favorite.city)) && item.weather == null)
          item.copyWith(isLoading: true)
        else
          item,
    ];
    _emitLoaded(
      marked,
      isRefreshing: _loaded?.isRefreshing ?? false,
      notice: notice,
    );
    if (fetching.isNotEmpty) {
      unawaited(
        _refresh([
          for (final item in marked)
            if (fetching.contains(_key(item.favorite.city))) item.favorite.city,
        ], all: false),
      );
    }
  }

  Future<void> _refresh(List<City> cities, {required bool all}) async {
    if (all) {
      if (_loaded case final loaded?) {
        _emitLoaded(loaded.items, isRefreshing: true);
      }
    }
    final results = await _refreshWeather(cities);
    if (isClosed) return;
    final loaded = _loaded;
    if (loaded == null) return;
    // Matched against the current list: a city removed meanwhile is dropped.
    final items = [
      for (final item in loaded.items)
        switch (results[item.favorite.city]) {
          Success(:final value) => item.copyWith(
            weather: value,
            refreshFailure: null,
            isLoading: false,
          ),
          Err(:final failure) => item.copyWith(
            refreshFailure: failure,
            isLoading: false,
          ),
          null => item,
        },
    ];
    final offline =
        all && results.isNotEmpty && results.values.every(_isNetworkFailure);
    _emitLoaded(
      items,
      isRefreshing: !all && loaded.isRefreshing,
      notice: offline ? const FavoritesNotice.offline() : null,
    );
  }

  /// Emits [items] as of now. Weather is restamped so a tile turns "Saved …
  /// ago" as soon as a refresh fails and the old data stays.
  void _emitLoaded(
    List<FavoriteItem> items, {
    required bool isRefreshing,
    FavoritesNotice? notice,
  }) {
    final now = _clock.now();
    emit(
      FavoritesState.loaded(
        items: [
          for (final item in items)
            item.copyWith(weather: item.weather?.restampedAt(now)),
        ],
        now: now,
        isRefreshing: isRefreshing,
        notice: notice,
      ),
    );
  }

  // The page shows a notice when it changes, so an identical repeat needs a
  // cleared state in between.
  void _emitNotice(FavoritesNotice notice) {
    final loaded = _loaded;
    if (loaded == null) return;
    if (loaded.notice == notice) {
      emit(loaded.copyWith(notice: null));
    }
    emit(loaded.copyWith(notice: notice));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
