import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

part 'favorite_city.freezed.dart';

/// A saved city and its place in the user's list.
///
/// Identity is `city.lat` / `city.lon`.
@freezed
abstract class FavoriteCity with _$FavoriteCity {
  /// Creates a favourite for [city] at position [sortOrder].
  const factory({
    /// The saved place.
    required City city,

    /// Position in the user's list, 0 first.
    required int sortOrder,

    /// When the city was saved, in UTC.
    required DateTime addedAt,
  }) = _FavoriteCity;
}
