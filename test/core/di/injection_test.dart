import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';
import 'package:weather_app/core/location/geolocator_location_service.dart';
import 'package:weather_app/core/location/location_service.dart';
import 'package:weather_app/core/monitoring/app_bloc_observer.dart';
import 'package:weather_app/core/monitoring/app_logger.dart';
import 'package:weather_app/core/monitoring/crash_reporter.dart';
import 'package:weather_app/core/monitoring/log_only_crash_reporter.dart';
import 'package:weather_app/core/network/connectivity_network_info.dart';
import 'package:weather_app/core/network/interceptors/api_key_interceptor.dart';
import 'package:weather_app/core/network/network_info.dart';
import 'package:weather_app/core/storage/database/app_database.dart';
import 'package:weather_app/core/storage/preferences/preference_key.dart';
import 'package:weather_app/core/storage/preferences/preferences_store.dart';

import '../../helpers/fake_path_provider.dart';

void main() {
  AppConfig configFor(Flavor flavor) => AppConfig.create(
    flavor: flavor,
    openWeatherApiKey: 'test-key',
    openWeatherBaseUrl: 'https://api.example.com',
  );

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'units': 'imperial'});
  });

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

  group('storage and device services', () {
    test('load saved preferences before configureDependencies completes, so '
        'they can be read synchronously', () async {
      await configureDependencies(configFor(Flavor.dev));

      // A plain (not async) singleton by now: resolving it can't wait.
      expect(
        getIt<SharedPreferencesWithCache>(),
        same(getIt<SharedPreferencesWithCache>()),
      );
      expect(
        getIt<PreferencesStore>().getString(PreferenceKey.units),
        'imperial',
      );
      expect(getIt<PreferencesStore>(), same(getIt<PreferencesStore>()));
    });

    test('put NetworkInfo and LocationService on their plugins', () async {
      await configureDependencies(configFor(Flavor.prod));

      expect(getIt<NetworkInfo>(), isA<ConnectivityNetworkInfo>());
      expect(getIt<NetworkInfo>(), same(getIt<NetworkInfo>()));
      expect(getIt<LocationService>(), isA<GeolocatorLocationService>());
      expect(getIt<Connectivity>(), isA<Connectivity>());
      expect(getIt<GeolocatorPlatform>(), same(GeolocatorPlatform.instance));
    });

    group('AppDatabase', () {
      late Directory directory;

      setUp(() async {
        directory = await Directory.systemTemp.createTemp('injection_test');
        fakePathProvider(directory.path);
      });

      tearDown(() async {
        tearDownFakePathProvider();
        await directory.delete(recursive: true);
      });

      test(
        'is one lazy instance, closed when the container is reset',
        () async {
          await configureDependencies(configFor(Flavor.dev));
          final file = File('${directory.path}/${AppDatabase.fileName}.sqlite');

          expect(file.existsSync(), isFalse, reason: 'not opened at startup');

          final db = getIt<AppDatabase>();
          expect(db, same(getIt<AppDatabase>()));
          await db.customSelect('SELECT 1').get();
          expect(file.existsSync(), isTrue);

          await getIt.reset();

          await expectLater(
            db.customSelect('SELECT 1').get(),
            throwsA(anything),
            reason: 'closed by the dispose callback',
          );
        },
      );
    });
  });

  group('environmentFor', () {
    test('maps each flavor to the injectable environment of the same name', () {
      expect(environmentFor(Flavor.dev), Environment.dev);
      expect(environmentFor(Flavor.prod), Environment.prod);
    });
  });
}
