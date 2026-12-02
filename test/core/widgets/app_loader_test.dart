import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/theme/tokens/app_radius.dart';
import 'package:weather_app/core/widgets/app_loader.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppLoader', () {
    const placeholder = Text('28°');

    // The concrete Skeletonizer class is private, so match by supertype.
    final skeletonizerFinder = find.byWidgetPredicate((w) => w is Skeletonizer);
    Skeletonizer skeletonizer(WidgetTester tester) =>
        tester.widget<Skeletonizer>(skeletonizerFinder);

    testWidgets('skeletonizes the child with radius-sm text bones', (
      tester,
    ) async {
      await tester.pumpApp(const AppLoader(child: placeholder));

      final skeleton = skeletonizer(tester);
      expect(skeleton.enabled, isTrue);
      expect(
        skeleton.textBoneBorderRadius,
        const TextBoneBorderRadius(AppRadius.borderSm),
      );
    });

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('shimmers from surface-2 to surface-3 ($name)', (
        tester,
      ) async {
        await tester.pumpApp(const AppLoader(child: placeholder), theme: theme);

        expect(
          skeletonizer(tester).effect,
          ShimmerEffect(
            baseColor: theme.colorScheme.surfaceContainer,
            highlightColor: theme.colorScheme.surfaceContainerHigh,
          ),
        );
      });
    }

    testWidgets('holds still on surface-2 when animations are disabled', (
      tester,
    ) async {
      await tester.pumpApp(
        const AppLoader(child: placeholder),
        disableAnimations: true,
      );

      final effect = skeletonizer(tester).effect;
      expect(effect, isA<SolidColorEffect>());
      expect(
        (effect! as SolidColorEffect).color,
        AppTheme.lightScheme.surfaceContainer,
      );
    });

    testWidgets('reads "Loading" instead of the placeholder values', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(const AppLoader(child: placeholder));

      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(find.bySemanticsLabel('28°'), findsNothing);
      handle.dispose();
    });

    testWidgets('shows the real child when disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(const AppLoader(enabled: false, child: placeholder));

      expect(skeletonizer(tester).enabled, isFalse);
      expect(find.bySemanticsLabel('28°'), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsNothing);
      handle.dispose();
    });

    testWidgets('keeps the child state when it stops loading', (tester) async {
      final key = GlobalKey<_CounterState>();
      await tester.pumpApp(AppLoader(child: _Counter(key: key)));
      key.currentState!.count = 3;

      await tester.pumpApp(
        AppLoader(enabled: false, child: _Counter(key: key)),
      );

      expect(key.currentState!.count, 3);
    });
  });
}

class _Counter extends StatefulWidget {
  const new({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => Text('$count');
}
