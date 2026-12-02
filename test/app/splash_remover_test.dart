import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/splash_remover.dart';

import '../helpers/fake_native_splash.dart';

void main() {
  late FakeNativeSplash splash;
  late SplashRemover remover;

  Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const Text(''));

  setUp(() {
    splash = FakeNativeSplash();
    remover = SplashRemover(splash);
  });

  group('SplashRemover', () {
    testWidgets('removes the splash once, after the frame that follows the '
        'first push', (tester) async {
      remover.newObserver().didPush(route(), null);

      expect(splash.removeCalls, 0);
      await tester.pump();
      expect(splash.removeCalls, 1);
    });

    testWidgets('does not remove again on later pushes', (tester) async {
      final observer = remover.newObserver()..didPush(route(), null);
      await tester.pump();

      observer.didPush(route(), null);
      await tester.pump();

      expect(splash.removeCalls, 1);
    });

    testWidgets('does not remove again when a second navigator reports a '
        'push', (tester) async {
      remover.newObserver().didPush(route(), null);
      remover.newObserver().didPush(route(), null);
      await tester.pump();

      expect(splash.removeCalls, 1);
    });

    testWidgets('removes after the first route of a real navigator is drawn', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [remover.newObserver()],
          home: const Text('start'),
        ),
      );

      expect(find.text('start'), findsOneWidget);
      expect(splash.removeCalls, 1);
    });

    test('returns a new observer each time', () {
      expect(remover.newObserver(), isNot(same(remover.newObserver())));
    });
  });
}
