import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/entities/add_favorite_outcome.dart';
import 'package:weather_app/features/favorites/domain/usecases/add_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/remove_favorite_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_favorites_count_use_case.dart';
import 'package:weather_app/features/favorites/domain/usecases/watch_is_favorite_use_case.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/weather/presentation/cubit/favorite_toggle_state.dart';

/// Drives the City weather star: whether the city is saved, and the add or
/// remove a tap runs.
///
/// The star follows the database streams, so a change made elsewhere shows
/// live and a tap never flips the icon on its own.
@injectable
class FavoriteToggleCubit extends Cubit<FavoriteToggleState> {
  /// Creates the cubit for [_city].
  new(
    this._watchIsFavorite,
    this._watchCount,
    this._addFavorite,
    this._removeFavorite,
    @factoryParam this._city,
  ) : super(const FavoriteToggleState.loading());

  final WatchIsFavorite _watchIsFavorite;
  final WatchFavoritesCount _watchCount;
  final AddFavorite _addFavorite;
  final RemoveFavorite _removeFavorite;
  final City _city;

  bool? _isFavorite;
  int? _count;
  StreamSubscription<bool>? _favoriteSubscription;
  StreamSubscription<int>? _countSubscription;

  /// Starts watching the database. Called once by the page's
  /// `BlocProvider.create`.
  void start() {
    _favoriteSubscription = _watchIsFavorite(_city).listen((value) {
      _isFavorite = value;
      _emitReady();
    });
    _countSubscription = _watchCount().listen((value) {
      _count = value;
      _emitReady();
    });
  }

  /// Adds the city, or removes it when it is saved. Ignored while loading or
  /// while an earlier tap is still running.
  Future<void> toggle() async {
    switch (state) {
      case FavoriteToggleLoading() || FavoriteToggleReady(isUpdating: true):
        return;
      case FavoriteToggleReady(isFavorite: true) && final current:
        emit(current.copyWith(isUpdating: true, notice: null));
        switch (await _removeFavorite(_city)) {
          case Success():
            _settle();
          case Err(:final failure):
            _settle(FavoriteToggleNotice.failed(failure));
        }
      case FavoriteToggleReady(isAtLimit: true) && final current:
        // Cleared first so the page's listener sees a change on every tap.
        if (current.notice != null) emit(current.copyWith(notice: null));
        emit(
          current.copyWith(notice: const FavoriteToggleNotice.limitReached()),
        );
      case FavoriteToggleReady() && final current:
        emit(current.copyWith(isUpdating: true, notice: null));
        switch (await _addFavorite(_city)) {
          case Success(value: AddFavoriteOutcome.added):
            _settle();
          case Success(value: AddFavoriteOutcome.limitReached):
            _settle(const FavoriteToggleNotice.limitReached());
          case Err(:final failure):
            _settle(FavoriteToggleNotice.failed(failure));
        }
    }
  }

  void _emitReady() {
    final isFavorite = _isFavorite;
    final count = _count;
    if (isFavorite == null || count == null) return;
    emit(
      FavoriteToggleState.ready(
        isFavorite: isFavorite,
        isAtLimit: count >= AddFavorite.maxFavorites,
        isUpdating: switch (state) {
          FavoriteToggleReady(:final isUpdating) => isUpdating,
          FavoriteToggleLoading() => false,
        },
      ),
    );
  }

  /// Ends an update from the current state, because a stream emission may
  /// have landed while the use case ran.
  void _settle([FavoriteToggleNotice? notice]) {
    if (isClosed) return;
    // The state never goes back to loading once a toggle has started.
    if (state case FavoriteToggleReady() && final current) {
      emit(current.copyWith(isUpdating: false, notice: notice));
    }
  }

  @override
  Future<void> close() async {
    await _favoriteSubscription?.cancel();
    await _countSubscription?.cancel();
    await super.close();
  }
}
