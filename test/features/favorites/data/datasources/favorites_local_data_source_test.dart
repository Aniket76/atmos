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

  test('throws CacheException when the table is broken', () async {
    await db.customStatement('DROP TABLE favorites');

    await expectLater(dataSource.count(), throwsA(isA<CacheException>()));
    await expectLater(insert(), throwsA(isA<CacheException>()));
    await expectLater(
      dataSource.delete(18.52, 73.86),
      throwsA(isA<CacheException>()),
    );
  });
}
