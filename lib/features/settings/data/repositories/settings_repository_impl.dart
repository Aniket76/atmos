import 'package:injectable/injectable.dart';
import 'package:weather_app/core/error/result.dart';
import 'package:weather_app/core/error/result_guard.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';

/// [SettingsRepository] backed by SharedPreferences.
@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  /// Creates a repository on [_local].
  new(this._local);

  final SettingsLocalDataSource _local;

  @override
  Future<Result<AppSettings>> getSettings() =>
      guardResult(() async => _local.read());

  @override
  Future<Result<void>> setHomeCity(City city) =>
      guardResult(() => _local.writeHomeCity(city));

  @override
  Future<Result<City?>> getHomeCity() =>
      guardResult(() async => _local.readHomeCity());
}
