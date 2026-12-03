import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/app/view/adaptive_scaffold.dart';
import 'package:weather_app/features/connectivity/presentation/cubit/connectivity_state.dart';

import '../helpers/a11y.dart';
import '../helpers/pump_app.dart';

void main() {
  final themes = {'light': AppTheme.light, 'dark': AppTheme.dark};
  const widths = {'bottom bar': 390.0, 'rail': 700.0, 'extended rail': 1280.0};

  Widget shell() => AdaptiveScaffold(
    selectedIndex: 0,
    onDestinationSelected: (_) {},
    child: const Center(child: Text('page')),
  );

  group('Shell accessibility', () {
    for (final theme in themes.entries) {
      for (final width in widths.entries) {
        testWidgets(
          'the ${width.key} meets the tap target, label and contrast '
          'guidelines with the offline strip (${theme.key}, ${width.value})',
          (tester) async {
            setSurface(tester, Size(width.value, 844));
            await tester.pumpApp(
              shell(),
              theme: theme.value(),
              connectivity: const ConnectivityState.offline(),
            );
            await tester.pumpAndSettle();

            await expectAccessible(tester);
          },
        );
      }
    }

    for (final locale in const [Locale('en'), Locale('hi')]) {
      for (final width in const [390.0, 700.0]) {
        testWidgets('does not overflow at text scale 2.0 on $width '
            '(${locale.languageCode})', (tester) async {
          setSurface(tester, Size(width, 844));
          await tester.pumpApp(
            shell(),
            locale: locale,
            textScale: 2,
            connectivity: const ConnectivityState.offline(),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
