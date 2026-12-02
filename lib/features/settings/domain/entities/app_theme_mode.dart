/// Which theme the user chose.
///
/// A domain copy of Flutter's `ThemeMode`, so the domain stays pure Dart.
/// The value's [name] is what is saved: never rename a value.
enum AppThemeMode {
  /// Follow the device's light or dark setting.
  system,

  /// Always light.
  light,

  /// Always dark.
  dark,
}
