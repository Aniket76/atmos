import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/storage/database/app_database.dart';

void main() {
  late AppDatabase db;

  // A fixed UTC instant with milliseconds, to check nothing is truncated.
  final fetchedAt = DateTime.utc(2026, 12, 2, 9, 30, 15, 250);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  CachedWeatherCompanion cacheRow(String payload) =>
      CachedWeatherCompanion.insert(
        cacheKey: '28.61,77.21',
        cityJson: '{"name":"New Delhi"}',
        payloadJson: payload,
        fetchedAt: fetchedAt,
      );

  FavoritesCompanion favorite({String? state = 'Delhi'}) =>
      FavoritesCompanion.insert(
        name: 'New Delhi',
        state: Value(state),
        country: 'IN',
        lat: 28.6138954,
        lon: 77.2090057,
        addedAt: fetchedAt,
      );

  RecentSearchesCompanion recent(DateTime searchedAt) =>
      RecentSearchesCompanion.insert(
        name: 'Mumbai',
        country: 'IN',
        lat: 19.0785451,
        lon: 72.878176,
        searchedAt: searchedAt,
      );

  group('AppDatabase', () {
    test('is at schema version 2', () {
      expect(db.schemaVersion, 2);
    });

    test('creates the three tables with the documented names', () async {
      final rows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%' ORDER BY name",
          )
          .get();

      expect(rows.map((row) => row.read<String>('name')), [
        'cached_weather',
        'favorites',
        'recent_searches',
      ]);
    });

    test('adds sort_order to favorites in v2, defaulting to 0', () async {
      final columns = await db
          .customSelect("SELECT name FROM pragma_table_info('favorites')")
          .get();

      expect(columns.map((row) => row.read<String>('name')), [
        'id',
        'name',
        'state',
        'country',
        'lat',
        'lon',
        'added_at',
        'sort_order',
      ]);

      await db
          .into(db.favorites)
          .insert(
            FavoritesCompanion.insert(
              name: 'Mumbai',
              country: 'IN',
              lat: 19.0785451,
              lon: 72.878176,
              addedAt: DateTime.utc(2026, 12, 3),
            ),
          );
      expect((await db.select(db.favorites).getSingle()).sortOrder, 0);
    });
  });

  group('cached_weather', () {
    test('keeps one row per cache key, replacing the payload', () async {
      await db.into(db.cachedWeather).insert(cacheRow('{"v":1}'));
      await db
          .into(db.cachedWeather)
          .insertOnConflictUpdate(cacheRow('{"v":2}'));

      final rows = await db.select(db.cachedWeather).get();
      expect(rows.single.payloadJson, '{"v":2}');
    });

    test('rejects a second plain insert for the same key', () async {
      await db.into(db.cachedWeather).insert(cacheRow('{"v":1}'));

      expect(
        () => db.into(db.cachedWeather).insert(cacheRow('{"v":2}')),
        throwsA(isA<SqliteException>()),
      );
    });

    test('round-trips fetchedAt to the millisecond, in UTC', () async {
      await db.into(db.cachedWeather).insert(cacheRow('{}'));

      final row = await db.select(db.cachedWeather).getSingle();
      expect(row.fetchedAt, fetchedAt);
      expect(row.fetchedAt.isUtc, isTrue);
    });

    test('stores dates as ISO-8601 text', () async {
      await db.into(db.cachedWeather).insert(cacheRow('{}'));

      final raw = await db
          .customSelect('SELECT fetched_at FROM cached_weather')
          .getSingle();
      expect(raw.read<String>('fetched_at'), '2026-12-02T09:30:15.250Z');
    });
  });

  group('favorites', () {
    test('assigns ids and keeps an optional state', () async {
      final first = await db.into(db.favorites).insert(favorite());
      final second = await db
          .into(db.favorites)
          .insert(
            favorite(state: null)
                .copyWith(lat: const Value(51.5073), lon: const Value(-0.1277)),
          );

      final rows = await (db.select(
        db.favorites,
      )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
      expect([first, second], [1, 2]);
      expect(rows.map((row) => row.state), ['Delhi', null]);
      expect(rows.first.lat, 28.6138954);
    });

    test('rejects the same place twice', () async {
      await db.into(db.favorites).insert(favorite());

      expect(
        () => db.into(db.favorites).insert(favorite()),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('recent_searches', () {
    test('moves a place to the top when it is picked again', () async {
      await db.into(db.recentSearches).insert(recent(fetchedAt));
      final later = fetchedAt.add(const Duration(hours: 1));

      await db
          .into(db.recentSearches)
          .insert(
            recent(later),
            onConflict: DoUpdate(
              (_) => RecentSearchesCompanion(searchedAt: Value(later)),
              target: [db.recentSearches.lat, db.recentSearches.lon],
            ),
          );

      final rows = await db.select(db.recentSearches).get();
      expect(rows.single.searchedAt, later);
    });
  });
}
