import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/app/initial_settings.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/usecases/get_settings_use_case.dart';

class _MockGetSettings extends Mock implements GetSettings;

class _MockAppLogger extends Mock implements AppLogger;

void main() {
  late _MockGetSettings getSettings;
  late _MockAppLogger logger;

  setUp(() {
    getSettings = _MockGetSettings();
    logger = _MockAppLogger();
  });

  group('loadInitialSettings', () {
    test('returns the saved settings when GetSettings succeeds', () async {
      final saved = AppSettings.defaults.copyWith(themeMode: AppThemeMode.dark);
      when(getSettings.call)
          .thenAnswer((_) async => Result<AppSettings>.success(saved));

      expect(
        await loadInitialSettings(getSettings: getSettings, logger: logger),
        saved,
      );
      verifyNever(() => logger.warning(any()));
    });

    test(
      'returns AppSettings.defaults and logs a warning when GetSettings fails '
      'with CacheFailure',
      () async {
        when(getSettings.call).thenAnswer(
          (_) async => const Result<AppSettings>.err(Failure.cache()),
        );

        expect(
          await loadInitialSettings(getSettings: getSettings, logger: logger),
          AppSettings.defaults,
        );
        verify(() => logger.warning(any(that: contains('using defaults'))))
            .called(1);
      },
    );
  });
}
