import 'package:weather_app/features/favorites/domain/entities/favorite_city.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

/// A second city next to `pune` in `weather_fixtures.dart`.
const mumbai = City(
  name: 'Mumbai',
  state: 'Maharashtra',
  country: 'IN',
  lat: 19.0785451,
  lon: 72.878176,
);

/// A saved [city] at [sortOrder], saved at [addedAt] (default 2026-12-03 06:00
/// UTC).
FavoriteCity favorite(City city, {int sortOrder = 0, DateTime? addedAt}) =>
    FavoriteCity(
      city: city,
      sortOrder: sortOrder,
      addedAt: addedAt ?? DateTime.utc(2026, 12, 3, 6),
    );
