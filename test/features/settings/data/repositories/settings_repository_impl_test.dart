import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/utils/units.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:weather_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';

class _MockSettingsLocalDataSource extends Mock
    implements SettingsLocalDataSource;
class _MockAppLogger extends Mock implements AppLogger;

void main() {
  late _MockSettingsLocalDataSource local;
  late _MockAppLogger logger;
  late SettingsRepositoryImpl repository;

  setUp(() {
    local = _MockSettingsLocalDataSource();
    logger = _MockAppLogger();
    repository = SettingsRepositoryImpl(local, logger);
  });

  group('SettingsRepositoryImpl', () {
    test('returns Success with the data source settings', () async {
      final saved = AppSettings.defaults.copyWith(themeMode: AppThemeMode.dark);
      when(local.read).thenReturn(saved);

      expect(
        await repository.getSettings(),
        Result<AppSettings>.success(saved),
      );
    });

    test(
      'returns Err(CacheFailure) when the data source throws a CacheException',
      () async {
        when(local.read).thenThrow(const CacheException('disk'));

        expect(
          await repository.getSettings(),
          const Result<AppSettings>.err(Failure.cache()),
        );
      },
    );

    group('setHomeCity', () {
      const pune = City(name: 'Pune', country: 'IN', lat: 18.52, lon: 73.86);

      test('returns Success when the data source saves', () async {
        when(() => local.writeHomeCity(pune)).thenAnswer((_) async {});

        expect(
          await repository.setHomeCity(pune),
          const Result<void>.success(null),
        );
        verify(() => local.writeHomeCity(pune)).called(1);
      });

      test('returns Err(CacheFailure) when the data source throws a '
          'CacheException', () async {
        when(() => local.writeHomeCity(pune))
            .thenThrow(const CacheException('disk'));

        expect(
          await repository.setHomeCity(pune),
          const Result<void>.err(Failure.cache()),
        );
      });
    });

    group('preference setters', () {
      final cases =
          <
            (
              String,
              String,
              Future<Result<void>> Function(),
              Future<void> Function(),
            )
          >[
            (
              'setUnits',
              'units',
              () => repository.setUnits(Units.imperial),
              () => local.writeUnits(Units.imperial),
            ),
            (
              'setThemeMode',
              'themeMode',
              () => repository.setThemeMode(AppThemeMode.dark),
              () => local.writeThemeMode(AppThemeMode.dark),
            ),
            (
              'setLanguage',
              'locale',
              () => repository.setLanguage(AppLanguage.hi),
              () => local.writeLanguage(AppLanguage.hi),
            ),
          ];

      for (final (name, key, call, write) in cases) {
        test(
          '$name returns Success and passes the value on, logging nothing',
          () async {
            when(write).thenAnswer((_) async {});

            expect(await call(), const Result<void>.success(null));
            verify(write).called(1);
            verifyNever(() => logger.warning(any()));
          },
        );

        test('$name returns Err(CacheFailure) and warns with the key on a '
            'CacheException', () async {
          when(write).thenThrow(const CacheException('disk'));

          expect(await call(), const Result<void>.err(Failure.cache()));
          verify(() => logger.warning(any(that: contains(key)))).called(1);
        });
      }
    });

    group('getHomeCity', () {
      const pune = City(name: 'Pune', country: 'IN', lat: 18.52, lon: 73.86);

      test('returns Success with the city', () async {
        when(local.readHomeCity).thenReturn(pune);

        expect(
          await repository.getHomeCity(),
          const Result<City?>.success(pune),
        );
      });

      test('returns Success(null) when none is saved', () async {
        when(local.readHomeCity).thenReturn(null);

        expect(
          await repository.getHomeCity(),
          const Result<City?>.success(null),
        );
      });
    });
  });
}
