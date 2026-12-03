import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/domain/entities/recent_search.dart';

/// Turns a stored row into the domain entity.
extension RecentSearchRowToEntity on RecentSearchRow {
  /// The [RecentSearch] this row holds, with [searchedAt] in UTC.
  RecentSearch toEntity() => RecentSearch(
    city: City(name: name, state: state, country: country, lat: lat, lon: lon),
    searchedAt: searchedAt.toUtc(),
  );
}
