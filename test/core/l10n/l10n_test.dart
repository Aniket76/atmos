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

  test('formats the Day detail labels', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final hi = lookupAppLocalizations(const Locale('hi'));

    expect(en.everyThreeHours, 'Every 3 hours');
    expect(
      en.daySummarySemanticLabel(
        day: 'Tuesday',
        date: 'December 1',
        condition: 'clear',
        high: '30',
        low: '20',
      ),
      'Tuesday, December 1, clear, high 30, low 20',
    );
    expect(
      en.daySlotSemanticLabel(
        time: '18:00',
        temp: '27',
        condition: 'partly cloudy',
        rain: 20,
        speed: '12',
        units: 'metric',
        humidity: 60,
      ),
      '18:00, 27 degrees, partly cloudy, 20 percent chance of rain, '
      'wind 12 kilometres per hour, humidity 60 percent',
    );
    expect(
      en.daySlotSemanticLabel(
        time: '18:00',
        temp: '81',
        condition: 'partly cloudy',
        rain: 20,
        speed: '7',
        units: 'imperial',
        humidity: 60,
      ),
      contains('wind 7 miles per hour'),
    );
    final hiSlot = hi.daySlotSemanticLabel(
      time: '18:00',
      temp: '27',
      condition: 'x',
      rain: 20,
      speed: '12',
      units: 'metric',
      humidity: 60,
    );
    expect(hiSlot, contains('किलोमीटर प्रति घंटा'));
    expect(hiSlot, contains('बारिश की संभावना 20 प्रतिशत'));
  });

  test('formats the Search strings', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final hi = lookupAppLocalizations(const Locale('hi'));

    expect(en.clearRecentsBody(count: 1), 'This removes 1 recent city.');
    expect(en.clearRecentsBody(count: 5), 'This removes all 5 recent cities.');
    expect(hi.clearRecentsBody(count: 1), contains('1'));
    expect(hi.clearRecentsBody(count: 5), contains('5'));
    expect(hi.clearRecentsBody(count: 1), isNot(hi.clearRecentsBody(count: 5)));
    expect(en.searchNoResultsTitle(query: 'Londn'), 'No cities match “Londn”');
    expect(
      en.placeStateCountry(state: 'Maharashtra', country: 'IN'),
      'Maharashtra, IN',
    );
  });

  test('formats the favourites copy', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final hi = lookupAppLocalizations(const Locale('hi'));

    expect(en.favoriteSubtitle(country: 'IN', condition: 'Rain'), 'IN · Rain');
    expect(
      en.favoriteTileSemanticLabel(
        city: 'Mumbai',
        country: 'IN',
        temp: '26',
        condition: 'Rain',
      ),
      'Mumbai, IN, 26 degrees, Rain',
    );
    expect(
      en.favoriteTileStatusSemanticLabel(
        label: 'Mumbai',
        status: 'Saved 25 min ago',
      ),
      'Mumbai, Saved 25 min ago',
    );
    expect(
      en.favoritesCountSemanticLabel(count: 5, max: 10),
      '5 of 10 cities saved',
    );
    expect(
      hi.favoritesCountSemanticLabel(count: 5, max: 10),
      '10 में से 5 शहर सहेजे गए',
    );
    expect(en.ageDays(days: 1), '1 day ago');
    expect(en.ageDays(days: 3), '3 days ago');
    expect(hi.ageDays(days: 1), '1 दिन पहले');
    expect(hi.ageDays(days: 3), '3 दिन पहले');
    expect(
      en.favoriteRefreshFailed(age: '3 h ago'),
      "Couldn't refresh · saved 3 h ago",
    );
    expect(en.reorderCity(city: 'Mumbai'), 'Reorder Mumbai');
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

  test('formats the F8 Settings strings', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final hi = lookupAppLocalizations(const Locale('hi'));

    expect(en.versionValue(version: '1.0.0', build: '1'), '1.0.0 (1)');
    expect(hi.versionValue(version: '1.0.0', build: '1'), '1.0.0 (1)');
    expect(
      en.settingsValueSemanticLabel(label: 'Units', value: 'Metric (°C)'),
      'Units, Metric (°C)',
    );
    expect(en.languageNameHindi, 'हिन्दी');
    expect(hi.languageNameHindi, 'हिन्दी');
    expect(en.languageHindi, 'Hindi');
    expect(hi.languageHindi, 'हिन्दी');
    expect(hi.languageEnglish, 'अंग्रेज़ी');
  });
}
