import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/features/settings/domain/entities/app_language.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';

/// Saves the app language.
///
/// D3: strings come from ARB, so nothing is refetched. Once saved, the app
/// stops following the device language.
@injectable
class UpdateLocale {
  /// Creates the use case on [_repository].
  const new(this._repository);

  final SettingsRepository _repository;

  /// Succeeds once [language] is saved, or returns the failure that stopped it.
  Future<Result<void>> call(AppLanguage language) =>
      _repository.setLanguage(language);
}
