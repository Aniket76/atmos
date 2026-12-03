import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/search/data/datasources/recent_searches_local_data_source.dart';

void main() {
  late AppDatabase db;
  late RecentSearchesLocalDataSource dataSource;
  final base = DateTime.utc(2026, 12, 3, 6);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dataSource = RecentSearchesLocalDataSource(db);
  });
  tearDown(() => db.close());

  Future<void> upsert({
    String name = 'Pune',
    double lat = 18.52,
    double lon = 73.86,
    String? state = 'Maharashtra',
    DateTime? at,
    int keep = 10,
  }) => dataSource.upsert(
    name: name,
    state: state,
    country: 'IN',
    lat: lat,
    lon: lon,
    searchedAt: at ?? base,
    keep: keep,
  );

  Future<List<String>> names({int limit = 20}) async => [
    for (final row in await dataSource.newest(limit: limit)) row.name,
  ];

  test('newest returns rows by searchedAt desc', () async {
    await upsert(
      name: 'B',
      lat: 2,
      lon: 2,
      at: base.add(const Duration(hours: 1)),
    );
    await upsert(name: 'A', lat: 1, lon: 1);
    await upsert(
      name: 'C',
      lat: 3,
      lon: 3,
      at: base.add(const Duration(hours: 2)),
    );

    expect(await names(), ['C', 'B', 'A']);
  });

  test('newest breaks ties on the same searchedAt by id desc', () async {
    await upsert(name: 'First', lat: 1, lon: 1);
    await upsert(name: 'Second', lat: 2, lon: 2);

    expect(await names(), ['Second', 'First']);
  });

  test('newest honours the limit', () async {
    for (var i = 0; i < 4; i++) {
      await upsert(
        name: 'City$i',
        lat: i.toDouble(),
        lon: 0,
        at: base.add(Duration(minutes: i)),
      );
    }

    expect(await names(limit: 2), ['City3', 'City2']);
  });

  test('upsert inserts a new city with every field', () async {
    final at = DateTime.utc(2026, 12, 3, 6, 0, 15, 250);
    await upsert(at: at);

    final row = (await dataSource.newest(limit: 1)).single;
    expect(row.name, 'Pune');
    expect(row.state, 'Maharashtra');
    expect(row.country, 'IN');
    expect(row.lat, 18.52);
    expect(row.lon, 73.86);
    expect(row.searchedAt.toUtc(), at);
  });

  test('upsert stores a null state', () async {
    await upsert(state: null);

    expect((await dataSource.newest(limit: 1)).single.state, isNull);
  });

  test('upsert of the same lat/lon updates name, state, country and '
      'searchedAt and keeps one row', () async {
    await upsert();
    final before = (await dataSource.newest(limit: 1)).single;
    final later = base.add(const Duration(hours: 1));

    await dataSource.upsert(
      name: 'Poona',
      country: 'XX',
      lat: 18.52,
      lon: 73.86,
      searchedAt: later,
      keep: 10,
    );

    final rows = await dataSource.newest(limit: 10);
    expect(rows, hasLength(1));
    expect(rows.single.id, before.id);
    expect(rows.single.name, 'Poona');
    expect(rows.single.state, isNull);
    expect(rows.single.country, 'XX');
    expect(rows.single.searchedAt.toUtc(), later);
  });

  test('a repeated pick moves the city to the top', () async {
    await upsert(name: 'A', lat: 1, lon: 1);
    await upsert(
      name: 'B',
      lat: 2,
      lon: 2,
      at: base.add(const Duration(minutes: 1)),
    );
    await upsert(
      name: 'A',
      lat: 1,
      lon: 1,
      at: base.add(const Duration(minutes: 2)),
    );

    expect(await names(), ['A', 'B']);
  });

  test('keeps only the newest 10 after 11 distinct cities', () async {
    for (var i = 0; i < 11; i++) {
      await upsert(
        name: 'City$i',
        lat: i.toDouble(),
        lon: 0,
        at: base.add(Duration(minutes: i)),
      );
    }

    final all = await names();
    expect(all, hasLength(10));
    expect(all.first, 'City10');
    expect(all, isNot(contains('City0')));
  });

  test('trims with the keep it is given', () async {
    for (var i = 0; i < 5; i++) {
      await upsert(
        name: 'City$i',
        lat: i.toDouble(),
        lon: 0,
        at: base.add(Duration(minutes: i)),
        keep: 3,
      );
    }

    expect(await names(), ['City4', 'City3', 'City2']);
  });

  test('clear deletes every row', () async {
    await upsert(name: 'A', lat: 1, lon: 1);
    await upsert(name: 'B', lat: 2, lon: 2);

    await dataSource.clear();

    expect(await names(), isEmpty);
  });

  test('throws CacheException when the table is broken', () async {
    await db.customStatement('DROP TABLE recent_searches');

    await expectLater(
      dataSource.newest(limit: 1),
      throwsA(isA<CacheException>()),
    );
    await expectLater(upsert(), throwsA(isA<CacheException>()));
    await expectLater(dataSource.clear(), throwsA(isA<CacheException>()));
  });
}
