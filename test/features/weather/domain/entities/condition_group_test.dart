import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/domain/entities/condition_group.dart';

void main() {
  group('ConditionGroup.fromCode', () {
    const cases = <int, ConditionGroup>{
      199: ConditionGroup.clouds,
      200: ConditionGroup.thunderstorm,
      232: ConditionGroup.thunderstorm,
      299: ConditionGroup.thunderstorm,
      300: ConditionGroup.drizzle,
      321: ConditionGroup.drizzle,
      499: ConditionGroup.clouds,
      500: ConditionGroup.rain,
      531: ConditionGroup.rain,
      600: ConditionGroup.snow,
      622: ConditionGroup.snow,
      701: ConditionGroup.atmosphere,
      781: ConditionGroup.atmosphere,
      799: ConditionGroup.atmosphere,
      800: ConditionGroup.clear,
      801: ConditionGroup.clouds,
      804: ConditionGroup.clouds,
      805: ConditionGroup.clouds,
    };
    cases.forEach((code, expected) {
      test('maps $code to ${expected.name}', () {
        expect(ConditionGroup.fromCode(code), expected);
      });
    });
  });

  test('orders severity thunderstorm > snow > rain > drizzle > '
      'atmosphere > clouds > clear', () {
    const ordered = [
      ConditionGroup.thunderstorm,
      ConditionGroup.snow,
      ConditionGroup.rain,
      ConditionGroup.drizzle,
      ConditionGroup.atmosphere,
      ConditionGroup.clouds,
      ConditionGroup.clear,
    ];
    final severities = ordered.map((g) => g.severity).toList();

    expect(severities, [6, 5, 4, 3, 2, 1, 0]);
  });
}
