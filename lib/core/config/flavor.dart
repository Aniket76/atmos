/// Build flavor, chosen by the entry point (`main_dev.dart` / `main_prod.dart`).
///
/// Flavor-only behaviour (DEV ribbon, log viewer, force crash, clear cache,
/// dev error hints) is gated on this, never on `kDebugMode`, so a dev release
/// build still exposes the dev tools.
enum Flavor {
  /// Internal builds: `com.aniketvishal.weather_app.dev`, dev tools enabled.
  dev,

  /// Store builds: `com.aniketvishal.weather_app`.
  prod;

  /// Whether dev-only tooling and hints should be shown.
  bool get isDev => this == Flavor.dev;
}
