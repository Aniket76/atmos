/// Compile-time values injected with `--dart-define-from-file=env/<flavor>.json`.
///
/// This is the **only** place that reads `String.fromEnvironment`. Every key
/// here must also be listed in `env/example.json`. Values are empty when the
/// define is missing; `AppConfig` validates them at startup.
abstract final class Env {
  /// OpenWeather API key. Never log or display this value.
  static const openWeatherApiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
  );

  /// OpenWeather API origin, e.g. `https://api.openweathermap.org`.
  static const openWeatherBaseUrl = String.fromEnvironment(
    'OPENWEATHER_BASE_URL',
  );
}
