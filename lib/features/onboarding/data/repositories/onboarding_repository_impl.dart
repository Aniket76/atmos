import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/error/result_guard.dart';
import 'package:weather_app/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:weather_app/features/onboarding/domain/repositories/onboarding_repository.dart';

/// [OnboardingRepository] backed by SharedPreferences.
@LazySingleton(as: OnboardingRepository)
class OnboardingRepositoryImpl implements OnboardingRepository {
  /// Creates a repository on [_local].
  new(this._local);

  final OnboardingLocalDataSource _local;

  @override
  Future<Result<bool>> isCompleted() =>
      guardResult(() async => _local.isCompleted());

  @override
  Future<Result<void>> complete() => guardResult(_local.complete);
}
