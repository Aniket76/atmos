import 'package:weather_app/core/error/result.dart';

/// Whether the user has finished onboarding, and marking it finished.
abstract interface class OnboardingRepository {
  /// True once onboarding is finished; false on a fresh install.
  Future<Result<bool>> isCompleted();

  /// Marks onboarding as finished, so it never shows again.
  Future<Result<void>> complete();
}
