import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/config/app_config.dart';
import 'package:weather_app/core/config/env.dart';
import 'package:weather_app/core/config/flavor.dart';

void main() {
  const apiKey = 'test-api-key-1234';
  const baseUrl = 'https://api.example.com';

  group('AppConfig.create', () {
    test('keeps the given values when all are present', () {
      final config = AppConfig.create(
        flavor: Flavor.dev,
        openWeatherApiKey: apiKey,
        openWeatherBaseUrl: baseUrl,
      );

      expect(config.flavor, Flavor.dev);
      expect(config.openWeatherApiKey, apiKey);
      expect(config.openWeatherBaseUrl, baseUrl);
    });

    test('trims surrounding whitespace from values', () {
      final config = AppConfig.create(
        flavor: Flavor.prod,
        openWeatherApiKey: '  $apiKey\n',
        openWeatherBaseUrl: ' $baseUrl ',
      );

      expect(config.openWeatherApiKey, apiKey);
      expect(config.openWeatherBaseUrl, baseUrl);
    });

    test('throws StateError naming the key when the API key is blank', () {
      expect(
        () => AppConfig.create(
          flavor: Flavor.dev,
          openWeatherApiKey: '   ',
          openWeatherBaseUrl: baseUrl,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('OPENWEATHER_API_KEY'),
              isNot(contains('OPENWEATHER_BASE_URL')),
              contains('env/dev.json'),
            ),
          ),
        ),
      );
    });

    test('throws StateError listing every missing key and the flavor file', () {
      expect(
        () => AppConfig.create(
          flavor: Flavor.prod,
          openWeatherApiKey: '',
          openWeatherBaseUrl: '',
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('OPENWEATHER_API_KEY'),
              contains('OPENWEATHER_BASE_URL'),
              contains('env/prod.json'),
            ),
          ),
        ),
      );
    });

    test('toString never contains the API key', () {
      final config = AppConfig.create(
        flavor: Flavor.dev,
        openWeatherApiKey: apiKey,
        openWeatherBaseUrl: baseUrl,
      );

      expect(config.toString(), isNot(contains(apiKey)));
      expect(config.toString(), contains('dev'));
      expect(config.toString(), contains(baseUrl));
    });
  });

  group('AppConfig.fromEnvironment', () {
    test(
      'throws StateError when tests run without env defines',
      () {
        expect(() => AppConfig.fromEnvironment(Flavor.dev), throwsStateError);
      },
      // Only meaningful when tests run without --dart-define-from-file.
      skip: Env.openWeatherApiKey.isNotEmpty,
    );
  });
}
