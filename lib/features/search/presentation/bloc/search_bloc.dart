import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';
import 'package:weather_app/features/search/domain/usecases/clear_recent_searches_use_case.dart';
import 'package:weather_app/features/search/domain/usecases/get_recent_searches_use_case.dart';
import 'package:weather_app/features/search/domain/usecases/save_recent_search_use_case.dart';
import 'package:weather_app/features/search/domain/usecases/search_cities_use_case.dart';
import 'package:weather_app/features/search/presentation/bloc/search_event.dart';
import 'package:weather_app/features/search/presentation/bloc/search_state.dart';

/// Finds cities as the user types, and keeps the recent searches.
///
/// A query runs once typing pauses for [debounce]; a newer query replaces one
/// still running, so a late answer is never shown (`restartable`). Navigation
/// is the page's job, not the Bloc's.
@injectable
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  /// Creates the Bloc on its use cases.
  new(
    this._searchCities,
    this._getRecents,
    this._saveRecent,
    this._clearRecents,
  ) : super(const SearchState.initial()) {
    on<SearchStarted>(_onStarted);
    on<SearchQueryChanged>(
      _onQueryChanged,
      transformer: _debounceRestartable(debounce, skip: _isCurrentQuery),
    );
    on<SearchResultSelected>(_onResultSelected);
    on<SearchRecentsCleared>(_onRecentsCleared, transformer: droppable());
  }

  /// How long typing must pause before a search runs (CLAUDE.md "State
  /// management").
  static const debounce = Duration(milliseconds: 400);

  final SearchCities _searchCities;
  final GetRecentSearches _getRecents;
  final SaveRecentSearch _saveRecent;
  final ClearRecentSearches _clearRecents;

  /// Whether [event] repeats the query already showing or running.
  ///
  /// Read when the debounced event arrives. It must be checked **before**
  /// `restartable`: once an event reaches the handler, `restartable` has
  /// already cancelled the running search, and skipping then would leave the
  /// screen on the loading skeleton for good.
  bool _isCurrentQuery(SearchQueryChanged event) {
    final trimmed = event.query.trim();
    return trimmed.isNotEmpty &&
        switch (state) {
          SearchLoading(:final query) ||
          SearchResults(:final query) ||
          SearchNoResults(:final query) => query == trimmed,
          SearchInitial() ||
          SearchIdle() ||
          SearchOffline() ||
          SearchFailure() => false,
        };
  }

  Future<void> _onStarted(
    SearchStarted event,
    Emitter<SearchState> emit,
  ) async {
    final recents = await _recentsOrEmpty();
    // A search may have begun while the recents were loading; don't replace it.
    if (state case SearchInitial()) emit(SearchState.idle(recents: recents));
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(SearchState.idle(recents: await _recentsOrEmpty()));
      return;
    }
    emit(SearchState.loading(query: query));
    switch (await _searchCities(query)) {
      case Success(value: []):
        emit(SearchState.noResults(query: query));
      case Success(:final value):
        emit(SearchState.results(query: query, cities: value));
      case Err(:final failure):
        switch (failure) {
          case NetworkFailure():
            emit(
              SearchState.offline(
                query: query,
                recents: await _recentsOrEmpty(),
              ),
            );
          case NotFoundFailure():
            emit(SearchState.noResults(query: query));
          case ServerFailure() ||
              UnauthorizedFailure() ||
              RateLimitFailure() ||
              CacheFailure() ||
              UnknownFailure() ||
              // Can't come from a name search; listed so a new Failure case is
              // a compile error here.
              LocationPermissionDeniedFailure() ||
              LocationPermanentlyDeniedFailure() ||
              LocationServiceDisabledFailure():
            emit(SearchState.failure(query: query, failure: failure));
        }
    }
  }

  Future<void> _onResultSelected(
    SearchResultSelected event,
    Emitter<SearchState> emit,
  ) async {
    // The result is ignored: the repository logs a failure, the page navigates
    // either way, and nothing on screen depends on it.
    await _saveRecent(event.city);
  }

  Future<void> _onRecentsCleared(
    SearchRecentsCleared event,
    Emitter<SearchState> emit,
  ) async {
    final SearchIdle current;
    switch (state) {
      case final SearchIdle idle:
        current = idle;
      case SearchInitial() ||
          SearchLoading() ||
          SearchResults() ||
          SearchNoResults() ||
          SearchOffline() ||
          SearchFailure():
        return;
    }
    // Drop an old notice first so a second failure is a new state and shows
    // its snackbar again.
    if (current.notice != null) emit(current.copyWith(notice: null));
    switch (await _clearRecents()) {
      case Success():
        emit(const SearchState.idle(recents: []));
      case Err():
        emit(
          SearchState.idle(
            recents: current.recents,
            notice: SearchNotice.clearFailed,
          ),
        );
    }
  }

  Future<List<RecentSearch>> _recentsOrEmpty() async =>
      switch (await _getRecents()) {
        Success(:final value) => value,
        Err() => const [],
      };
}

EventTransformer<E> _debounceRestartable<E>(
  Duration duration, {
  required bool Function(E) skip,
}) =>
    (events, mapper) => restartable<E>().call(
      events.debounce(duration).where((event) => !skip(event)),
      mapper,
    );
