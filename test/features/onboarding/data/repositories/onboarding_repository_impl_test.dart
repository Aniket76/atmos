import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/exceptions.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:weather_app/features/onboarding/data/repositories/onboarding_repository_impl.dart';

class _MockOnboardingLocalDataSource extends Mock
    implements OnboardingLocalDataSource;

void main() {
  late _MockOnboardingLocalDataSource local;
  late OnboardingRepositoryImpl repository;

  setUp(() {
    local = _MockOnboardingLocalDataSource();
    repository = OnboardingRepositoryImpl(local);
  });

  group('OnboardingRepositoryImpl', () {
    test('returns Success with the saved status', () async {
      when(local.isCompleted).thenReturn(true);

      expect(await repository.isCompleted(), const Result<bool>.success(true));
    });

    test(
      'returns Err(CacheFailure) when the data source throws a CacheException',
      () async {
        when(local.isCompleted).thenThrow(const CacheException('disk'));

        expect(
          await repository.isCompleted(),
          const Result<bool>.err(Failure.cache()),
        );
      },
    );

    test('complete returns Success when the data source saves', () async {
      when(local.complete).thenAnswer((_) async {});

      expect(await repository.complete(), const Result<void>.success(null));
      verify(local.complete).called(1);
    });

    test('complete returns Err(CacheFailure) when the data source throws a '
        'CacheException', () async {
      when(local.complete).thenThrow(const CacheException('disk'));

      expect(
        await repository.complete(),
        const Result<void>.err(Failure.cache()),
      );
    });
  });
}
