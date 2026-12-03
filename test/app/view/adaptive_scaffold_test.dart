import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/view/adaptive_scaffold.dart';

import '../../helpers/pump_app.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required double width,
    int selected = 0,
    ValueChanged<int>? onSelected,
    Locale locale = const Locale('en'),
  }) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      AdaptiveScaffold(
        selectedIndex: selected,
        onDestinationSelected: onSelected ?? (_) {},
        child: const Text('page'),
      ),
      locale: locale,
    );
  }

  testWidgets('shows a bottom NavigationBar under 600', (tester) async {
    await pump(tester, width: 390);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('page'), findsOneWidget);
  });

  testWidgets('shows a NavigationRail from 600', (tester) async {
    await pump(tester, width: 700);

    expect(find.byType(NavigationBar), findsNothing);
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isFalse);
    expect(find.text('page'), findsOneWidget);
  });

  testWidgets('extends the rail from 1200', (tester) async {
    await pump(tester, width: 1280);

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports the tapped destination', (tester) async {
    int? tapped;
    await pump(tester, width: 390, onSelected: (i) => tapped = i);

    await tester.tap(find.text('Favourites'));

    expect(tapped, 1);
  });

  testWidgets('reports the tapped destination on the rail', (tester) async {
    int? tapped;
    await pump(tester, width: 700, onSelected: (i) => tapped = i);

    await tester.tap(find.text('Settings'));

    expect(tapped, 2);
  });

  testWidgets('labels the destinations in Hindi under hi', (tester) async {
    await pump(tester, width: 390, locale: const Locale('hi'));

    expect(find.text('होम'), findsOneWidget);
  });

  testWidgets('marks the selected destination', (tester) async {
    await pump(tester, width: 390, selected: 2);

    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 2);
  });
}
