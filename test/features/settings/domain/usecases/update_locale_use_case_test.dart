import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:weather_app/features/settings/domain/usecases/update_locale_use_case.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

void main() {
  late _MockSettingsRepository repository;
  late UpdateLocale updateLocale;

  setUp(() {
    repository = _MockSettingsRepository();
    updateLocale = UpdateLocale(repository);
  });

  group('UpdateLocale', () {
    test(
      'saves AppLanguage.hi through setLanguage and returns Success',
      () async {
        when(() => repository.setLanguage(AppLanguage.hi))
            .thenAnswer((_) async => const Result<void>.success(null));

        expect(
          await updateLocale(AppLanguage.hi),
          const Result<void>.success(null),
        );
        verify(() => repository.setLanguage(AppLanguage.hi)).called(1);
      },
    );

    test('returns the failure when the repository fails', () async {
      when(() => repository.setLanguage(AppLanguage.hi))
          .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

      expect(
        await updateLocale(AppLanguage.hi),
        const Result<void>.err(Failure.cache()),
      );
    });
  });
}
