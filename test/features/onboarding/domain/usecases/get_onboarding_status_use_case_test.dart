import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_app/core/error/failures.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:weather_app/features/onboarding/domain/usecases/get_onboarding_status_use_case.dart';

class _MockOnboardingRepository extends Mock implements OnboardingRepository;

void main() {
  late _MockOnboardingRepository repository;
  late GetOnboardingStatus getOnboardingStatus;

  setUp(() {
    repository = _MockOnboardingRepository();
    getOnboardingStatus = GetOnboardingStatus(repository);
  });

  group('GetOnboardingStatus', () {
    test('returns true when onboarding is completed', () async {
      when(repository.isCompleted)
          .thenAnswer((_) async => const Result<bool>.success(true));

      expect(await getOnboardingStatus(), const Result<bool>.success(true));
    });

    test('returns false when onboarding is not completed', () async {
      when(repository.isCompleted)
          .thenAnswer((_) async => const Result<bool>.success(false));

      expect(await getOnboardingStatus(), const Result<bool>.success(false));
    });

    test('returns the failure when the repository fails', () async {
      when(repository.isCompleted)
          .thenAnswer((_) async => const Result<bool>.err(Failure.cache()));

      expect(
        await getOnboardingStatus(),
        const Result<bool>.err(Failure.cache()),
      );
    });
  });
}
