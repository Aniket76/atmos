import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/monitoring/forced_test_crash.dart';

void main() {
  group('throwForcedTestCrash', () {
    test('does not throw synchronously', () {
      final caught = <Object>[];

      runZonedGuarded(throwForcedTestCrash, (e, _) => caught.add(e));

      expect(caught, isEmpty);
    });

    test('throws ForcedTestCrash on a later turn', () async {
      final caught = Completer<Object>();

      runZonedGuarded(throwForcedTestCrash, (e, _) => caught.complete(e));

      expect(await caught.future, isA<ForcedTestCrash>());
    });
  });

  test('ForcedTestCrash reads "Forced test crash from Settings (dev)"', () {
    expect(
      ForcedTestCrash().toString(),
      contains('Forced test crash from Settings (dev)'),
    );
  });
}
