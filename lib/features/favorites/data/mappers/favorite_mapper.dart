import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Turns a stored row into the domain entity.
extension FavoriteRowToEntity on FavoriteRow {
  /// The [FavoriteCity] this row holds, with [addedAt] in UTC.
  FavoriteCity toEntity() => FavoriteCity(
    city: City(name: name, state: state, country: country, lat: lat, lon: lon),
    sortOrder: sortOrder,
    addedAt: addedAt.toUtc(),
  );
}
