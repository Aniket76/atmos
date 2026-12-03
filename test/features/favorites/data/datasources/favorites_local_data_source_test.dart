import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/favorites/data/datasources/favorites_local_data_source.dart';

void main() {
  late AppDatabase db;
  late FavoritesLocalDataSource dataSource;
  final addedAt = DateTime.utc(2026, 12, 3, 6, 0, 15, 250);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dataSource = FavoritesLocalDataSource(db);
  });
  tearDown(() => db.close());

  Future<void> insert({
    String name = 'Pune',
    double lat = 18.52,
    double lon = 73.86,
    String? state = 'Maharashtra',
  }) => dataSource.insert(
    name: name,
    state: state,
    country: 'IN',
    lat: lat,
    lon: lon,
    addedAt: addedAt,
  );

  Future<List<T>> collect<T>(
    Stream<T> stream,
    Future<void> Function() act,
  ) async {
    final values = <T>[];
    final subscription = stream.listen(values.add);
    await pumpEventQueue();
    await act();
    await pumpEventQueue();
    await subscription.cancel();
    return values;
  }

  test('watchIsFavorite emits false, then true after insert, then false '
      'after delete', () async {
    final values = <bool>[];
    final subscription = dataSource
        .watchIsFavorite(18.52, 73.86)
        .listen(values.add);
    await pumpEventQueue();
    await insert();
    await pumpEventQueue();
    await dataSource.delete(18.52, 73.86);
    await pumpEventQueue();
    await subscription.cancel();

    expect(values, [false, true, false]);
  });

  test('watchIsFavorite does not re-emit on an unrelated insert', () async {
    final values = await collect(
      dataSource.watchIsFavorite(18.52, 73.86),
      () => insert(name: 'Mumbai', lat: 19.07, lon: 72.87),
    );

    expect(values, [false]);
  });

  test('watchIsFavorite matches exact coordinates only', () async {
    await insert();

    final values = await collect(
      dataSource.watchIsFavorite(18.521, 73.86),
      () async {},
    );

    expect(values, [false]);
  });

  test('watchCount emits 0, 1, 0', () async {
    final values = <int>[];
    final subscription = dataSource.watchCount().listen(values.add);
    await pumpEventQueue();
    await insert();
    await pumpEventQueue();
    await dataSource.delete(18.52, 73.86);
    await pumpEventQueue();
    await subscription.cancel();

    expect(values, [0, 1, 0]);
  });

  test('count returns the number of rows', () async {
    await insert();
    await insert(name: 'Mumbai', lat: 19.07, lon: 72.87);

    expect(await dataSource.count(), 2);
  });

  test('inserting the same lat/lon twice keeps one row', () async {
    await insert();
    await insert(name: 'Poona');

    final rows = await db.select(db.favorites).get();

    expect(rows, hasLength(1));
    expect(rows.single.name, 'Pune');
  });

  test('stores a null state', () async {
    await insert(state: null);

    expect((await db.select(db.favorites).getSingle()).state, isNull);
  });

  test('stores addedAt as given', () async {
    await insert();

    final row = await db.select(db.favorites).getSingle();

    expect(row.addedAt.toUtc(), addedAt);
  });

  test('deleting a missing row does not throw', () async {
    await expectLater(dataSource.delete(1, 2), completes);
  });

  Future<void> insertRow(
    String name, {
    required int sortOrder,
    required DateTime at,
  }) => db
      .into(db.favorites)
      .insert(
        FavoritesCompanion.insert(
          name: name,
          country: 'IN',
          lat: name.codeUnitAt(0).toDouble(),
          lon: 70,
          addedAt: at,
          sortOrder: Value(sortOrder),
        ),
      );

  Future<List<String>> names() async => [
    for (final r in await dataSource.watchAll().first) r.name,
  ];

  Future<List<int>> orders() async => [
    for (final r in await dataSource.watchAll().first) r.sortOrder,
  ];

  test('watchAll emits rows by sortOrder, then addedAt, then id', () async {
    await insertRow('c', sortOrder: 1, at: DateTime.utc(2026, 12));
    await insertRow('b', sortOrder: 0, at: DateTime.utc(2026, 12, 2));
    await insertRow('a', sortOrder: 0, at: DateTime.utc(2026, 12));
    await insertRow('d', sortOrder: 1, at: DateTime.utc(2026, 12));

    expect(await names(), ['a', 'b', 'c', 'd']);
  });

  test(
    'watchAll emits again after an insert, a delete and a reorder',
    () async {
      final values = await collect(dataSource.watchAll(), () async {
        await insert();
        await insert(name: 'Mumbai', lat: 19.07, lon: 72.87);
        await dataSource.reorder([
          (lat: 19.07, lon: 72.87),
          (lat: 18.52, lon: 73.86),
        ]);
        await dataSource.delete(19.07, 72.87);
      });

      expect(values.map((rows) => rows.map((r) => r.name).toList()), [
        <String>[],
        ['Pune'],
        ['Pune', 'Mumbai'],
        ['Mumbai', 'Pune'],
        ['Pune'],
      ]);
    },
  );

  test('insert appends: sortOrder 0, 1, 2', () async {
    await insert();
    await insert(name: 'Mumbai', lat: 19.07, lon: 72.87);
    await insert(name: 'Delhi', lat: 28.6, lon: 77.2);

    expect(await orders(), [0, 1, 2]);
  });

  test('insert after a delete still uses the highest sortOrder + 1', () async {
    await insert();
    await insert(name: 'Mumbai', lat: 19.07, lon: 72.87);
    await dataSource.delete(18.52, 73.86);
    await insert(name: 'Delhi', lat: 28.6, lon: 77.2);

    expect(await names(), ['Mumbai', 'Delhi']);
    expect(await orders(), [1, 2]);
  });

  test(
    'inserting the same lat/lon twice keeps one row and its sortOrder',
    () async {
      await insert();
      await insert(name: 'Mumbai', lat: 19.07, lon: 72.87);
      await insert(name: 'Poona');

      expect(await names(), ['Pune', 'Mumbai']);
      expect(await orders(), [0, 1]);
    },
  );

  Future<void> insertThree() async {
    await insert();
    await insert(name: 'Mumbai', lat: 19.07, lon: 72.87);
    await insert(name: 'Delhi', lat: 28.6, lon: 77.2);
  }

  test('reorder writes 0…n-1 in the given order', () async {
    await insertThree();

    await dataSource.reorder([
      (lat: 28.6, lon: 77.2),
      (lat: 18.52, lon: 73.86),
      (lat: 19.07, lon: 72.87),
    ]);

    expect(await names(), ['Delhi', 'Pune', 'Mumbai']);
    expect(await orders(), [0, 1, 2]);
  });

  test('reorder ignores cities that are not saved', () async {
    await insertThree();

    await dataSource.reorder([
      (lat: 1, lon: 1),
      (lat: 28.6, lon: 77.2),
      (lat: 28.6, lon: 77.2),
    ]);

    expect(await names(), ['Delhi', 'Pune', 'Mumbai']);
    expect(await orders(), [0, 1, 2]);
  });

  test('reorder puts unlisted cities after the listed ones, in their old '
      'order', () async {
    await insertThree();

    await dataSource.reorder([(lat: 19.07, lon: 72.87)]);

    expect(await names(), ['Mumbai', 'Pune', 'Delhi']);
    expect(await orders(), [0, 1, 2]);
  });

  test('restore shifts rows at or after the position and inserts with the '
      'given sortOrder and addedAt', () async {
    await insert();
    await insert(name: 'Mumbai', lat: 19.07, lon: 72.87);
    final savedAt = DateTime.utc(2026, 11, 1, 8);

    await dataSource.restore(
      name: 'Delhi',
      country: 'IN',
      lat: 28.6,
      lon: 77.2,
      addedAt: savedAt,
      sortOrder: 1,
    );

    final rows = await dataSource.watchAll().first;
    expect(rows.map((r) => r.name), ['Pune', 'Delhi', 'Mumbai']);
    expect(rows.map((r) => r.sortOrder), [0, 1, 2]);
    expect(rows[1].addedAt.toUtc(), savedAt);
    expect(rows[1].state, isNull);
  });

  test('restore of a saved city writes nothing', () async {
    await insert();
    await insert(name: 'Mumbai', lat: 19.07, lon: 72.87);

    await dataSource.restore(
      name: 'Pune',
      country: 'IN',
      lat: 18.52,
      lon: 73.86,
      addedAt: addedAt,
      sortOrder: 0,
    );

    expect(await names(), ['Pune', 'Mumbai']);
    expect(await orders(), [0, 1]);
  });

  test('throws CacheException when the table is broken', () async {
    await db.customStatement('DROP TABLE favorites');

    await expectLater(dataSource.count(), throwsA(isA<CacheException>()));
    await expectLater(insert(), throwsA(isA<CacheException>()));
    await expectLater(
      dataSource.delete(18.52, 73.86),
      throwsA(isA<CacheException>()),
    );
    await expectLater(
      dataSource.reorder([(lat: 18.52, lon: 73.86)]),
      throwsA(isA<CacheException>()),
    );
    await expectLater(
      dataSource.restore(
        name: 'Pune',
        country: 'IN',
        lat: 18.52,
        lon: 73.86,
        addedAt: addedAt,
        sortOrder: 0,
      ),
      throwsA(isA<CacheException>()),
    );
  });
}
