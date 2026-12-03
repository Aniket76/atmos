import 'package:weather_app/core/utils/clock.dart';

/// A [Clock] fixed at [time], which tests can move by assigning it.
class FakeClock implements Clock {
  /// Creates a clock at [time].
  new(this.time);

  /// The time [now] returns, in UTC.
  DateTime time;

  @override
  DateTime now() => time;
}
