import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/l10n/l10n.dart';

void main() {
  group('context.l10n', () {
    Future<void> pumpWithLocale(WidgetTester tester, Locale locale) {
      return tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Column(
              children: [
                Text(context.l10n.retry),
                Text(context.l10n.highLow(high: '31°', low: '21°')),
                Text(context.l10n.favoritesCount(count: 4, max: 10)),
              ],
            ),
          ),
        ),
      );
    }

    testWidgets('reads the English strings under en', (tester) async {
      await pumpWithLocale(tester, const Locale('en'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('H 31° · L 21°'), findsOneWidget);
      expect(find.text('4 of 10'), findsOneWidget);
    });

    testWidgets('reads the Hindi strings under hi', (tester) async {
      await pumpWithLocale(tester, const Locale('hi'));

      expect(find.text('फिर कोशिश करें'), findsOneWidget);
      expect(find.text('अधिकतम 31° · न्यूनतम 21°'), findsOneWidget);
      expect(find.text('10 में से 4'), findsOneWidget);
    });
  });

  test('formats the plural and select keys', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final hi = lookupAppLocalizations(const Locale('hi'));

    expect(en.updatedDaysAgo(days: 1), 'Updated 1 day ago');
    expect(en.updatedDaysAgo(days: 3), 'Updated 3 days ago');
    expect(hi.updatedDaysAgo(days: 3), '3 दिन पहले अपडेट हुआ');
    expect(en.favoritesLimitReached(max: 10), 'You can save up to 10 cities');
    expect(hi.favoritesLimitReached(max: 10), contains('10'));
    expect(en.compassShort(direction: 'nw'), 'NW');
    expect(hi.compassShort(direction: 'nw'), 'उप');
    expect(
      en.windSemanticLabel(
        direction: 'north-west',
        speed: '12',
        units: 'metric',
      ),
      'Wind 12 kilometres per hour from north-west',
    );
    expect(
      en.windSemanticLabel(
        direction: 'north-west',
        speed: '7',
        units: 'imperial',
      ),
      'Wind 7 miles per hour from north-west',
    );
    expect(
      hi.windSemanticLabel(
        direction: 'उत्तर-पश्चिम',
        speed: '12',
        units: 'metric',
      ),
      'हवा 12 किलोमीटर प्रति घंटा उत्तर-पश्चिम से',
    );
  });
}
