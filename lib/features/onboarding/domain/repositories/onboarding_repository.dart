import 'package:weather_app/core/error/result.dart';

/// Whether the user has finished onboarding.
///
/// F2 adds the method that marks it complete.
abstract interface class OnboardingRepository {
  /// True once onboarding is finished; false on a fresh install.
  Future<Result<bool>> isCompleted();
}
