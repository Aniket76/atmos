import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/storage/database/app_database.dart';

import 'generated/schema.dart';

// Checks the tables in code against the snapshots in drift_schemas/.
//
// After changing a table: bump `schemaVersion`, add the migration step, run
// `dart run drift_dev make-migrations`, then add an upgrade test here for the
// new step (make-migrations writes a template for each step from v2 on).
// v1 → v2 (F7) adds favorites.sortOrder and numbers existing rows.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  group('AppDatabase schema', () {
    test('has a snapshot for every version up to schemaVersion', () {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      expect(GeneratedHelper.versions, [
        for (var v = 1; v <= db.schemaVersion; v++) v,
      ]);
    });

    test('creates exactly the latest snapshot on a fresh install, so a table '
        'edited in place fails here', () async {
      // Empty database: onCreate builds every table from the current code.
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, db.schemaVersion);
    });
  });
  group('v1 → v2', () {
    const insertFavorite =
        'INSERT INTO favorites (id, name, state, country, lat, lon, added_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)';

    test('upgrades the v1 schema to v2', () async {
      final schema = await verifier.schemaAt(1);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, 2);
    });

    test('numbers existing favourites by addedAt, ties by id, and keeps every '
        'column', () async {
      final schema = await verifier.schemaAt(1);
      // Raw SQL, so the test doesn't depend on the v1 snapshot's data classes.
      // Ids 1 and 3 share a time. added_at is ISO-8601 UTC text, as Drift
      // writes a DateTime.
      final rows = <(int, String?, DateTime)>[
        (1, 'Maharashtra', DateTime.utc(2026, 12, 3, 6)),
        (2, null, DateTime.utc(2026, 12, 1, 6)),
        (3, 'Karnataka', DateTime.utc(2026, 12, 3, 6)),
        (4, 'Delhi', DateTime.utc(2026, 12, 2, 6)),
      ];
      for (final (id, state, addedAt) in rows) {
        schema.rawDatabase.execute(insertFavorite, [
          id,
          'City $id',
          state,
          'IN',
          10.0 + id,
          70.0 + id,
          addedAt.toIso8601String(),
        ]);
      }

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 2);

      final migrated = await (db.select(
        db.favorites,
      )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
      expect(migrated.map((r) => r.sortOrder), [2, 0, 3, 1]);
      for (final (index, row) in migrated.indexed) {
        final (id, state, addedAt) = rows[index];
        expect(row.id, id);
        expect(row.name, 'City $id');
        expect(row.state, state);
        expect(row.country, 'IN');
        expect(row.lat, 10.0 + id);
        expect(row.lon, 70.0 + id);
        expect(row.addedAt.toUtc(), addedAt);
      }
    });

    test('leaves cached_weather and recent_searches rows untouched', () async {
      final schema = await verifier.schemaAt(1);
      schema.rawDatabase
        ..execute(
          'INSERT INTO cached_weather (cache_key, city_json, payload_json, '
          'fetched_at) VALUES (?, ?, ?, ?)',
          ['18.52,73.86', '{"n":1}', '{"p":1}', '2026-12-03T06:00:00.000Z'],
        )
        ..execute(
          'INSERT INTO recent_searches (name, country, lat, lon, searched_at) '
          'VALUES (?, ?, ?, ?, ?)',
          ['Pune', 'IN', 18.52, 73.86, '2026-12-03T06:00:00.000Z'],
        );

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 2);

      final cache = await db.select(db.cachedWeather).getSingle();
      expect(cache.cacheKey, '18.52,73.86');
      expect(cache.cityJson, '{"n":1}');
      expect(cache.payloadJson, '{"p":1}');
      final recent = await db.select(db.recentSearches).getSingle();
      expect(recent.name, 'Pune');
      expect(recent.lat, 18.52);
    });

    test('upgrades an empty favourites table', () async {
      final schema = await verifier.schemaAt(1);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, 2);

      expect(await db.select(db.favorites).get(), isEmpty);
    });
  });
}
