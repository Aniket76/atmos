import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';

/// Loads the user's saved settings.
@injectable
class GetSettings {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final SettingsRepository _repository;

  /// The saved settings, or the failure that stopped them loading.
  Future<Result<AppSettings>> call() => _repository.getSettings();
}
