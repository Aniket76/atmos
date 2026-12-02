import 'package:flutter/widgets.dart';

/// The native launch screen shown while the app starts.
///
/// The only way the app reaches `flutter_native_splash`, like `NetworkInfo`
/// and `LocationService` for their plugins, so start-up can be tested with a
/// fake.
abstract interface class NativeSplash {
  /// Keeps the native splash on screen until [remove], so the frames
  /// [binding] builds during start-up aren't shown.
  void preserve(WidgetsBinding binding);

  /// Shows the app's frames and lets the native splash go.
  void remove();
}
