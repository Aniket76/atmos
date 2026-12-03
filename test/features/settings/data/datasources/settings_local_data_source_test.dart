import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';
import 'package:weather_app/core/storage/preferences/preferences_store.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';

import '../../../../helpers/failing_preferences.dart';

class _MockAppLogger extends Mock implements AppLogger;

void main() {
  late _MockAppLogger logger;

  late PreferencesStore store;

  // Built the same way as RegisterModule.preferences, on [platform].
  Future<SettingsLocalDataSource> dataSourceOn(
    SharedPreferencesAsyncPlatform platform,
  ) async {
    SharedPreferencesAsyncPlatform.instance = platform;
    store = PreferencesStore(
      await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: PreferenceKey.allowList,
        ),
      ),
    );
    return SettingsLocalDataSource(store, logger);
  }

  // A fresh store on [saved] values.
  Future<SettingsLocalDataSource> dataSourceWith(Map<String, Object> saved) =>
      dataSourceOn(InMemorySharedPreferencesAsync.withData(saved));

  setUp(() => logger = _MockAppLogger());

  group('SettingsLocalDataSource', () {
    test('returns the defaults when nothing is saved', () async {
      final dataSource = await dataSourceWith({});

      expect(dataSource.read(), AppSettings.defaults);
      verifyNever(() => logger.warning(any()));
    });

    test('reads saved units, theme mode and language', () async {
      final dataSource = await dataSourceWith({
        'units': 'imperial',
        'themeMode': 'dark',
        'locale': 'hi',
      });

      expect(
        dataSource.read(),
        const AppSettings(
          units: Units.imperial,
          themeMode: AppThemeMode.dark,
          language: AppLanguage.hi,
        ),
      );
    });

    test(
      'falls back to metric and logs a warning when units is "kelvin"',
      () async {
        final dataSource = await dataSourceWith({'units': 'kelvin'});

        expect(dataSource.read().units, Units.metric);
        verify(() => logger.warning(any(that: contains('units "kelvin"'))))
            .called(1);
      },
    );

    test('falls back to system theme and logs a warning when themeMode is '
        '"purple"', () async {
      final dataSource = await dataSourceWith({'themeMode': 'purple'});

      expect(dataSource.read().themeMode, AppThemeMode.system);
      verify(() => logger.warning(any(that: contains('themeMode "purple"'))))
          .called(1);
    });

    test('falls back to the device language and logs a warning when locale is '
        '"fr"', () async {
      final dataSource = await dataSourceWith({'locale': 'fr'});

      expect(dataSource.read().language, isNull);
      verify(() => logger.warning(any(that: contains('locale "fr"'))))
          .called(1);
    });

    test('keeps the valid fields when another field is unparseable', () async {
      final dataSource = await dataSourceWith({
        'themeMode': 'purple',
        'units': 'imperial',
        'locale': 'hi',
      });

      expect(
        dataSource.read(),
        const AppSettings(
          units: Units.imperial,
          themeMode: AppThemeMode.system,
          language: AppLanguage.hi,
        ),
      );
      verify(() => logger.warning(any())).called(1);
    });

    test('logs nothing when every saved value is valid', () async {
      final dataSource = await dataSourceWith({
        'units': 'metric',
        'themeMode': 'light',
        'locale': 'en',
      });

      dataSource.read();

      verifyNever(() => logger.warning(any()));
    });

    group('preference writes', () {
      test('writeUnits stores the name under units', () async {
        final dataSource = await dataSourceWith({});

        await dataSource.writeUnits(Units.imperial);

        expect(store.getString(PreferenceKey.units), 'imperial');
      });

      test('writeThemeMode stores the name under themeMode', () async {
        final dataSource = await dataSourceWith({});

        await dataSource.writeThemeMode(AppThemeMode.dark);

        expect(store.getString(PreferenceKey.themeMode), 'dark');
      });

      test('writeLanguage stores the name under locale', () async {
        final dataSource = await dataSourceWith({});

        await dataSource.writeLanguage(AppLanguage.hi);

        expect(store.getString(PreferenceKey.locale), 'hi');
      });

      test('round-trips every value through read()', () async {
        final dataSource = await dataSourceWith({});

        for (final units in Units.values) {
          await dataSource.writeUnits(units);
          expect(dataSource.read().units, units);
        }
        for (final mode in AppThemeMode.values) {
          await dataSource.writeThemeMode(mode);
          expect(dataSource.read().themeMode, mode);
        }
        for (final language in AppLanguage.values) {
          await dataSource.writeLanguage(language);
          expect(dataSource.read().language, language);
        }
      });

      test(
        'each write throws a CacheException when the disk write fails',
        () async {
          final dataSource = await dataSourceOn(FailingPreferences());

          await expectLater(
            dataSource.writeUnits(Units.imperial),
            throwsA(isA<CacheException>()),
          );
          await expectLater(
            dataSource.writeThemeMode(AppThemeMode.dark),
            throwsA(isA<CacheException>()),
          );
          await expectLater(
            dataSource.writeLanguage(AppLanguage.hi),
            throwsA(isA<CacheException>()),
          );
        },
      );

      test('keeps the new value readable after a failed write', () async {
        final dataSource = await dataSourceOn(FailingPreferences());

        await expectLater(
          dataSource.writeUnits(Units.imperial),
          throwsA(isA<CacheException>()),
        );

        expect(dataSource.read().units, Units.imperial);
      });
    });

    group('writeHomeCity', () {
      const pune = City(
        name: 'Pune',
        state: 'Maharashtra',
        country: 'IN',
        lat: 18.52,
        lon: 73.86,
      );

      test('saves the city as JSON under homeCity', () async {
        final dataSource = await dataSourceWith({});

        await dataSource.writeHomeCity(pune);

        expect(
          store.getString(PreferenceKey.homeCity),
          '{"name":"Pune","country":"IN","lat":18.52,"lon":73.86,'
          '"state":"Maharashtra"}',
        );
      });

      test('throws a CacheException when the write fails', () async {
        final dataSource = await dataSourceOn(FailingPreferences());

        await expectLater(
          dataSource.writeHomeCity(pune),
          throwsA(isA<CacheException>()),
        );
      });
    });

    group('readHomeCity', () {
      const saved =
          '{"name":"Pune","country":"IN","lat":18.52,"lon":73.86,'
          '"state":"Maharashtra"}';

      test('returns null when nothing is saved', () async {
        final dataSource = await dataSourceWith({});

        expect(dataSource.readHomeCity(), isNull);
        verifyNever(() => logger.warning(any()));
      });

      test('reads the saved city', () async {
        final dataSource = await dataSourceWith({'homeCity': saved});

        expect(
          dataSource.readHomeCity(),
          const City(
            name: 'Pune',
            state: 'Maharashtra',
            country: 'IN',
            lat: 18.52,
            lon: 73.86,
          ),
        );
      });

      for (final (label, raw) in const [
        ('text that is not JSON', 'not json'),
        ('JSON that is not an object', '[1,2]'),
        ('an object missing fields', '{"name":"Pune"}'),
      ]) {
        test('returns null and warns for $label', () async {
          final dataSource = await dataSourceWith({'homeCity': raw});

          expect(dataSource.readHomeCity(), isNull);
          verify(() => logger.warning(any(that: isNot(contains('18.52')))))
              .called(1);
        });
      }
    });
  });
}
