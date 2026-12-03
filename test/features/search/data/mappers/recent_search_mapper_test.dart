import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/data/mappers/recent_search_mapper.dart';

void main() {
  final at = DateTime.utc(2026, 12, 3, 6);

  test('maps every field', () {
    final row = RecentSearchRow(
      id: 1,
      name: 'Pune',
      state: 'Maharashtra',
      country: 'IN',
      lat: 18.5204,
      lon: 73.8567,
      searchedAt: at,
    );

    final entity = row.toEntity();

    expect(
      entity.city,
      const City(
        name: 'Pune',
        state: 'Maharashtra',
        country: 'IN',
        lat: 18.5204,
        lon: 73.8567,
      ),
    );
    expect(entity.searchedAt, at);
  });

  test('keeps a null state', () {
    final row = RecentSearchRow(
      id: 1,
      name: 'Singapore',
      country: 'SG',
      lat: 1.28,
      lon: 103.85,
      searchedAt: at,
    );

    expect(row.toEntity().city.state, isNull);
  });

  test('returns searchedAt in UTC', () {
    final row = RecentSearchRow(
      id: 1,
      name: 'Pune',
      country: 'IN',
      lat: 18.5204,
      lon: 73.8567,
      searchedAt: at.toLocal(),
    );

    final entity = row.toEntity();

    expect(entity.searchedAt.isUtc, isTrue);
    expect(entity.searchedAt, at);
  });
}
