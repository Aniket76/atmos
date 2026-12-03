import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

part 'recent_search.freezed.dart';

/// A city the user picked from Search, and when (UTC).
///
/// Search keeps the newest `SaveRecentSearch.maxRecents`.
@freezed
abstract class RecentSearch with _$RecentSearch {
  /// Creates a recent search of [city] made at [searchedAt].
  const factory({
    /// The picked city.
    required City city,

    /// When it was picked, in UTC.
    required DateTime searchedAt,
  }) = _RecentSearch;
}
