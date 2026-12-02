import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:weather_app/features/settings/domain/usecases/get_settings_use_case.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

void main() {
  late _MockSettingsRepository repository;
  late GetSettings getSettings;

  setUp(() {
    repository = _MockSettingsRepository();
    getSettings = GetSettings(repository);
  });

  group('GetSettings', () {
    test('returns the settings when the repository succeeds', () async {
      final saved = AppSettings.defaults.copyWith(themeMode: AppThemeMode.dark);
      when(repository.getSettings)
          .thenAnswer((_) async => Result<AppSettings>.success(saved));

      expect(await getSettings(), Result<AppSettings>.success(saved));
      verify(repository.getSettings).called(1);
    });

    test('returns the failure when the repository fails', () async {
      when(
        repository.getSettings,
      ).thenAnswer((_) async => const Result<AppSettings>.err(Failure.cache()));

      expect(
        await getSettings(),
        const Result<AppSettings>.err(Failure.cache()),
      );
    });
  });
}
