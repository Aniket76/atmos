import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';

/// Saves the theme the user picked.
@injectable
class UpdateThemeMode {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final SettingsRepository _repository;

  /// Succeeds once [mode] is saved, or returns the failure that stopped it.
  Future<Result<void>> call(AppThemeMode mode) =>
      _repository.setThemeMode(mode);
}
