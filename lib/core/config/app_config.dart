import 'package:weather_app/core/config/env.dart';
import 'package:weather_app/core/config/flavor.dart';

/// Validated runtime configuration for the current flavor.
///
/// Built once in `bootstrap.dart`. A missing env value is a setup mistake, so
/// it fails fast at startup instead of surfacing later as a confusing 401.
final class AppConfig {
  const new _({
    required this.flavor,
    required this.openWeatherApiKey,
    required this.openWeatherBaseUrl,
  });

  /// Builds a config from explicit values, throwing [StateError] if any
  /// required value is blank.
  factory create({
    required Flavor flavor,
    required String openWeatherApiKey,
    required String openWeatherBaseUrl,
  }) {
    final missing = [
      if (openWeatherApiKey.trim().isEmpty) 'OPENWEATHER_API_KEY',
      if (openWeatherBaseUrl.trim().isEmpty) 'OPENWEATHER_BASE_URL',
    ];
    if (missing.isNotEmpty) {
      throw StateError(
        'Missing env value(s): ${missing.join(', ')}. '
        'Run with --dart-define-from-file=env/${flavor.name}.json '
        '(see env/example.json).',
      );
    }
    return AppConfig._(
      flavor: flavor,
      openWeatherApiKey: openWeatherApiKey.trim(),
      openWeatherBaseUrl: openWeatherBaseUrl.trim(),
    );
  }

  /// Builds a config for [flavor] from the compile-time [Env] values.
  factory fromEnvironment(Flavor flavor) => AppConfig.create(
    flavor: flavor,
    openWeatherApiKey: Env.openWeatherApiKey,
    openWeatherBaseUrl: Env.openWeatherBaseUrl,
  );

  /// The build flavor. Gate dev-only behaviour on this.
  final Flavor flavor;

  /// OpenWeather API key. Never log or display this value.
  final String openWeatherApiKey;

  /// OpenWeather API origin.
  final String openWeatherBaseUrl;

  // The API key is deliberately left out so a logged config never leaks it.
  @override
  String toString() =>
      'AppConfig(flavor: ${flavor.name}, '
      'openWeatherBaseUrl: $openWeatherBaseUrl)';
}
