import 'package:injectable/injectable.dart';
import 'package:weather_app/core/utils/clock.dart';

/// The [Clock] backed by the device clock.
@LazySingleton(as: Clock)
class SystemClock implements Clock {
  /// Creates the system clock.
  const new();

  @override
  DateTime now() => DateTime.now().toUtc();
}
