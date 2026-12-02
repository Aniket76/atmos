import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/tokens/app_durations.dart';
import 'package:weather_app/core/widgets/app_snack_bar.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('showAppSnackBar', () {
    late BuildContext context;

    Future<void> pump(WidgetTester tester) => tester.pumpApp(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox.shrink();
        },
      ),
    );

    SnackBar snackBar(WidgetTester tester) =>
        tester.widget<SnackBar>(find.byType(SnackBar));

    testWidgets('shows the message for 4 s without an action', (tester) async {
      await pump(tester);

      showAppSnackBar(context, 'Cache cleared');
      await tester.pumpAndSettle();

      expect(find.text('Cache cleared'), findsOneWidget);
      expect(snackBar(tester).duration, AppDurations.snackBar);
      expect(snackBar(tester).action, isNull);

      await tester.pump(AppDurations.snackBar);
      await tester.pumpAndSettle();
      expect(find.text('Cache cleared'), findsNothing);
    });

    testWidgets('shows the action for 6 s, then times out', (tester) async {
      await pump(tester);
      var undone = 0;

      showAppSnackBar(
        context,
        'Mumbai removed',
        actionLabel: 'Undo',
        onAction: () => undone++,
      );
      await tester.pumpAndSettle();

      expect(snackBar(tester).duration, AppDurations.snackBarWithAction);
      expect(snackBar(tester).persist, isFalse);

      await tester.pump(AppDurations.snackBarWithAction);
      await tester.pumpAndSettle();
      expect(find.text('Mumbai removed'), findsNothing);
      expect(undone, 0);
    });

    testWidgets('calls onAction when the action is tapped', (tester) async {
      await pump(tester);
      var undone = 0;

      showAppSnackBar(
        context,
        'Mumbai removed',
        actionLabel: 'Undo',
        onAction: () => undone++,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(undone, 1);
    });

    testWidgets('replaces a snackbar that is already showing', (tester) async {
      await pump(tester);

      showAppSnackBar(context, 'First');
      await tester.pumpAndSettle();
      showAppSnackBar(context, 'Second');
      await tester.pumpAndSettle();

      expect(find.text('First'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
    });

    testWidgets('returns the controller of the new snackbar', (tester) async {
      await pump(tester);

      final controller = showAppSnackBar(context, 'Cache cleared');
      await tester.pumpAndSettle();
      controller.close();
      await tester.pumpAndSettle();

      expect(find.text('Cache cleared'), findsNothing);
      expect(await controller.closed, SnackBarClosedReason.hide);
    });

    testWidgets('asserts that the action label and callback go together', (
      tester,
    ) async {
      await pump(tester);

      expect(
        () => showAppSnackBar(context, 'Message', actionLabel: 'Undo'),
        throwsAssertionError,
      );
      expect(
        () => showAppSnackBar(context, 'Message', onAction: () {}),
        throwsAssertionError,
      );
    });
  });
}
