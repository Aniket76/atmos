import 'package:flutter/widgets.dart';
import 'package:weather_app/app/native_splash.dart';

/// A [NativeSplash] that counts its calls.
class FakeNativeSplash implements NativeSplash {
  /// How many times [preserve] was called.
  int preserveCalls = 0;

  /// How many times [remove] was called.
  int removeCalls = 0;

  @override
  void preserve(WidgetsBinding binding) => preserveCalls++;

  @override
  void remove() => removeCalls++;
}
