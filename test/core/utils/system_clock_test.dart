import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/utils/system_clock.dart';

void main() {
  test('returns the current time in UTC', () {
    final before = DateTime.now().toUtc();
    final now = const SystemClock().now();
    final after = DateTime.now().toUtc();

    expect(now.isUtc, isTrue);
    expect(now.isBefore(before), isFalse);
    expect(now.isAfter(after), isFalse);
  });
}
