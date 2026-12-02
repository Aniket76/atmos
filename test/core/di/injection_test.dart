import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/flavor.dart';
import 'package:weather_app/core/di/injection.dart';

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

  group('environmentFor', () {
    test('maps each flavor to the injectable environment of the same name', () {
      expect(environmentFor(Flavor.dev), Environment.dev);
      expect(environmentFor(Flavor.prod), Environment.prod);
    });
  });
}
