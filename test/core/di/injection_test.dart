import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/monitoring/app_bloc_observer.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';
import 'package:weather_app/core/monitoring/log_only_crash_reporter.dart';
import 'package:weather_app/core/network/interceptors/api_key_interceptor.dart';

void main() {
  AppConfig configFor(Flavor flavor) => AppConfig.create(
    flavor: flavor,
    openWeatherApiKey: 'test-key',
    openWeatherBaseUrl: 'https://api.example.com',
  );

  tearDown(getIt.reset);

  group('configureDependencies', () {
    test('registers the given AppConfig as a singleton', () async {
      final config = configFor(Flavor.dev);

      await configureDependencies(config);

      expect(getIt<AppConfig>(), same(config));
      expect(getIt<AppConfig>(), same(getIt<AppConfig>()));
    });

    test('works for the prod flavor too', () async {
      final config = configFor(Flavor.prod);

      await configureDependencies(config);

      expect(getIt<AppConfig>().flavor, Flavor.prod);
    });

    test(
      'throws when called twice without a reset, so double setup is loud',
      () async {
        await configureDependencies(configFor(Flavor.dev));

        expect(
          () => configureDependencies(configFor(Flavor.dev)),
          throwsA(anything),
        );
      },
    );
  });

  group('RegisterModule and annotated classes', () {
    test('share one Talker between AppLogger and the container', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<AppLogger>().talker, same(getIt<Talker>()));
      expect(getIt<AppLogger>(), same(getIt<AppLogger>()));
    });

    test('use the log-only crash reporter until Firebase exists', () async {
      await configureDependencies(configFor(Flavor.prod));

      expect(getIt<CrashReporter>(), isA<LogOnlyCrashReporter>());
      expect(getIt<CrashReporter>(), same(getIt<CrashReporter>()));
    });

    test('build one Dio on the configured base URL, with the API key '
        'interceptor', () async {
      await configureDependencies(configFor(Flavor.dev));

      final dio = getIt<Dio>();
      expect(dio, same(getIt<Dio>()));
      expect(dio.options.baseUrl, 'https://api.example.com');
      expect(dio.interceptors.whereType<ApiKeyInterceptor>(), hasLength(1));
    });

    test('provide the Bloc observer', () async {
      await configureDependencies(configFor(Flavor.dev));

      expect(getIt<AppBlocObserver>(), isA<AppBlocObserver>());
    });

    test("give the Talker the flavor's log level", () async {
      await configureDependencies(configFor(Flavor.prod));

      getIt<Talker>()
        ..info('dropped in prod')
        ..error('kept in prod');

      expect(getIt<Talker>().history.map((entry) => entry.message), [
        'kept in prod',
      ]);
    });
  });

  group('environmentFor', () {
    test('maps each flavor to the injectable environment of the same name', () {
      expect(environmentFor(Flavor.dev), Environment.dev);
      expect(environmentFor(Flavor.prod), Environment.prod);
    });
  });
}
