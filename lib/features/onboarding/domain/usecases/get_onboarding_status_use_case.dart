import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/onboarding/domain/repositories/onboarding_repository.dart';

/// Tells whether onboarding is finished, so the router can pick the start
/// screen.
@injectable
class GetOnboardingStatus {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final OnboardingRepository _repository;

  /// True once onboarding is finished, or the failure that stopped the read.
  Future<Result<bool>> call() => _repository.isCompleted();
}
