import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/domain/entities/daily_forecast.dart';
import 'package:weather_app/features/weather/presentation/pages/day_detail_page.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_fixtures.dart';

void main() {
  final day = DailyForecast(
    date: DateTime.utc(2026, 12, 3),
    min: 15,
    max: 30,
    dominantCondition: condition(800),
    slots: const [],
    isToday: true,
  );
  const offset = Duration(hours: 5, minutes: 30);

  testWidgets('builds', (tester) async {
    await tester.pumpApp(
      DayDetailPage(day: day, city: pune, utcOffset: offset),
    );

    expect(find.byType(DayDetailPage), findsOneWidget);
  });

  testWidgets('keeps the day, city and offset it was given', (tester) async {
    await tester.pumpApp(
      DayDetailPage(day: day, city: pune, utcOffset: offset),
    );

    final page = tester.widget<DayDetailPage>(find.byType(DayDetailPage));
    expect(page.day, day);
    expect(page.city, pune);
    expect(page.utcOffset, offset);
  });
}
