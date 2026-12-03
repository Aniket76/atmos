import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/features/weather/data/datasources/weather_local_data_source.dart';

void main() {
  late AppDatabase db;
  late WeatherLocalDataSource dataSource;
  final fetchedAt = DateTime.utc(2026, 12, 3, 6, 0, 15, 250);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dataSource = WeatherLocalDataSource(db);
  });
  tearDown(() => db.close());

  Future<void> write(String payload) => dataSource.write(
    key: '18.52,73.86',
    cityJson: '{"name":"Pune"}',
    payloadJson: payload,
    fetchedAt: fetchedAt,
  );

  test('returns null for a key that is not cached', () async {
    expect(await dataSource.read('1.00,2.00'), isNull);
  });

  test('reads back what it wrote', () async {
    await write('{"a":1}');

    final row = (await dataSource.read('18.52,73.86'))!;

    expect(row.cityJson, '{"name":"Pune"}');
    expect(row.payloadJson, '{"a":1}');
    expect(row.fetchedAt, fetchedAt);
    expect(row.fetchedAt.isUtc, isTrue);
  });

  test('overwrites the row for the same key', () async {
    await write('{"a":1}');
    await write('{"a":2}');

    expect((await dataSource.read('18.52,73.86'))!.payloadJson, '{"a":2}');
    expect(await db.select(db.cachedWeather).get(), hasLength(1));
  });

  test('throws CacheException when the table is broken', () async {
    await db.customStatement('DROP TABLE cached_weather');

    await expectLater(
      dataSource.read('18.52,73.86'),
      throwsA(isA<CacheException>()),
    );
    await expectLater(write('{}'), throwsA(isA<CacheException>()));
  });
}
