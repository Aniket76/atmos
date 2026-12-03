import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Saved cities (F4 star, F7 list).
abstract interface class FavoritesRepository {
  /// Emits whether [city] (matched on exact lat/lon) is saved, now and on
  /// every change.
  Stream<bool> watchIsFavorite(City city);

  /// Emits how many cities are saved, now and on every change.
  Stream<int> watchCount();

  /// How many cities are saved.
  Future<Result<int>> count();

  /// Saves [city] at the end of the list (sortOrder = the highest + 1). Saving
  /// a city that is already saved succeeds and writes nothing.
  Future<Result<void>> add(City city);

  /// Removes [city]. Removing a city that isn't saved succeeds.
  Future<Result<void>> remove(City city);

  /// Emits every saved city, ordered by sortOrder, now and on every change.
  Stream<List<FavoriteCity>> watchAll();

  /// Saves [ordered] as the new order: sortOrder 0…n-1. Cities not saved are
  /// ignored; saved cities missing from [ordered] keep their place after it.
  Future<Result<void>> reorder(List<City> ordered);

  /// Puts [favorite] back with its sortOrder and addedAt, moving the cities at
  /// or after that position down by one. Restoring a saved city writes
  /// nothing.
  Future<Result<void>> restore(FavoriteCity favorite);
}
