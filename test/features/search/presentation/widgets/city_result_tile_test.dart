import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/features/location/domain/entities/city.dart';
import 'package:weather_app/features/search/presentation/widgets/city_result_tile.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/search_fixtures.dart';

const _mumbai = City(
  name: 'Mumbai',
  state: 'Maharashtra',
  country: 'IN',
  lat: 19.07,
  lon: 72.87,
);

void main() {
  Future<void> pumpTile(
    WidgetTester tester, {
    City city = _mumbai,
    String query = '',
    VoidCallback? onTap,
    Locale locale = const Locale('en'),
    double textScale = 1,
    ThemeData? theme,
  }) => tester.pumpApp(
    CityResultTile(city: city, query: query, onTap: onTap ?? () {}),
    locale: locale,
    textScale: textScale,
    theme: theme,
  );

  List<InlineSpan> nameSpans(WidgetTester tester) {
    final rich = tester.widget<RichText>(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == 'Mumbai',
        ),
      ),
    );
    // Text.rich nests the given span under one carrying the default style.
    return ((rich.text as TextSpan).children!.single as TextSpan).children!;
  }

  testWidgets('bolds the matching prefix, case-insensitive', (tester) async {
    await pumpTile(tester, query: 'mum');

    final spans = nameSpans(tester).cast<TextSpan>();
    expect(spans[0].text, 'Mum');
    expect(spans[0].style?.fontWeight, FontWeight.w700);
    expect(spans[1].text, 'bai');
    expect(spans[1].style?.fontWeight, FontWeight.w400);
  });

  testWidgets('ignores surrounding spaces in the query', (tester) async {
    await pumpTile(tester, query: ' mum ');

    expect((nameSpans(tester).first as TextSpan).text, 'Mum');
  });

  testWidgets('does not bold when the name does not start with the query', (
    tester,
  ) async {
    await pumpTile(tester, query: 'bai');

    expect(find.text('Mumbai'), findsOneWidget);
    expect(find.text('Maharashtra, IN'), findsOneWidget);
  });

  testWidgets('does not bold for an empty query', (tester) async {
    await pumpTile(tester);

    expect(find.text('Mumbai'), findsOneWidget);
  });

  testWidgets('does not bold when the query is longer than the name', (
    tester,
  ) async {
    await pumpTile(tester, query: 'Mumbaiiii');

    expect(find.text('Mumbai'), findsOneWidget);
  });

  testWidgets('shows State, Country and the country chip', (tester) async {
    await pumpTile(tester);

    expect(find.text('Maharashtra, IN'), findsOneWidget);
    expect(find.text('IN'), findsOneWidget);
  });

  testWidgets('shows only the country code without a state', (tester) async {
    await pumpTile(tester, city: singapore);

    // Subtitle and chip both read SG.
    expect(find.text('SG'), findsNWidgets(2));
  });

  testWidgets('calls onTap', (tester) async {
    var taps = 0;
    await pumpTile(tester, onTap: () => taps++);

    await tester.tap(find.byType(ListTile));

    expect(taps, 1);
  });

  testWidgets('reads as one button with the name and place', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpTile(tester);

    final node = tester.getSemantics(find.byType(ListTile));

    expect(node, isSemantics(isButton: true));
    expect(node.label, contains('Mumbai'));
    expect(node.label, contains('Maharashtra, IN'));
    expect(find.bySemanticsLabel('IN'), findsNothing);
    handle.dispose();
  });

  testWidgets('is at least 64 high', (tester) async {
    await pumpTile(tester);

    expect(
      tester.getSize(find.byType(ListTile)).height,
      greaterThanOrEqualTo(CityResultTile.minHeight),
    );
  });

  for (final locale in const [Locale('en'), Locale('hi')]) {
    testWidgets('wraps without overflow at text scale 2.0 on 320 wide '
        '($locale)', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpTile(
        tester,
        city: const City(
          name: 'Llanfairpwllgwyngyll',
          state: 'Wales',
          country: 'GB',
          lat: 0,
          lon: 0,
        ),
        query: 'Llan',
        locale: locale,
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('renders in dark', (tester) async {
    await pumpTile(tester, theme: AppTheme.dark());

    expect(find.text('Mumbai'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
