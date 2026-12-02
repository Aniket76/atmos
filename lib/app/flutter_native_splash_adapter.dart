import 'package:flutter/widgets.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:weather_app/app/native_splash.dart';

/// [NativeSplash] backed by flutter_native_splash.
///
/// Not registered in DI: `bootstrap` must hold the splash before DI is set
/// up, so it builds this itself and hands it to `App`.
final class FlutterNativeSplashAdapter implements NativeSplash {
  /// Creates the adapter.
  const new();

  /// Defers the first frame: Flutter still builds and lays out frames, but
  /// none reaches the screen until [remove].
  @override
  void preserve(WidgetsBinding binding) =>
      FlutterNativeSplash.preserve(widgetsBinding: binding);

  @override
  void remove() => FlutterNativeSplash.remove();
}
