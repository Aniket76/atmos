import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/onboarding/domain/repositories/onboarding_repository.dart';

/// Marks onboarding as finished, so the next launch opens the main shell.
@injectable
class CompleteOnboarding {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final OnboardingRepository _repository;

  /// Succeeds once the flag is saved, or returns the failure that stopped it.
  Future<Result<void>> call() => _repository.complete();
}
