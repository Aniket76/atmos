// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:talker_flutter/talker_flutter.dart' as _i207;
import 'package:weather_app/core/config/app_config.dart' as _i411;
import 'package:weather_app/core/di/register_module.dart' as _i731;
import 'package:weather_app/core/monitoring/app_bloc_observer.dart' as _i294;
import 'package:weather_app/core/monitoring/app_logger.dart' as _i326;
import 'package:weather_app/core/monitoring/crash_reporter.dart' as _i100;
import 'package:weather_app/core/monitoring/log_only_crash_reporter.dart'
    as _i787;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i207.Talker>(
      () => registerModule.talker(gh<_i411.AppConfig>()),
    );
    gh.lazySingleton<_i326.AppLogger>(
      () => _i326.AppLogger(gh<_i207.Talker>()),
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.dio(gh<_i411.AppConfig>(), gh<_i326.AppLogger>()),
    );
    gh.lazySingleton<_i100.CrashReporter>(
      () => _i787.LogOnlyCrashReporter(gh<_i326.AppLogger>()),
    );
    gh.lazySingleton<_i294.AppBlocObserver>(
      () =>
          _i294.AppBlocObserver(gh<_i207.Talker>(), gh<_i100.CrashReporter>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i731.RegisterModule {}
