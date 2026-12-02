import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:weather_app/features/onboarding/domain/usecases/complete_onboarding_use_case.dart';

class _MockOnboardingRepository extends Mock implements OnboardingRepository;

void main() {
  late _MockOnboardingRepository repository;
  late CompleteOnboarding completeOnboarding;

  setUp(() {
    repository = _MockOnboardingRepository();
    completeOnboarding = CompleteOnboarding(repository);
  });

  group('CompleteOnboarding', () {
    test('completes when the repository succeeds', () async {
      when(repository.complete)
          .thenAnswer((_) async => const Result<void>.success(null));

      expect(await completeOnboarding(), const Result<void>.success(null));
      verify(repository.complete).called(1);
    });

    test('returns the failure when the repository fails', () async {
      when(repository.complete)
          .thenAnswer((_) async => const Result<void>.err(Failure.cache()));

      expect(
        await completeOnboarding(),
        const Result<void>.err(Failure.cache()),
      );
    });
  });
}
