import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

part 'search_event.freezed.dart';

/// What the Search screen asks `SearchBloc` to do.
@freezed
sealed class SearchEvent with _$SearchEvent {
  /// The page opened: load the recent searches once.
  const factory started() = SearchStarted;

  /// The field text changed. Also sent by Retry and Clear. Waits for typing to
  /// pause, and a newer one replaces a search still running.
  const factory queryChanged(String query) = SearchQueryChanged;

  /// A result or a recent was tapped: remember it as a recent search.
  const factory resultSelected(City city) = SearchResultSelected;

  /// "Clear all" was confirmed. Dropped while one is running.
  const factory recentsCleared() = SearchRecentsCleared;
}
