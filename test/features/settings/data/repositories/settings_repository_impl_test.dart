import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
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
  });
}
