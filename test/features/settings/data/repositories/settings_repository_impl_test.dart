import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:weather_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';

class _MockSettingsLocalDataSource extends Mock
    implements SettingsLocalDataSource;

void main() {
  late _MockSettingsLocalDataSource local;
  late SettingsRepositoryImpl repository;

  setUp(() {
    local = _MockSettingsLocalDataSource();
    repository = SettingsRepositoryImpl(local);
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
