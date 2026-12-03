import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/favorites/data/mappers/favorite_mapper.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';

void main() {
  FavoriteRow row({String? state = 'Maharashtra', DateTime? addedAt}) =>
      FavoriteRow(
        id: 7,
        name: 'Pune',
        state: state,
        country: 'IN',
        lat: 18.52,
        lon: 73.86,
        addedAt: addedAt ?? DateTime.utc(2026, 12, 3, 6),
        sortOrder: 3,
      );

  test('maps every field', () {
    final favorite = row().toEntity();

    expect(
      favorite.city,
      const City(
        name: 'Pune',
        state: 'Maharashtra',
        country: 'IN',
        lat: 18.52,
        lon: 73.86,
      ),
    );
    expect(favorite.sortOrder, 3);
    expect(favorite.addedAt, DateTime.utc(2026, 12, 3, 6));
  });

  test('keeps a null state', () {
    expect(row(state: null).toEntity().city.state, isNull);
  });

  test('returns addedAt in UTC', () {
    final local = DateTime.utc(2026, 12, 3, 6).toLocal();

    final favorite = row(addedAt: local).toEntity();

    expect(favorite.addedAt.isUtc, isTrue);
    expect(favorite.addedAt, DateTime.utc(2026, 12, 3, 6));
  });
}
