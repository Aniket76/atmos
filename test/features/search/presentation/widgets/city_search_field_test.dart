import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/search/presentation/widgets/city_search_field.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  late TextEditingController controller;
  late FocusNode focusNode;

  setUp(() {
    controller = TextEditingController();
    focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
  });

  Future<void> pumpField(
    WidgetTester tester, {
    ValueChanged<String>? onChanged,
    VoidCallback? onClear,
    VoidCallback? onBack,
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    await tester.pumpApp(
      CitySearchField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged ?? (_) {},
        onClear: onClear ?? () {},
        onBack: onBack ?? () {},
      ),
      locale: locale,
      textScale: textScale,
    );
    await tester.pump();
  }

  testWidgets('shows the hint and a search icon', (tester) async {
    await pumpField(tester);

    expect(find.text('Search for a city'), findsOneWidget);
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);
  });

  testWidgets('takes focus on its own', (tester) async {
    await pumpField(tester);

    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('uses the search keyboard action', (tester) async {
    await pumpField(tester);

    expect(
      tester.widget<TextField>(find.byType(TextField)).textInputAction,
      TextInputAction.search,
    );
  });

  testWidgets('hides the clear button while empty and shows it with text', (
    tester,
  ) async {
    await pumpField(tester);
    expect(find.byIcon(Icons.close_rounded), findsNothing);

    await tester.enterText(find.byType(TextField), 'Pu');
    await tester.pump();

    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
  });

  testWidgets('calls onChanged as the user types', (tester) async {
    final typed = <String>[];
    await pumpField(tester, onChanged: typed.add);

    await tester.enterText(find.byType(TextField), 'Pune');

    expect(typed, ['Pune']);
  });

  testWidgets('calls onClear from the clear button, labelled Clear search', (
    tester,
  ) async {
    var cleared = 0;
    await pumpField(tester, onClear: () => cleared++);
    await tester.enterText(find.byType(TextField), 'Pu');
    await tester.pump();

    expect(find.byTooltip('Clear search'), findsOneWidget);
    expect(find.bySemanticsLabel('Clear search'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));

    expect(cleared, 1);
  });

  testWidgets('calls onBack from the back button', (tester) async {
    var back = 0;
    await pumpField(tester, onBack: () => back++);

    await tester.tap(find.byType(BackButton));

    expect(back, 1);
  });

  testWidgets('hides the keyboard on submit', (tester) async {
    await pumpField(tester);
    expect(focusNode.hasFocus, isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(focusNode.hasFocus, isFalse);
  });

  for (final locale in const [Locale('en'), Locale('hi')]) {
    testWidgets(
      'is at least 48 high and does not overflow at text scale 2.0 on 320 '
      'wide ($locale)',
      (tester) async {
        tester.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pumpField(tester, locale: locale, textScale: 2);

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(TextField)).height,
          greaterThanOrEqualTo(CitySearchField.minHeight),
        );
      },
    );
  }
}
