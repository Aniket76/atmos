import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// Saved cities (F4 star, F7 list). F7 extends it.
abstract interface class FavoritesRepository {
  /// Emits whether [city] (matched on exact lat/lon) is saved, now and on
  /// every change.
  Stream<bool> watchIsFavorite(City city);

  /// Emits how many cities are saved, now and on every change.
  Stream<int> watchCount();

  /// How many cities are saved.
  Future<Result<int>> count();

  /// Saves [city]. Saving a city that is already saved succeeds and writes
  /// nothing.
  Future<Result<void>> add(City city);

  /// Removes [city]. Removing a city that isn't saved succeeds.
  Future<Result<void>> remove(City city);
}
