import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:weather_app/features/settings/domain/usecases/update_theme_mode_use_case.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

void main() {
  late _MockSettingsRepository repository;
  late UpdateThemeMode updateThemeMode;

  setUp(() {
    repository = _MockSettingsRepository();
    updateThemeMode = UpdateThemeMode(repository);
  });

  group('UpdateThemeMode', () {
    test(
      'saves AppThemeMode.dark through setThemeMode and returns Success',
      () async {
        when(() => repository.setThemeMode(AppThemeMode.dark))
            .thenAnswer((_) async => const Result<void>.success(null));

        expect(
          await updateThemeMode(AppThemeMode.dark),
          const Result<void>.success(null),
        );
        verify(() => repository.setThemeMode(AppThemeMode.dark)).called(1);
      },
    );

    test('returns the failure when the repository fails', () async {
      when(() => repository.setThemeMode(AppThemeMode.dark))
          .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

      expect(
        await updateThemeMode(AppThemeMode.dark),
        const Result<void>.err(Failure.cache()),
      );
    });
  });
}
