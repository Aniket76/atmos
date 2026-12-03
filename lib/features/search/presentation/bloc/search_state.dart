import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';

part 'search_state.freezed.dart';

/// One-shot feedback the page shows as a snackbar.
enum SearchNotice {
  /// "Clear all" failed; the recents stay.
  clearFailed,
}

/// What the Search screen shows.
@freezed
sealed class SearchState with _$SearchState {
  /// The page just opened; nothing is loaded yet.
  const factory initial() = SearchInitial;

  /// The field is empty: the recent searches, or the empty state when there
  /// are none.
  const factory idle({
    /// The recent searches, newest first.
    required List<RecentSearch> recents,

    /// Feedback to show once, then dropped by the next emission.
    SearchNotice? notice,
  }) = SearchIdle;

  /// A search for [query] is running.
  const factory loading({
    /// The trimmed query.
    required String query,
  }) = SearchLoading;

  /// Cities matching [query], in the API's order.
  const factory results({
    /// The trimmed query, used to bold the matching prefix.
    required String query,

    /// The matches.
    required List<City> cities,
  }) = SearchResults;

  /// Nothing matches [query].
  const factory noResults({
    /// The trimmed query.
    required String query,
  }) = SearchNoResults;

  /// The search failed for lack of a connection.
  const factory offline({
    /// The trimmed query.
    required String query,

    /// Recent searches, which still open from the cache.
    required List<RecentSearch> recents,
  }) = SearchOffline;

  /// The search failed for another reason.
  const factory failure({
    /// The trimmed query, so Retry can search again.
    required String query,

    /// Why it failed.
    required Failure failure,
  }) = SearchFailure;
}
