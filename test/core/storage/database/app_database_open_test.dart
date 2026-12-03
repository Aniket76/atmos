import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/storage/database/app_database.dart';

import '../../../helpers/fake_path_provider.dart';

// Its own file: drift warns when two AppDatabase instances are open at once,
// and the other database tests keep an in-memory one open.
void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('app_database_open');
    fakePathProvider(directory.path);
  });

  tearDown(() async {
    tearDownFakePathProvider();
    await directory.delete(recursive: true);
  });

  group('AppDatabase.open', () {
    test('creates weather_app.sqlite in the documents directory on the first '
        'query', () async {
      final db = AppDatabase.open();
      addTearDown(db.close);
      final file = File('${directory.path}/${AppDatabase.fileName}.sqlite');

      await db
          .into(db.cachedWeather)
          .insert(
            CachedWeatherCompanion.insert(
              cacheKey: '28.61,77.21',
              cityJson: '{}',
              payloadJson: '{}',
              fetchedAt: DateTime.utc(2026, 12, 2),
            ),
          );

      expect(file.existsSync(), isTrue);
    });

    test('keeps data across reopening the file', () async {
      final first = AppDatabase.open();
      await first
          .into(first.recentSearches)
          .insert(
            RecentSearchesCompanion.insert(
              name: 'Pune',
              country: 'IN',
              lat: 18.52,
              lon: 73.85,
              searchedAt: DateTime.utc(2026, 12, 2),
            ),
          );
      await first.close();

      final second = AppDatabase.open();
      addTearDown(second.close);
      final rows = await second.select(second.recentSearches).get();

      expect(rows.single.name, 'Pune');
      expect(rows.single.state, isNull);
      final version = await second
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 2);
    });
  });
}
